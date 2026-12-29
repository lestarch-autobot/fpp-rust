//! The byte stream of the client: LSP frames in, LSP frames out.
//!
//! The transport of `lsp-server` ends at the first frame it cannot read, and
//! allocates what `Content-Length` says before it reads. A client that sends
//! a bad frame, header or content, is answered here as JSON-RPC asks, and the
//! server goes on: only the end of the stream ends the reading.

use crossbeam_channel::{Receiver, Sender, bounded};
use lsp_server::Message;
use std::io::{self, BufRead, BufReader, Read, Write};
use std::net::{TcpStream, ToSocketAddrs};
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};

/// The largest message of the client that is read. The largest message of
/// a client is a whole document, and the tools read no file longer than a
/// quarter of this. The server holds a message as a JSON value, which is a
/// few times its text: this is what bounds that.
const MAX_CONTENT_LENGTH: u64 = 4 * fpp_fs::MAX_FILE_BYTES;

/// The most JSON values in a message of the client that is read. A value
/// costs the server some hundred bytes whatever its text is (`1` in a
/// list), so the length of a message does not bound what it costs. The
/// text of a document is one value.
const MAX_VALUES: usize = 1 << 20;

/// The largest message of a worker that the supervisor reads. The
/// supervisor does not hold it as a JSON value (`supervisor/wire.rs`).
pub(crate) const MAX_WORKER_CONTENT_LENGTH: u64 = 4 * fpp_fs::MAX_FILE_BYTES;

/// The longest line of a header block that is kept. `Content-Length` and
/// `Content-Type` are a few dozen bytes.
const MAX_HEADER_LINE: u64 = 1 << 12;

/// JSON-RPC: "Invalid JSON was received by the server"
const PARSE_ERROR: i32 = -32700;
/// JSON-RPC: "The JSON sent is not a valid Request object"
const INVALID_REQUEST: i32 = -32600;

/// The threads that read and write the stream
pub struct IoThreads {
    reader: JoinHandle<io::Result<()>>,
    writer: JoinHandle<io::Result<()>>,
}

impl IoThreads {
    /// Wait until the stream has ended in both directions; the first error
    /// of reading or writing it.
    pub fn join(self) -> io::Result<()> {
        let reader = self.reader.join();
        let writer = self.writer.join();
        for joined in [reader, writer] {
            match joined {
                Ok(result) => result?,
                Err(panic) => std::panic::resume_unwind(panic),
            }
        }
        Ok(())
    }
}

impl IoThreads {
    /// Waits until what the server sent is written, at most `limit`: a
    /// client that does not read does not hold the server. The thread that
    /// reads has nothing left to do for a server that is leaving.
    pub fn join_within(self, limit: std::time::Duration) {
        let until = std::time::Instant::now() + limit;
        while !self.writer.is_finished() && std::time::Instant::now() < until {
            thread::sleep(std::time::Duration::from_millis(5));
        }
    }
}

/// Something that is written to the client as one LSP frame
pub trait Outgoing: Send + 'static {
    fn write_frame(self, output: &mut impl Write) -> io::Result<()>;
}

/// A message of the server proper, which names a file as the client knows
/// it (`GlobalState::send`)
impl Outgoing for Message {
    fn write_frame(self, output: &mut impl Write) -> io::Result<()> {
        self.write(output)
    }
}

/// Something that is received from the client
pub trait Incoming: Send + 'static {
    fn message(message: Message) -> Self;

    /// The answer to a frame that held no message, as the body of a frame,
    /// for the server to send in its turn. `Err`: the thread that reads
    /// writes it itself, and reads on when the client has taken it.
    fn rejection(answer: Vec<u8>) -> Result<Self, Vec<u8>>
    where
        Self: Sized;
}

/// The server proper, which keeps a file under the URI of its real path
/// (`GlobalState::main_loop` rewrites the URIs, with the names of its
/// workspace)
impl Incoming for Message {
    fn message(message: Message) -> Self {
        message
    }

    fn rejection(answer: Vec<u8>) -> Result<Self, Vec<u8>> {
        Err(answer)
    }
}

