//! A command-line option parser that behaves like scopt 4.1.0, the Scala
//! library the reference FPP tools use.
//!
//! The reference tools get their usage text, their option syntax and their
//! option error messages from scopt, so a drop-in replacement has to reproduce
//! them byte for byte. This module implements the subset of scopt that the FPP
//! tools use:
//!
//! * `--name value`, `--name=value`, `--name:value` and the same with a short
//!   name (`-n value`, `-n=value`, `-n:value`);
//! * groups of short options (`-ae` is `-a -e`);
//! * `--`, after which every argument is positional;
//! * options that may occur at most once: a second occurrence is reported as
//!   an unknown option, as scopt does;
//! * `help` and `version` options, which print and stop the parse at once;
//! * errors as `Error: <message>` lines on standard error, followed by
//!   `Try --help for more information.`

use std::collections::HashMap;

/// The widest first column of the usage text, in characters.
const COLUMN_1_MAX_LENGTH: usize = 25;
/// The indentation of an option in the usage text.
const INDENT: &str = "  ";

/// Checks a positional argument; returns the error message if it is invalid.
pub type Validator = fn(&str) -> Result<(), String>;

/// What an option does when it occurs on the command line.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum OptionKind {
    /// Print the usage text and stop.
    Help,
    /// Print the header (program name and version) and stop.
    Version,
    /// Record that the option occurred.
    Flag,
    /// Record the value that follows the option.
    Value,
}

/// One element of a command-line specification, in declaration order.
#[derive(Clone, Debug)]
enum Item {
    Option {
        kind: OptionKind,
        short: char,
        long: &'static str,
        value_name: &'static str,
        text: &'static str,
    },
    Argument {
        name: &'static str,
        required: bool,
        text: &'static str,
        validate: Option<Validator>,
    },
    Note(&'static str),
}

/// The specification of the command line of one tool.
///
/// Items are shown in the usage text in the order in which they are added,
/// as with scopt's `OParser.sequence`.
#[derive(Clone, Debug)]
pub struct Parser {
    program: &'static str,
    version: String,
    items: Vec<Item>,
}

/// The outcome of parsing a command line.
#[derive(Debug, PartialEq, Eq)]
pub enum Parsed {
    /// The command line is valid.
    Matches(Matches),
    /// The parser has written output and the tool must exit with this status.
    Exit(i32),
}

/// The options and arguments found on a valid command line.
#[derive(Debug, Default, PartialEq, Eq)]
pub struct Matches {
    flags: Vec<&'static str>,
    values: HashMap<&'static str, String>,
    arguments: Vec<String>,
}

impl Matches {
    /// Whether the flag with the long name `long` occurred.
    pub fn flag(&self, long: &str) -> bool {
        self.flags.contains(&long)
    }

    /// The value of the option with the long name `long`, if it occurred.
    pub fn value(&self, long: &str) -> Option<&str> {
        self.values.get(long).map(String::as_str)
    }

    /// The comma-separated values of the option with the long name `long`
    /// (scopt's `Seq[String]` options); empty if the option did not occur.
    pub fn values(&self, long: &str) -> Vec<String> {
        self.value(long)
            .map(|value| value.split(',').map(str::to_string).collect())
            .unwrap_or_default()
    }

    /// The positional arguments, in command-line order.
    pub fn arguments(&self) -> &[String] {
        &self.arguments
    }
}

impl Parser {
    /// Create the specification of the program `program` at version `version`.
    pub fn new(program: &'static str, version: impl Into<String>) -> Parser {
        Parser {
            program,
            version: version.into(),
            items: Vec::new(),
        }
    }

    fn option(
        mut self,
        kind: OptionKind,
        short: char,
        long: &'static str,
        value_name: &'static str,
        text: &'static str,
    ) -> Parser {
        self.items.push(Item::Option {
            kind,
            short,
            long,
            value_name,
            text,
        });
        self
    }

