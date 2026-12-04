use crate::cursor::Cursor;
use crate::token::Token;
use fpp_core::SourceFile;
use fpp_lexer::TokenKind::*;
use fpp_lexer::{KeywordKind, TokenKind};

struct Index(usize);

impl Index {
    fn next(&mut self) -> usize {
        let out = self.0;
        self.0 += 1;
        out
    }
}

fn lex(content: &str) -> Vec<Token> {
    let mut diagnostics_str = vec![];
    let mut ctx =
        fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics_str));

    fpp_core::run(&mut ctx, || {
        let file = SourceFile::new("<stdin>", content.to_string());
        let mut cursor = Cursor::new(file, content, None);

        let mut out = vec![];
        loop {
            match cursor.next() {
                None => break,
                Some(tok) => {
                    out.push(tok);
                }
            }
        }

        out
    })
}

/// The kinds and texts of the tokens of `content`
fn lex_texts(content: &str) -> Vec<(TokenKind, String)> {
    lex(content)
        .iter()
        .map(|tok| (tok.kind, tok.str().to_string()))
        .collect()
}

fn assert_token_eq(token: &Token, kind: TokenKind, text: &str) {
    assert_eq!(token.kind, kind);
    assert_eq!(token.str(), text);
}

#[test]
fn skip_whitespace() {
    let tokens = lex("   ");
    assert_eq!(tokens.len(), 0)
}