/// Where the server sends what is for the client, where it receives the
/// messages of the client, and the threads between them and the stream
pub type Channels<M, I = Message> = (Sender<M>, Receiver<I>, IoThreads);

/// A connection over standard input and output
pub fn stdio<M: Outgoing, I: Incoming>() -> io::Result<Channels<M, I>> {
    connection(io::stdin(), io::stdout())
}

/// A connection to the socket that the client listens on
pub fn connect<M: Outgoing, I: Incoming>(
    address: impl ToSocketAddrs,
) -> io::Result<Channels<M, I>> {
    let stream = TcpStream::connect(address)?;
    connection(stream.try_clone()?, stream)
}

/// A connection that reads the frames of `input` and writes to `output`
fn connection<M: Outgoing, I: Incoming>(
    input: impl Read + Send + 'static,
    output: impl Write + Send + 'static,
) -> io::Result<Channels<M, I>> {
    // The reader answers a frame that is no message itself
    let output = Arc::new(Mutex::new(output));
    let (sender, outgoing) = bounded::<M>(0);
    let (incoming, receiver) = bounded::<I>(0);
    let writer = {
        let output = Arc::clone(&output);
        spawn(move || write_messages(outgoing, &output))?
    };
    let reader = spawn(move || read_messages(&mut BufReader::new(input), &incoming, &output))?;
    Ok((sender, receiver, IoThreads { reader, writer }))
}

/// Start a thread. The system refuses one where it has no memory for its
/// stack, which is reported as that and not as a panic of `thread::spawn`.
pub fn spawn<T: Send + 'static>(
    work: impl FnOnce() -> T + Send + 'static,
) -> io::Result<thread::JoinHandle<T>> {
    thread::Builder::new()
        .spawn(work)
        .map_err(|_| io::Error::new(io::ErrorKind::OutOfMemory, "out of memory"))
}

/// Write the messages of the server until it sends no more.
fn write_messages<M: Outgoing>(
    outgoing: Receiver<M>,
    output: &Mutex<impl Write>,
) -> io::Result<()> {
    for message in outgoing {
        let mut output = output.lock().map_err(|_| io::Error::other("output lock"))?;
        message.write_frame(&mut *output)?;
    }
    Ok(())
}

/// Pass the messages of the client on until the stream ends or the client
/// sends `exit`. A frame that holds no message is answered with an error.
fn read_messages<I: Incoming>(
    input: &mut impl BufRead,
    incoming: &Sender<I>,
    output: &Mutex<impl Write>,
) -> io::Result<()> {
    while let Some(frame) = read_frame(input)? {
        let message = match frame {
            Frame::Message(message) => message,
            Frame::Rejected { code, message, id } => {
                match I::rejection(rejection(code, &message, &id)) {
                    Ok(rejection) => {
                        if incoming.send(rejection).is_err() {
                            break;
                        }
                    }
                    Err(answer) => write_rejection(output, &answer)?,
                }
                continue;
            }
        };
        let is_exit = matches!(&message, Message::Notification(n) if n.method == "exit");
        if incoming.send(I::message(message)).is_err() {
            // The server has ended
            break;
        }
        if is_exit {
            break;
        }
    }
    Ok(())
}

/// What a frame holds
enum Frame {
    Message(Message),
    /// No message: the error to answer
    Rejected {
        code: i32,
        message: String,
        /// The `id` of the request the frame holds, where it can be read;
        /// null otherwise
        id: serde_json::Value,
    },
}

/// Read one frame: `None` at the end of the stream.
///
/// A header block that cannot be read is answered and skipped up to its empty
/// line, where the next frame is looked for; only the end of the stream ends
/// the reading. Line ends may be `\r\n` or `\n`.
fn read_frame(input: &mut impl BufRead) -> io::Result<Option<Frame>> {
    Ok(read_content(input, MAX_CONTENT_LENGTH)?.map(|content| {
        let text = match content {
            Ok(text) => text,
            Err(rejected) => return rejected,
        };
        if more_values_than(&text, MAX_VALUES) {
            return Frame::Rejected {
                code: INVALID_REQUEST,
                message: format!("a message of more than {MAX_VALUES} JSON values"),
                id: request_id_of_head(&text[..text.len().min(HEAD)]),
            };
        }
        parse(&text)
    }))
}