    /// Add the option that prints the usage text.
    pub fn help(self, short: char, long: &'static str, text: &'static str) -> Parser {
        self.option(OptionKind::Help, short, long, "", text)
    }

    /// Add the option that prints the program name and version.
    pub fn version(self, short: char, long: &'static str, text: &'static str) -> Parser {
        self.option(OptionKind::Version, short, long, "", text)
    }

    /// Add an option that takes no value.
    pub fn flag(self, short: char, long: &'static str, text: &'static str) -> Parser {
        self.option(OptionKind::Flag, short, long, "", text)
    }

    /// Add an option that takes a value, shown as `value_name` in the usage text.
    pub fn value(
        self,
        short: char,
        long: &'static str,
        value_name: &'static str,
        text: &'static str,
    ) -> Parser {
        self.option(OptionKind::Value, short, long, value_name, text)
    }

    /// Add the optional, repeatable positional argument `name`.
    pub fn optional_arguments(mut self, name: &'static str, text: &'static str) -> Parser {
        self.items.push(Item::Argument {
            name,
            required: false,
            text,
            validate: None,
        });
        self
    }

    /// Add the required, repeatable positional argument `name`.
    pub fn required_arguments(mut self, name: &'static str, text: &'static str) -> Parser {
        self.items.push(Item::Argument {
            name,
            required: true,
            text,
            validate: None,
        });
        self
    }

    /// Add the required positional argument `name`, checked by `validate`,
    /// which returns the error message for an invalid argument.
    pub fn validated_argument(mut self, name: &'static str, validate: Validator) -> Parser {
        self.items.push(Item::Argument {
            name,
            required: true,
            text: "",
            validate: Some(validate),
        });
        self
    }

    /// Add free text to the usage text.
    pub fn note(mut self, text: &'static str) -> Parser {
        self.items.push(Item::Note(text));
        self
    }

    /// The first line of the usage text: the program name and its version.
    pub fn header(&self) -> String {
        format!("{} {}", self.program, self.version)
    }

    /// The usage text, without a trailing newline.
    pub fn usage(&self) -> String {
        let mut usage = format!("{}\nUsage: {}", self.header(), self.program);
        if self
            .items
            .iter()
            .any(|item| matches!(item, Item::Option { .. }))
        {
            usage.push_str(" [options]");
        }
        for item in &self.items {
            if let Item::Argument { name, required, .. } = item {
                usage.push_str(&if *required {
                    format!(" {name}")
                } else {
                    format!(" [{name}]")
                });
            }
        }
        let column_1 = self
            .items
            .iter()
            .filter_map(Item::short_description)
            .map(|description| description.chars().count() + INDENT.len())
            .max()
            .unwrap_or(0)
            .min(COLUMN_1_MAX_LENGTH);
        let descriptions: Vec<String> = self
            .items
            .iter()
            .map(|item| item.description(column_1))
            .collect();
        usage.push_str("\n\n");
        usage.push_str(&descriptions.join("\n"));
        usage
    }

    /// Parse the command-line arguments `args` (without the program name).
    ///
    /// Usage text and version go to standard output and errors go to standard
    /// error, as the reference tools write them.
    pub fn parse(&self, args: &[String]) -> Parsed {
        let mut out = String::new();
        let mut err = String::new();
        let parsed = self.parse_to(args, &mut out, &mut err);
        crate::output::write_stdout(&out);
        crate::output::write_stderr(&err);
        parsed
    }

    /// Parse `args`, appending what the parser prints on standard output to
    /// `out` and what it prints on standard error to `err`.
    pub fn parse_to(&self, args: &[String], out: &mut String, err: &mut String) -> Parsed {
        let mut state = ParseState {
            parser: self,
            matches: Matches::default(),
            seen: Vec::new(),
            errors: 0,
            out,
            err,
        };
        let mut args = args.iter();
        while let Some(arg) = args.next() {
            if arg == "--" {
                // scopt drops every `--`, also those after the first.
                for arg in args.by_ref().filter(|arg| *arg != "--") {
                    state.argument(arg);
                }
            } else if !arg.starts_with('-') || arg == "-" {
                state.argument(arg);
            } else if let Some(exit) = state.option_token(arg, &mut args) {
                return exit;
            }
        }
        state.finish()
    }