#[test]
fn comment() {
    let tokens = lex(r#" # comment

# more comments

"#);
    assert_token_eq(&tokens[0], Eol, "");
    assert_eq!(tokens.len(), 1);
}

#[test]
fn eat_newlines() {
    let tokens = lex(r#"

"#);
    assert_eq!(tokens.len(), 1);
    let mut idx = Index(0);
    assert_token_eq(&tokens[idx.next()], Eol, "");
}

#[test]
fn literals() {
    let tokens = lex(
        r#"12 1.23 0x10 0x1AEF 001 1e30 10.3e3 .3e3 "" "string \"" """
    a multiline literal string with \"\"\" some \escapes " "
    """ """""" "#,
    );
    let mut idx = Index(0);
    assert_token_eq(&tokens[idx.next()], LiteralInt, "12");
    assert_token_eq(&tokens[idx.next()], LiteralFloat, "1.23");
    assert_token_eq(&tokens[idx.next()], LiteralInt, "0x10");
    assert_token_eq(&tokens[idx.next()], LiteralInt, "0x1AEF");
    assert_token_eq(&tokens[idx.next()], LiteralInt, "001");
    assert_token_eq(&tokens[idx.next()], LiteralFloat, "1e30");
    assert_token_eq(&tokens[idx.next()], LiteralFloat, "10.3e3");
    assert_token_eq(&tokens[idx.next()], LiteralFloat, ".3e3");
    assert_token_eq(&tokens[idx.next()], LiteralString, "");
    assert_token_eq(&tokens[idx.next()], LiteralString, "string \"");

    assert_token_eq(
        &tokens[idx.next()],
        LiteralMultilineString { indent: 4 },
        "a multiline literal string with \"\"\" some escapes \" \"\n",
    );
    assert_token_eq(
        &tokens[idx.next()],
        LiteralMultilineString { indent: 0 },
        "",
    );
    assert_eq!(tokens.len(), 12);
}

#[test]
fn escaped_strings() {
    assert_eq!(
        lex_texts(r#""\"" "\\" "\\\"" "\"\\" "x\qy" "i\nc.fppi" "{\}""#),
        vec![
            (LiteralString, "\"".to_string()),
            (LiteralString, "\\".to_string()),
            (LiteralString, "\\\"".to_string()),
            (LiteralString, "\"\\".to_string()),
            (LiteralString, "xqy".to_string()),
            (LiteralString, "inc.fppi".to_string()),
            (LiteralString, "{}".to_string()),
        ]
    );
}

#[test]
fn multiline_string_indent() {
    // Each line loses at most the indent of the first line, and only spaces
    let tokens =
        lex_texts("\"\"\"\n    abc\n  de\n      deep\n\t b\n    x\\\"y\n  \\\n   z\n    \"\"\"");
    assert_eq!(
        tokens,
        vec![(
            LiteralMultilineString { indent: 4 },
            "abc\nde\n  deep\n\t b\nx\"y\n\n   z\n".to_string()
        )]
    );

    // The first line need not start on a new line
    assert_eq!(
        lex_texts("\"\"\"  abc\n    def\n  \"\"\""),
        vec![(
            LiteralMultilineString { indent: 2 },
            "abc\n  def\n".to_string()
        )]
    );
}

#[test]
fn escaped_newline_in_single_line_string() {
    assert_eq!(
        lex_texts("\"ab\\\ncd\" \"ab\\\r\ncd\""),
        vec![
            (LiteralString, "ab\ncd".to_string()),
            (LiteralString, "ab\ncd".to_string())
        ]
    );
}

#[test]
fn end_of_input_character() {
    // It is a newline in a multi-line string literal, the end of an
    // annotation, and the end of the input between tokens
    assert_eq!(
        lex_texts("\"\"\"\n  a\u{1a}  b\\\u{1a}\"\"\" @ c\u{1a}d\u{1a}e"),
        vec![
            (
                LiteralMultilineString { indent: 2 },
                "a\nb\u{1a}".to_string()
            ),
            (PreAnnotation, "c".to_string()),
            (Identifier, "d".to_string()),
        ]
    );
}

#[test]
fn form_feed_ends_a_run_of_newlines() {
    assert_eq!(
        lex_texts("a\n\u{c}\nb {\u{c}\nc"),
        vec![
            (Identifier, "a".to_string()),
            (Eol, String::new()),
            (Eol, String::new()),
            (Identifier, "b".to_string()),
            (LeftCurly, String::new()),
            (Eol, String::new()),
            (Identifier, "c".to_string()),
        ]
    );
}

#[test]
fn multiline_string_non_ascii() {
    assert_eq!(
        lex_texts("\"\"\"\n    x\nabc\u{e9}\n   \u{e9}\u{e9}\n    \"\"\""),
        vec![(
            LiteralMultilineString { indent: 4 },
            "x\nabc\u{e9}\n\u{e9}\u{e9}\n".to_string()
        )]
    );
}

#[test]
fn crlf() {
    assert_eq!(
        lex_texts("a = 1\r\n# c\r\nb \\\r\n  c\r\n@ d\r\n\"\"\"\r\n  x\r\n  y\r\n  \"\"\"\r\n"),
        vec![
            (Identifier, "a".to_string()),
            (Equals, String::new()),
            (LiteralInt, "1".to_string()),
            (Eol, String::new()),
            (Identifier, "b".to_string()),
            (Identifier, "c".to_string()),
            (Eol, String::new()),
            (PreAnnotation, "d".to_string()),
            (LiteralMultilineString { indent: 2 }, "x\ny\n".to_string()),
            (Eol, String::new()),
        ]
    );
}

#[test]
fn annotations() {
    let tokens = lex(r#"@ Pre annotation
    Some Identifiers @< Post annotation"#);

    assert_eq!(tokens.len(), 4);
    let mut idx = Index(0);
    assert_token_eq(&tokens[idx.next()], PreAnnotation, "Pre annotation");
    assert_token_eq(&tokens[idx.next()], Identifier, "Some");
    assert_token_eq(&tokens[idx.next()], Identifier, "Identifiers");
    assert_token_eq(&tokens[idx.next()], PostAnnotation, "Post annotation");
}

#[test]
fn annotations_at_end_of_input() {
    assert_eq!(lex_texts("@ x"), vec![(PreAnnotation, "x".to_string())]);
    assert_eq!(
        lex_texts("constant a = 1\n@"),
        vec![
            (Keyword(KeywordKind::Constant), String::new()),
            (Identifier, "a".to_string()),
            (Equals, String::new()),
            (LiteralInt, "1".to_string()),
            (Eol, String::new()),
            (PreAnnotation, String::new()),
        ]
    );
    assert_eq!(
        lex_texts("a @<"),
        vec![
            (Identifier, "a".to_string()),
            (PostAnnotation, String::new())
        ]
    );
}

#[test]
fn annotation_trim() {
    // Trimming removes the characters at or below the space character
    assert_eq!(
        lex_texts("@ abc\u{a0}\n@ \u{1}def\u{1}\n"),
        vec![
            (PreAnnotation, "abc\u{a0}".to_string()),
            (PreAnnotation, "def".to_string()),
        ]
    );
}

#[test]
fn identifiers_and_keywords() {
    let tokens = lex(r#"Ident _underscope_start with_numbers01_asd yellow $yellow action every"#);

    assert_eq!(tokens.len(), 7);
    let mut idx = Index(0);
    assert_token_eq(&tokens[idx.next()], Identifier, "Ident");
    assert_token_eq(&tokens[idx.next()], Identifier, "_underscope_start");
    assert_token_eq(&tokens[idx.next()], Identifier, "with_numbers01_asd");
    assert_token_eq(&tokens[idx.next()], Keyword(KeywordKind::Yellow), "");
    assert_token_eq(&tokens[idx.next()], Identifier, "yellow");
    assert_token_eq(&tokens[idx.next()], Keyword(KeywordKind::Action), "");
    assert_token_eq(&tokens[idx.next()], Keyword(KeywordKind::Every), "");
}

#[test]
fn hex_prefix() {
    assert_eq!(
        lex_texts("0X1F 0x1F"),
        vec![
            (LiteralInt, "0x1F".to_string()),
            (LiteralInt, "0x1F".to_string()),
        ]
    );
}

#[test]
fn escape_newline() {
    let tokens = lex(r#"escaped \
newline"#);
    assert_eq!(tokens.len(), 2);
    let mut idx = Index(0);
    assert_token_eq(&tokens[idx.next()], Identifier, "escaped");
    assert_token_eq(&tokens[idx.next()], Identifier, "newline");
}

#[test]
fn escape_newline_before_closing_token() {
    // A line continuation ends a run of newlines, so the newline before it is
    // kept
    assert_eq!(
        lex_texts("(1\n\\\n)"),
        vec![
            (LeftParen, String::new()),
            (LiteralInt, "1".to_string()),
            (Eol, String::new()),
            (RightParen, String::new()),
        ]
    );
}

#[test]
fn invalid_tokens() {
    let tokens = lex(r#"1ee 	 $ 1e1e "
""#);
    assert_eq!(tokens.len(), 7);
    let mut idx = Index(0);
    assert_token_eq(&tokens[idx.next()], LiteralFloat, "1");
    assert_token_eq(&tokens[idx.next()], Identifier, "ee");
    assert_token_eq(&tokens[idx.next()], LiteralFloat, "1e1");
    assert_token_eq(&tokens[idx.next()], Identifier, "e");
    assert_token_eq(&tokens[idx.next()], LiteralString, "");
    assert_token_eq(&tokens[idx.next()], Eol, "");
    assert_token_eq(&tokens[idx.next()], LiteralString, "");

    let tokens = lex(r#"""" asdaldkasl"#);
    assert_eq!(tokens.len(), 1);
    assert_token_eq(
        &tokens[0],
        LiteralMultilineString { indent: 1 },
        "asdaldkasl",
    );
}

#[test]
fn unclosed_non_ascii_strings() {
    assert_eq!(
        lex_texts("\"caf\u{e9}\nconstant"),
        vec![
            (LiteralString, "caf\u{e9}".to_string()),
            (Eol, String::new()),
            (Keyword(KeywordKind::Constant), String::new()),
        ]
    );
    assert_eq!(
        lex_texts("\"\"\"\u{e9}\u{e9}\u{e9}"),
        vec![(
            LiteralMultilineString { indent: 0 },
            "\u{e9}\u{e9}\u{e9}".to_string()
        )]
    );
}

#[test]
fn escape_newline_error() {
    let tokens = lex(r#"escaped \hello
newline"#);
    assert_eq!(tokens.len(), 2);
    let mut idx = Index(0);
    assert_token_eq(&tokens[idx.next()], Identifier, "escaped");
    assert_token_eq(&tokens[idx.next()], Identifier, "newline");
}

#[test]
fn symbols() {
    let tokens = lex(r#": . ,

    = ()

    ) {}

    } []

    ] - + ; / *

    1

    )1

    }1

    ]"#);

    assert_eq!(tokens.len(), 24);
    let mut idx = Index(0);
    assert_token_eq(&tokens[idx.next()], Colon, "");
    assert_token_eq(&tokens[idx.next()], Dot, "");
    assert_token_eq(&tokens[idx.next()], Comma, "");
    assert_token_eq(&tokens[idx.next()], Equals, "");
    assert_token_eq(&tokens[idx.next()], LeftParen, "");
    assert_token_eq(&tokens[idx.next()], RightParen, "");
    assert_token_eq(&tokens[idx.next()], RightParen, "");
    assert_token_eq(&tokens[idx.next()], LeftCurly, "");
    assert_token_eq(&tokens[idx.next()], RightCurly, "");
    assert_token_eq(&tokens[idx.next()], RightCurly, "");
    assert_token_eq(&tokens[idx.next()], LeftSquare, "");
    assert_token_eq(&tokens[idx.next()], RightSquare, "");
    assert_token_eq(&tokens[idx.next()], RightSquare, "");
    assert_token_eq(&tokens[idx.next()], Minus, "");
    assert_token_eq(&tokens[idx.next()], Plus, "");
    assert_token_eq(&tokens[idx.next()], Semi, "");
    assert_token_eq(&tokens[idx.next()], Slash, "");
    assert_token_eq(&tokens[idx.next()], Star, "");
    assert_token_eq(&tokens[idx.next()], LiteralInt, "1");
    assert_token_eq(&tokens[idx.next()], RightParen, "");
    assert_token_eq(&tokens[idx.next()], LiteralInt, "1");
    assert_token_eq(&tokens[idx.next()], RightCurly, "");
    assert_token_eq(&tokens[idx.next()], LiteralInt, "1");
    assert_token_eq(&tokens[idx.next()], RightSquare, "");
}

#[test]
fn newline_suppression() {
    // `->` absorbs the newlines after it; `<<` and `>>` do not
    let kinds = |s: &str| lex(s).iter().map(|t| t.kind).collect::<Vec<_>>();
    assert_eq!(kinds("a ->\n  b"), vec![Identifier, RightArrow, Identifier]);
    assert_eq!(
        kinds("1 <<\n  2"),
        vec![LiteralInt, ShiftLeft, Eol, LiteralInt]
    );
    assert_eq!(
        kinds("1 >>\n  2"),
        vec![LiteralInt, ShiftRight, Eol, LiteralInt]
    );
}