/// Reads the content of one frame, of at most `longest` bytes: `None` at the
/// end of the stream, and why the content was not read otherwise.
fn read_content(
    input: &mut impl BufRead,
    longest: u64,
) -> io::Result<Option<Result<Vec<u8>, Frame>>> {
    let null = serde_json::Value::Null;
    let rejected = |code, message, id| Ok(Some(Err(Frame::Rejected { code, message, id })));
    let length = match read_header(input)? {
        None => return Ok(None),
        Some(Ok(length)) => length,
        Some(Err(message)) => return rejected(PARSE_ERROR, message, null),
    };
    let mut content = input.take(length);
    if length > longest {
        // Skip the content, so that the next frame is read. Its first bytes
        // say which request it is, if it is one: that request is answered
        let mut head = Vec::new();
        (&mut content).take(HEAD as u64).read_to_end(&mut head)?;
        io::copy(&mut content, &mut io::sink())?;
        let message = format!("a message of {length} bytes is longer than {longest} bytes");
        return rejected(INVALID_REQUEST, message, request_id_of_head(&head));
    }
    // The buffer grows with what arrives, not with what the header claims
    let mut text = Vec::new();
    content.read_to_end(&mut text)?;
    if (text.len() as u64) < length {
        tracing::warn!("the stream ends inside a message");
        return Ok(None);
    }
    Ok(Some(Ok(text)))
}

/// Reads the content of a frame of a worker: `None` at the end of its
/// output, and why there is no content when it wrote something else or more
/// than [`MAX_WORKER_CONTENT_LENGTH`].
pub(crate) fn read_from_worker(
    input: &mut impl BufRead,
) -> io::Result<Option<Result<Vec<u8>, String>>> {
    let content = read_content(input, MAX_WORKER_CONTENT_LENGTH)?;
    Ok(content.map(|content| {
        content.map_err(|rejected| match rejected {
            Frame::Rejected { message, .. } => message,
            Frame::Message(_) => String::new(),
        })
    }))
}

/// How much of a frame that is not read is looked at for the `id` of the
/// request it holds
const HEAD: usize = 1 << 12;

/// The longest `id` that is read from the head of a frame
const MAX_HEAD_ID: usize = 256;

/// The `id` of the request whose text starts with `head`, or null: the
/// value of the member `id` of the object, if it is a string or an integer
/// of 32 bits that ends within `head`, and no member before it says that the
/// object is a response (`result`, `error`).
fn request_id_of_head(head: &[u8]) -> serde_json::Value {
    head_id(head).unwrap_or(serde_json::Value::Null)
}

fn head_id(head: &[u8]) -> Option<serde_json::Value> {
    let mut at = 0;
    let space = |at: &mut usize| {
        while head.get(*at).is_some_and(u8::is_ascii_whitespace) {
            *at += 1;
        }
    };
    // The end of the string that starts at `at`, after its closing quote
    let string_end = |at: usize| {
        let mut end = at + 1;
        loop {
            match head.get(end)? {
                b'\\' => end += 2,
                b'"' => return Some(end + 1),
                _ => end += 1,
            }
        }
    };
    space(&mut at);
    if *head.get(at)? != b'{' {
        return None;
    }
    at += 1;
    loop {
        space(&mut at);
        if *head.get(at)? != b'"' {
            return None;
        }
        let key_end = string_end(at)?;
        let key = &head[at + 1..key_end - 1];
        at = key_end;
        space(&mut at);
        if *head.get(at)? != b':' {
            return None;
        }
        at += 1;
        space(&mut at);
        // The end of the value: of a string, of what is nested, or of a
        // number or a name
        let start = at;
        let mut depth = 0usize;
        loop {
            match head.get(at)? {
                b'"' => at = string_end(at)?,
                b'{' | b'[' => {
                    depth += 1;
                    at += 1;
                }
                b'}' | b']' if depth > 0 => {
                    depth -= 1;
                    at += 1;
                }
                b',' | b'}' if depth == 0 => break,
                _ => at += 1,
            }
            if depth == 0 && matches!(head[start], b'"' | b'{' | b'[') {
                break;
            }
        }
        let value = &head[start..at];
        match key {
            b"result" | b"error" => return None,
            b"id" if value.len() <= MAX_HEAD_ID => {
                let id = serde_json::from_slice::<serde_json::Value>(value).ok()?;
                let is_id = id.is_string() || is_integer_id(&id);
                return is_id.then_some(id);
            }
            b"id" => return None,
            _ => {}
        }
        space(&mut at);
        if *head.get(at)? != b',' {
            return None;
        }
        at += 1;
    }
}