    /// Find the option that the token `name` (`-x` or `--long`) names.
    fn find_option(&self, name: &str) -> Option<(OptionKind, &'static str)> {
        self.items.iter().find_map(|item| match item {
            Item::Option {
                kind, short, long, ..
            } if name.strip_prefix("--") == Some(long)
                || name
                    .strip_prefix('-')
                    .is_some_and(|s| s.chars().eq([*short])) =>
            {
                Some((*kind, *long))
            }
            _ => None,
        })
    }
}

impl Item {
    /// The first column of the item in the usage text; `None` for a note.
    fn short_description(&self) -> Option<String> {
        match self {
            Item::Option {
                short,
                long,
                value_name,
                ..
            } => Some(if value_name.is_empty() {
                format!("-{short}, --{long}")
            } else {
                format!("-{short}, --{long} {value_name}")
            }),
            Item::Argument { name, .. } => Some((*name).to_string()),
            Item::Note(_) => None,
        }
    }

    /// The lines of the item in the usage text, given the width of the first
    /// column.
    fn description(&self, column_1: usize) -> String {
        let (name, text) = match self {
            Item::Note(text) => return (*text).to_string(),
            Item::Option { text, .. } | Item::Argument { text, .. } => {
                (self.short_description().unwrap_or_default(), text)
            }
        };
        if text.is_empty() {
            return format!("{INDENT}{name}");
        }
        let length = name.chars().count() + INDENT.len();
        if length <= column_1 {
            let padding = " ".repeat(column_1 - length);
            format!("{INDENT}{name}{INDENT}{padding}{text}")
        } else {
            let padding = " ".repeat(column_1 + INDENT.len());
            format!("{INDENT}{name}\n{padding}{text}")
        }
    }
}

/// The state of one parse.
struct ParseState<'a> {
    parser: &'a Parser,
    matches: Matches,
    /// The long names of the options seen so far. Each option may occur once.
    seen: Vec<&'static str>,
    errors: usize,
    out: &'a mut String,
    err: &'a mut String,
}