/// Whether a JSON text holds more than `most` values. Counts what starts or
/// separates values outside of strings, which is at least the number of
/// values of a text that is JSON.
fn more_values_than(text: &[u8], most: usize) -> bool {
    let (mut values, mut in_string, mut escaped) = (0usize, false, false);
    for byte in text {
        match (in_string, byte) {
            (true, _) if escaped => escaped = false,
            (true, b'\\') => escaped = true,
            (true, b'"') => in_string = false,
            (true, _) => {}
            (false, b'"') => in_string = true,
            (false, b',' | b'[' | b'{') => values += 1,
            (false, _) => {}
        }
    }
    values > most
}

/// Read the header block of a frame up to its empty line: the length of the
/// content, or what is wrong with the block. `None` at the end of the stream.
fn read_header(input: &mut impl BufRead) -> io::Result<Option<Result<u64, String>>> {
    let mut content_length = None;
    let mut problem = None;
    let mut line = Vec::new();
    loop {
        let Some(complete) = read_header_line(input, &mut line)? else {
            return Ok(None);
        };
        let header = String::from_utf8_lossy(&line);
        let header = header.trim_end_matches(['\r', '\n']);
        if header.is_empty() && complete {
            break;
        }
        // The content of a frame whose length was not known runs into the
        // header of the next frame: that header starts the block anew
        let header = match find_content_length(header) {
            Some(start) if start > 0 => {
                (content_length, problem) = (None, None);
                &header[start..]
            }
            _ => header,
        };
        let field = header
            .split_once(':')
            .map(|(name, value)| (name, value.trim()));
        match field {
            _ if !complete => problem = problem.or(Some("an LSP header line is too long".into())),
            None => problem = problem.or(Some(format!("malformed LSP header: {header:?}"))),
            Some((name, value)) if name.eq_ignore_ascii_case("Content-Length") => {
                match value.parse::<u64>() {
                    Ok(length) if content_length.is_some_and(|known| known != length) => {
                        problem = problem.or(Some("two different Content-Length headers".into()));
                    }
                    Ok(length) => content_length = Some(length),
                    Err(_) => {
                        problem = problem.or(Some(format!("malformed Content-Length: {value:?}")));
                    }
                }
            }
            Some(_) => {}
        }
    }
    Ok(Some(match (problem, content_length) {
        (Some(problem), _) => Err(problem),
        (None, None) => Err("no Content-Length header".to_string()),
        (None, Some(length)) => Ok(length),
    }))
}

/// Where `Content-Length:` starts in a header line, whatever its case.
fn find_content_length(header: &str) -> Option<usize> {
    const NAME: &[u8] = b"content-length:";
    header
        .as_bytes()
        .windows(NAME.len())
        .position(|window| window.eq_ignore_ascii_case(NAME))
        .filter(|start| header.is_char_boundary(*start))
}

/// Read one line of a header block into `line`, at most
/// [`MAX_HEADER_LINE`] bytes of it: whether the line ends there (`false`: it
/// goes on, and the next call reads more of it). `None` at the end of the
/// stream.
fn read_header_line(input: &mut impl BufRead, line: &mut Vec<u8>) -> io::Result<Option<bool>> {
    line.clear();
    if input.take(MAX_HEADER_LINE).read_until(b'\n', line)? == 0 {
        return Ok(None);
    }
    Ok(Some(line.ends_with(b"\n")))
}

/// The message that the content of a frame is, or why it is none.
fn parse(text: &[u8]) -> Frame {
    let value = match serde_json::from_slice::<serde_json::Value>(text) {
        // The one place where a URI of the client enters the server
        Ok(mut value) => {
            crate::uri::canonical_message(&mut value);
            value
        }
        Err(error) => {
            return Frame::Rejected {
                code: PARSE_ERROR,
                message: format!("malformed LSP payload: {error}"),
                id: serde_json::Value::Null,
            };
        }
    };
    // What the object says it is. `lsp-server` reads a request whose `id`
    // it cannot read as a notification, and an object with an `id` and
    // nothing else as a response: neither is answered then, and JSON-RPC
    // wants an answer to everything that has an `id`
    let has = |name: &str| value.get(name).is_some();
    let (has_id, has_method) = (has("id"), has("method"));
    let has_outcome = has("result") || has("error");
    // What is refused is answered with its `id`, if it has one that can be
    // one and is not itself an answer
    let id = match value.get("id") {
        Some(id) if !has_outcome && (id.is_string() || is_integer_id(id)) => id.clone(),
        _ => serde_json::Value::Null,
    };
    match serde_json::from_value(value) {
        Ok(Message::Notification(_)) if has_id => Frame::Rejected {
            code: INVALID_REQUEST,
            message: "the id of a request is a string or an integer of 32 bits".to_string(),
            id,
        },
        Ok(Message::Response(_)) if has_method || !has_outcome => Frame::Rejected {
            code: INVALID_REQUEST,
            message: "neither a request (a method that is a string) nor a response (a result \
                      or an error)"
                .to_string(),
            id,
        },
        Ok(message) => Frame::Message(message),
        Err(error) => Frame::Rejected {
            code: INVALID_REQUEST,
            message: format!("not a JSON-RPC message: {error}"),
            id,
        },
    }
}

fn is_integer_id(id: &serde_json::Value) -> bool {
    id.as_i64().is_some_and(|id| i32::try_from(id).is_ok())
}

/// Answer a frame that holds no message, with the `id` of the request it
/// holds. JSON-RPC 2.0: the `id` of the answer is null when that of the
/// request could not be read.
#[cfg(test)]
fn reject(
    output: &Mutex<impl Write>,
    code: i32,
    message: &str,
    id: &serde_json::Value,
) -> io::Result<()> {
    write_rejection(output, &rejection(code, message, id))
}

/// The answer to a frame that held no message, as the body of a frame
fn rejection(code: i32, message: &str, id: &serde_json::Value) -> Vec<u8> {
    tracing::warn!("rejected a frame: {message}");
    let answer = serde_json::json!({
        "jsonrpc": "2.0",
        "id": id,
        "error": {"code": code, "message": message},
    });
    answer.to_string().into_bytes()
}