impl ParseState<'_> {
    fn error(&mut self, message: &str) {
        self.errors += 1;
        self.err.push_str(&format!("Error: {message}\n"));
    }

    /// Handle a positional argument.
    fn argument(&mut self, arg: &str) {
        let validate = self.parser.items.iter().find_map(|item| match item {
            Item::Argument { validate, .. } => Some(*validate),
            _ => None,
        });
        match validate {
            None => self.error(&format!("Unknown argument '{arg}'")),
            Some(validate) => {
                if let Some(Err(message)) = validate.map(|validate| validate(arg)) {
                    self.error(&message);
                }
                self.matches.arguments.push(arg.to_string());
            }
        }
    }

    /// Handle a token that starts with `-`, taking the value of the option
    /// from `rest` if the option needs one. Returns the outcome of the parse
    /// if the token ends it.
    fn option_token<'s>(
        &mut self,
        token: &str,
        rest: &mut impl Iterator<Item = &'s String>,
    ) -> Option<Parsed> {
        let (name, inline_value) = match token.find(['=', ':']) {
            Some(i) => (&token[..i], Some(token[i + 1..].to_string())),
            None => (token, None),
        };
        let Some((kind, long)) = self.parser.find_option(name) else {
            return self.short_option_group(token, rest);
        };
        if self.seen.contains(&long) {
            self.error(&format!("Unknown option {token}"));
            return None;
        }
        self.seen.push(long);
        match kind {
            OptionKind::Help => {
                self.out.push_str(&self.parser.usage());
                self.out.push('\n');
                return Some(Parsed::Exit(0));
            }
            OptionKind::Version => {
                self.out.push_str(&self.parser.header());
                self.out.push('\n');
                return Some(Parsed::Exit(0));
            }
            OptionKind::Flag => self.matches.flags.push(long),
            OptionKind::Value => match inline_value.or_else(|| rest.next().cloned()) {
                Some(value) => {
                    self.matches.values.insert(long, value);
                }
                None => self.error(&format!("Missing value after {token}")),
            },
        }
        None
    }

    /// Handle a token that names no option by itself: a group of short
    /// options such as `-ae`, or an unknown option.
    ///
    /// As in scopt, a token groups options if its first letter is an option
    /// that takes no value and has not occurred yet; the rest of the token is
    /// then handled as a token of its own (`-ae` as `-a` and `-e`).
    fn short_option_group<'s>(
        &mut self,
        token: &str,
        rest: &mut impl Iterator<Item = &'s String>,
    ) -> Option<Parsed> {
        let mut letters = token.strip_prefix('-').unwrap_or("").chars();
        let first = letters.next().map(|letter| format!("-{letter}"));
        let remainder = letters.as_str();
        let groupable = first.filter(|first| {
            !remainder.is_empty()
                && self.parser.find_option(first).is_some_and(|(kind, long)| {
                    kind != OptionKind::Value && !self.seen.contains(&long)
                })
        });
        let Some(first) = groupable else {
            self.error(&format!("Unknown option {token}"));
            return None;
        };
        if let Some(exit) = self.option_token(&first, rest) {
            return Some(exit);
        }
        let remainder = format!("-{remainder}");
        // An option that takes a value cannot be the last letter of a group.
        if matches!(
            self.parser.find_option(&remainder),
            Some((OptionKind::Value, _))
        ) {
            self.error(&format!("Unknown option {remainder}"));
            return None;
        }
        self.option_token(&remainder, rest)
    }

    /// Check the required arguments and finish the parse.
    fn finish(mut self) -> Parsed {
        let missing = self.parser.items.iter().find_map(|item| match item {
            Item::Argument {
                name,
                required: true,
                ..
            } if self.matches.arguments.is_empty() => Some(*name),
            _ => None,
        });
        if let Some(name) = missing {
            self.error(&format!("Missing argument {name}"));
        }
        if self.errors > 0 {
            self.err.push_str("Try --help for more information.\n");
            return Parsed::Exit(1);
        }
        Parsed::Matches(self.matches)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn parser() -> Parser {
        Parser::new("fpp-test", "v1")
            .help('h', "help", "print this message and exit")
            .flag('a', "ast", "print the ast")
            .value(
                'u',
                "unconnected",
                "<file>",
                "write unconnected ports to file",
            )
            .value('i', "imports", "<file1>,<file2>...", "files to import")
            .optional_arguments("file ...", "input files")
    }

    fn parse(args: &[&str]) -> (Parsed, String, String) {
        let args: Vec<String> = args.iter().map(|arg| (*arg).to_string()).collect();
        let (mut out, mut err) = (String::new(), String::new());
        let parsed = parser().parse_to(&args, &mut out, &mut err);
        (parsed, out, err)
    }

    fn matches(args: &[&str]) -> Matches {
        match parse(args) {
            (Parsed::Matches(matches), ..) => matches,
            other => panic!("expected matches, got {other:?}"),
        }
    }

    #[test]
    fn every_double_dash_is_dropped() {
        assert_eq!(matches(&["--", "--", "a.fpp"]).arguments(), ["a.fpp"]);
        assert_eq!(matches(&["--", "-a", "--"]).arguments(), ["-a"]);
        assert!(matches(&["--", "--"]).arguments().is_empty());
    }

    #[test]
    fn value_option_cannot_end_a_group() {
        let (_, out, err) = parse(&["-au"]);
        assert_eq!(out, "");
        assert!(err.starts_with("Error: Unknown option -u\n"), "{err}");
    }

    #[test]
    fn usage_wraps_long_options() {
        assert_eq!(
            parser().usage(),
            "fpp-test v1
Usage: fpp-test [options] [file ...]

  -h, --help               print this message and exit
  -a, --ast                print the ast
  -u, --unconnected <file>
                           write unconnected ports to file
  -i, --imports <file1>,<file2>...
                           files to import
  file ...                 input files"
        );
    }

    #[test]
    fn usage_fits_first_column_to_longest_option() {
        let usage = Parser::new("p", "v")
            .help('h', "help", "print this message and exit")
            .required_arguments("file ...", "files to translate")
            .usage();
        assert_eq!(
            usage,
            "p v\nUsage: p [options] file ...\n\n  -h, --help  print this message and exit\n  file ...    files to translate"
        );
    }

    #[test]
    fn values_and_arguments() {
        let m = matches(&["-a", "x.fpp", "--unconnected=u.txt", "-i", "a,b", "y.fpp"]);
        assert!(m.flag("ast"));
        assert_eq!(m.value("unconnected"), Some("u.txt"));
        assert_eq!(m.values("imports"), ["a", "b"]);
        assert_eq!(m.arguments(), ["x.fpp", "y.fpp"]);
        assert_eq!(matches(&["-u:u.txt"]).value("unconnected"), Some("u.txt"));
    }

    #[test]
    fn double_dash_makes_the_rest_positional() {
        assert_eq!(matches(&["--", "-u", "-x"]).arguments(), ["-u", "-x"]);
        assert_eq!(matches(&["-"]).arguments(), ["-"]);
    }

    #[test]
    fn short_option_groups() {
        let (parsed, out, err) = parse(&["-ah"]);
        assert_eq!(parsed, Parsed::Exit(0));
        assert!(out.starts_with("fpp-test v1\nUsage:"), "{out}");
        assert_eq!(err, "");
    }

    #[test]
    fn errors() {
        let try_help = "Try --help for more information.\n";
        let cases = [
            (
                vec!["--bogus", "-z"],
                "Error: Unknown option --bogus\nError: Unknown option -z\n",
            ),
            (vec!["-u"], "Error: Missing value after -u\n"),
            (vec!["-a", "-a"], "Error: Unknown option -a\n"),
            (vec!["-aa"], "Error: Unknown option -a\n"),
            (vec!["-ax"], "Error: Unknown option -x\n"),
            (vec!["--a"], "Error: Unknown option --a\n"),
            (vec!["-e-a"], "Error: Unknown option -e-a\n"),
            (vec!["-a-e"], "Error: Unknown option --e\n"),
            (vec!["-a.b"], "Error: Unknown option -.b\n"),
            (vec!["-ufoo"], "Error: Unknown option -ufoo\n"),
            (vec!["-xa"], "Error: Unknown option -xa\n"),
        ];
        for (args, expected) in cases {
            let (parsed, out, err) = parse(&args);
            assert_eq!(parsed, Parsed::Exit(1), "{args:?}");
            assert_eq!(out, "");
            assert_eq!(err, format!("{expected}{try_help}"), "{args:?}");
        }
    }

    #[test]
    fn help_stops_the_parse() {
        let (parsed, out, err) = parse(&["--bogus", "-ah", "--also-bogus"]);
        assert_eq!(parsed, Parsed::Exit(0));
        assert_eq!(out, format!("{}\n", parser().usage()));
        assert_eq!(err, "Error: Unknown option --bogus\n");
    }

    #[test]
    fn required_argument() {
        let parser = Parser::new("p", "v").required_arguments("file ...", "files");
        let (mut out, mut err) = (String::new(), String::new());
        assert_eq!(parser.parse_to(&[], &mut out, &mut err), Parsed::Exit(1));
        assert_eq!(
            err,
            "Error: Missing argument file ...\nTry --help for more information.\n"
        );
    }
}