fn write_rejection(output: &Mutex<impl Write>, answer: &[u8]) -> io::Result<()> {
    let mut output = output.lock().map_err(|_| io::Error::other("output lock"))?;
    write!(output, "Content-Length: {}\r\n\r\n", answer.len())?;
    output.write_all(answer)?;
    output.flush()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn frames(bytes: &[u8]) -> Vec<String> {
        let mut input = bytes;
        let mut frames = vec![];
        loop {
            match read_frame(&mut input) {
                Ok(None) => break,
                Ok(Some(Frame::Message(message))) => frames.push(match message {
                    Message::Request(request) => format!("request {}", request.method),
                    Message::Notification(n) => format!("notification {}", n.method),
                    Message::Response(_) => "response".to_string(),
                }),
                Ok(Some(Frame::Rejected { code, .. })) => frames.push(format!("rejected {code}")),
                Err(error) => {
                    frames.push(format!("error {:?}", error.kind()));
                    break;
                }
            }
        }
        frames
    }

    const EXIT: &[u8] = b"Content-Length: 33\r\n\r\n{\"jsonrpc\":\"2.0\",\"method\":\"exit\"}";

    #[test]
    fn values_are_counted_outside_of_strings() {
        assert!(!more_values_than(br#"{"a":[1,2,3],"b":"x,[{\",,"}"#, 5));
        assert!(more_values_than(br#"{"a":[1,2,3],"b":"x"}"#, 4));
        let many = format!("[{}1]", "1,".repeat(MAX_VALUES));
        let frame = format!("Content-Length: {}\r\n\r\n{many}", many.len());
        assert_eq!(frames(frame.as_bytes()), ["rejected -32600"]);
        // The text of a document is one value, whatever is in it
        let text = ",[{".repeat(MAX_VALUES);
        let open = format!(r#"{{"jsonrpc":"2.0","method":"m","params":{{"text":"{text}"}}}}"#);
        let frame = format!("Content-Length: {}\r\n\r\n{open}", open.len());
        assert_eq!(frames(frame.as_bytes()), ["notification m"]);
    }

    #[test]
    fn messages() {
        assert_eq!(frames(EXIT), ["notification exit"]);
        let typed = b"Content-Type: x\r\ncontent-length: 2\r\n\r\n{}";
        assert_eq!(frames(typed), ["rejected -32600"]);
    }

    /// The inputs of the third review of unit F, finding 5: the next frame
    /// is read after each
    #[test]
    fn frames_that_hold_no_message() {
        let bad_json = [b"Content-Length: 5\r\n\r\n{bad}", EXIT].concat();
        assert_eq!(frames(&bad_json), ["rejected -32700", "notification exit"]);
        let not_a_message = [b"Content-Length: 2\r\n\r\n[]", EXIT].concat();
        assert_eq!(
            frames(&not_a_message),
            ["rejected -32600", "notification exit"]
        );
    }

    /// Sixth review of unit F, finding 9: what has an `id` and is no
    /// request is answered
    #[test]
    fn requests_and_responses_that_are_none() {
        let frame = |content: &str| {
            let header = format!("Content-Length: {}\r\n\r\n", content.len());
            frames(&[header.as_bytes(), content.as_bytes()].concat())
        };
        for id in [
            "null",
            "1.5",
            "{\"a\":1}",
            "123456789012345678901234567890",
            "[1]",
            "true",
        ] {
            let request = format!("{{\"jsonrpc\":\"2.0\",\"id\":{id},\"method\":\"m\"}}");
            assert_eq!(frame(&request), ["rejected -32600"], "{id}");
        }
        for id in ["1", "-1", "\"a\"", "2147483647"] {
            let request = format!("{{\"jsonrpc\":\"2.0\",\"id\":{id},\"method\":\"m\"}}");
            assert_eq!(frame(&request), ["request m"], "{id}");
        }
        assert_eq!(frame("{\"id\":1,\"method\":5}"), ["rejected -32600"]);
        assert_eq!(frame("{\"id\":1}"), ["rejected -32600"]);
        assert_eq!(frame("{\"id\":1,\"result\":null}"), ["response"]);
        assert_eq!(
            frame("{\"id\":1,\"error\":{\"code\":1,\"message\":\"\"}}"),
            ["response"]
        );
        assert_eq!(frame("{\"method\":\"m\"}"), ["notification m"]);
    }

    /// The length is not allocated: the content is skipped as far as it comes
    #[test]
    fn content_length_beyond_the_limit() {
        let huge = b"Content-Length: 99999999999999\r\n\r\n{}";
        assert_eq!(frames(huge), ["rejected -32600"]);
    }

    /// The inputs of the fourth review of unit F, finding 3: a header block
    /// that cannot be read is answered, and the next frame is read
    #[test]
    fn header_blocks_that_cannot_be_read() {
        let headers: [&[u8]; 9] = [
            b"Content-Length: abc\r\n\r\n",
            b"Content-Length: -1\r\n\r\n",
            b"Content-Length: 99999999999999999999999\r\n\r\n",
            b"Content-Type: x\r\n\r\n",
            b"garbage\r\n\r\n",
            b"\r\n",
            b"Content-Length: 2\r\nContent-Length: 3\r\n\r\n",
            b"\xff\xfe\x00\r\n\r\n",
            b"Content-Length: x\r\n\r\n{}",
        ];
        for header in headers {
            let stream = [header, EXIT].concat();
            assert_eq!(
                frames(&stream),
                ["rejected -32700", "notification exit"],
                "{:?}",
                String::from_utf8_lossy(header)
            );
        }
        let long_line = [&[b'x'; 10_000][..], b"\r\n\r\n", EXIT].concat();
        assert_eq!(frames(&long_line), ["rejected -32700", "notification exit"]);
    }

    #[test]
    fn line_ends_and_spaces_of_the_header() {
        let line_feeds = b"Content-Length: 33\n\n{\"jsonrpc\":\"2.0\",\"method\":\"exit\"}";
        assert_eq!(frames(line_feeds), ["notification exit"]);
        let no_space = b"content-length:33\r\n\r\n{\"jsonrpc\":\"2.0\",\"method\":\"exit\"}";
        assert_eq!(frames(no_space), ["notification exit"]);
        let twice = [b"Content-Length: 33\r\n".as_slice(), EXIT].concat();
        assert_eq!(frames(&twice), ["notification exit"]);
    }

    /// The stream ends inside a frame: the reading ends, without an error
    #[test]
    fn streams_that_end_inside_a_frame() {
        assert_eq!(frames(b"Content-Length: 9\r\n\r\n{}"), [] as [&str; 0]);
        assert_eq!(frames(b"Content-Length: 9\r\n"), [] as [&str; 0]);
        assert_eq!(frames(b"nonsense\n"), [] as [&str; 0]);
    }

    #[test]
    fn the_id_of_a_request_that_is_not_read() {
        let id = |head: &str| request_id_of_head(head.as_bytes()).to_string();
        assert_eq!(
            id(r#"{"jsonrpc":"2.0","id":777,"method":"m","params":{"x":"aaa"#),
            "777"
        );
        assert_eq!(id(r#" { "id" : "a\"b" , "method""#), r#""a\"b""#);
        assert_eq!(
            id(r#"{"method":"m","params":{"a":[1,{"id":3}],"b":"}"},"id":-5,"#),
            "-5"
        );
        // Not within the head, not an id, an answer, or no object
        assert_eq!(id(r#"{"method":"m","params":{"id":3,"x":"aaa"#), "null");
        assert_eq!(id(r#"{"id":77"#), "null");
        assert_eq!(id(r#"{"id":4294967296,"method":"m"}"#), "null");
        assert_eq!(id(r#"{"id":1.5,"method":"m"}"#), "null");
        assert_eq!(id(r#"{"id":[1],"method":"m"}"#), "null");
        assert_eq!(id(r#"{"result":{},"id":1}"#), "null");
        assert_eq!(id(r#"[{"id":1}]"#), "null");
        assert_eq!(id(""), "null");
        let long = format!(r#"{{"id":"{}","method":"m"}}"#, "a".repeat(MAX_HEAD_ID));
        assert_eq!(id(&long), "null");
        // Every prefix of a request: its id or null, and no panic
        let request = r#"{"jsonrpc":"2.0","id":"q\\","method":"m\"","params":[{"a":"]"}]}"#;
        for end in 0..=request.len() {
            let found = id(&request[..end]);
            assert!(found == "null" || found == r#""q\\""#, "{end}: {found}");
        }
        // The frames that are refused are answered with it
        let body = r#"{"jsonrpc":"2.0","id":7,"method":5}"#;
        let frame = format!("Content-Length: {}\r\n\r\n{body}", body.len());
        let answered = |mut frame: &[u8]| match read_frame(&mut frame) {
            Ok(Some(Frame::Rejected { id, .. })) => id.to_string(),
            _ => "no rejection".to_string(),
        };
        assert_eq!(answered(frame.as_bytes()), "7");
        let long = format!(
            "Content-Length: {}\r\n\r\n{{\"id\":8,\"method\":\"m\",\"params\":\"",
            MAX_CONTENT_LENGTH + 1
        );
        assert_eq!(answered(long.as_bytes()), "8");
    }

    #[test]
    fn rejection_is_a_json_rpc_error_without_id() {
        let output = Mutex::new(Vec::new());
        reject(&output, PARSE_ERROR, "no", &serde_json::Value::Null).unwrap();
        let written = String::from_utf8(output.into_inner().unwrap()).unwrap();
        let (header, body) = written.split_once("\r\n\r\n").unwrap();
        assert_eq!(header, format!("Content-Length: {}", body.len()));
        let body: serde_json::Value = serde_json::from_str(body).unwrap();
        assert_eq!(body["id"], serde_json::Value::Null);
        assert_eq!(body["error"]["code"], PARSE_ERROR);
    }
}
