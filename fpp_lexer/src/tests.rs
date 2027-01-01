use crate::TokenKind::*;
use crate::{KeywordKind, TokenKind};

use pretty_assertions::assert_eq;

#[derive(Debug, PartialEq)]
struct TokenStr<'a>(pub &'a str, pub TokenKind);

/// A lexer error as the text it covers and its message
type ErrorStr = (String, String);

/// Lex `content` into its tokens and errors
fn lex_with_errors(content: &'_ str) -> (Vec<TokenStr<'_>>, Vec<ErrorStr>) {
    let mut out = Vec::new();
    let mut offset: usize = 0;
    let mut lexer = crate::Lexer::new(content);
    for token in lexer.by_ref() {
        out.push(TokenStr(&content[offset..(offset + token.len)], token.kind));
        offset += token.len;
    }

    let errors = lexer
        .errors()
        .map(|err| {
            let crate::LexerError::InvalidToken { pos, len, msg, .. } = err;
            (content[*pos..*pos + *len].to_string(), msg.clone())
        })
        .collect();
    (out, errors)
}

/// Lex `content`, which must lex without errors
fn lex(content: &'_ str) -> Vec<TokenStr<'_>> {
    let (tokens, errors) = lex_with_errors(content);
    assert_eq!(errors, vec![], "unexpected lexer errors");
    tokens
}

fn errors(content: &str) -> Vec<ErrorStr> {
    lex_with_errors(content).1
}

fn expected_errors(errors: &[(&str, &str)]) -> Vec<ErrorStr> {
    errors
        .iter()
        .map(|(text, msg)| (text.to_string(), msg.to_string()))
        .collect()
}

#[test]
fn whitespace() {
    let tokens = lex("   ");
    assert_eq!(tokens, vec![TokenStr("   ", Whitespace)]);
}

#[test]
fn comment() {
    let tokens = lex(r#" # comment

    # more comments

    "#);
    assert_eq!(
        tokens,
        vec![
            TokenStr(" ", Whitespace),
            TokenStr("# comment", Comment),
            TokenStr("\n\n", Eol),
            TokenStr("    ", Whitespace),
            TokenStr("# more comments", Comment),
            TokenStr("\n\n", Eol),
            TokenStr("    ", Whitespace),
        ]
    );
}

#[test]
fn literals() {
    let tokens = lex(
        r#"12 1.23 0x10 0x1AEF 001 1e30 10.3e3 .3e3 "" "string \"" """
    a multiline literal string with \"\"\" some \escapes " "
    """ """""" "#,
    );
    assert_eq!(
        tokens,
        vec![
            TokenStr("12", LiteralInt),
            TokenStr(" ", Whitespace),
            TokenStr("1.23", LiteralFloat),
            TokenStr(" ", Whitespace),
            TokenStr("0x10", LiteralInt),
            TokenStr(" ", Whitespace),
            TokenStr("0x1AEF", LiteralInt),
            TokenStr(" ", Whitespace),
            TokenStr("001", LiteralInt),
            TokenStr(" ", Whitespace),
            TokenStr("1e30", LiteralFloat),
            TokenStr(" ", Whitespace),
            TokenStr("10.3e3", LiteralFloat),
            TokenStr(" ", Whitespace),
            TokenStr(".3e3", LiteralFloat),
            TokenStr(" ", Whitespace),
            TokenStr("\"\"", LiteralString),
            TokenStr(" ", Whitespace),
            TokenStr("\"string \\\"\"", LiteralString),
            TokenStr(" ", Whitespace),
            TokenStr(
                "\"\"\"\n    a multiline literal string with \\\"\\\"\\\" some \\escapes \" \"\n    \"\"\"",
                LiteralMultilineString { indent: 4 }
            ),
            TokenStr(" ", Whitespace),
            TokenStr("\"\"\"\"\"\"", LiteralMultilineString { indent: 0 }),
            TokenStr(" ", Whitespace),
        ]
    );
}

#[test]
fn float_literals() {
    for s in [
        "123.456", "123.", "456.", "123e10", "123e-10", "1.5E+3", "1E+5", ".5e-2", "1.e5",
    ] {
        assert_eq!(lex(s), vec![TokenStr(s, LiteralFloat)], "{s}");
    }
}

#[test]
fn int_literals() {
    for s in ["123456", "0x123456ABCD", "0X1f", "0", "007"] {
        assert_eq!(lex(s), vec![TokenStr(s, LiteralInt)], "{s}");
    }
}

#[test]
fn exponent_without_digits() {
    // The exponent letter is not part of the literal
    assert_eq!(
        lex_with_errors("1e-x").0,
        vec![
            TokenStr("1", LiteralFloat),
            TokenStr("e", Identifier),
            TokenStr("-", Minus),
            TokenStr("x", Identifier),
        ]
    );
    assert_eq!(
        errors("1e-x"),
        expected_errors(&[("1e", "Invalid literal number")])
    );
}

#[test]
fn letter_after_int_literal() {
    // A digit outside the base ends the literal
    for (s, int, rest) in [
        ("15a", "15", "a"),
        ("9A", "9", "A"),
        ("0x1g", "0x1", "g"),
        ("0x1G", "0x1", "G"),
    ] {
        assert_eq!(
            lex(s),
            vec![TokenStr(int, LiteralInt), TokenStr(rest, Identifier)],
            "{s}"
        );
    }
}

#[test]
fn hex_prefix_without_digits() {
    for s in ["0x", "0X", "0xg", "0xG1"] {
        assert_eq!(
            errors(s),
            expected_errors(&[(&s[..2], "invalid literal number")]),
            "{s}"
        );
    }
}

#[test]
fn letter_after_float_literal() {
    assert_eq!(
        lex_with_errors("1ee 1.5x 1e1e").0,
        vec![
            TokenStr("1", LiteralFloat),
            TokenStr("ee", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("1.5", LiteralFloat),
            TokenStr("x", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("1e1", LiteralFloat),
            TokenStr("e", Identifier),
        ]
    );
    assert_eq!(
        errors("1ee 1.5x 1e1e"),
        expected_errors(&[
            ("1e", "Invalid literal number"),
            ("1.5x", "Invalid literal number"),
            ("1e1e", "Invalid literal number"),
        ])
    );
}

#[test]
fn identifier_part_after_float_literal() {
    // An identifier-ignorable character ends the literal with an error, and
    // then is an invalid character of its own
    for s in ["1.5\u{ad}", "1.5\u{85}", "1.5\u{200b}"] {
        let ch = &s[3..];
        let code = ch.chars().next().unwrap() as u32;
        assert_eq!(
            errors(s),
            expected_errors(&[
                (s, "Invalid literal number"),
                (ch, &format!("unicode value {code}, hex 0x{code:x}")),
            ]),
            "{s:?}"
        );
    }

    // A character outside the Basic Multilingual Plane is not part of an
    // identifier, even if it is a letter. As in the reference, it is two
    // invalid characters: its UTF-16 code units.
    assert_eq!(
        errors("1.5\u{1d400}"),
        expected_errors(&[
            ("\u{1d400}", "unicode value 55349, hex 0xd835"),
            ("\u{1d400}", "unicode value 56320, hex 0xdc00"),
        ])
    );
}

#[test]
fn annotations() {
    let tokens = lex(r#"@ Pre annotation
        Some Identifiers @< Post annotation"#);

    assert_eq!(
        tokens,
        vec![
            TokenStr("@ Pre annotation", PreAnnotation),
            TokenStr("\n", Eol),
            TokenStr("        ", Whitespace),
            TokenStr("Some", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("Identifiers", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("@< Post annotation", PostAnnotation),
        ]
    );
}

#[test]
fn identifiers_and_keywords() {
    let tokens = lex(r#"Ident _underscope_start with_numbers01_asd yellow $yellow action every"#);

    assert_eq!(
        tokens,
        vec![
            TokenStr("Ident", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("_underscope_start", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("with_numbers01_asd", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("yellow", Keyword(KeywordKind::Yellow)),
            TokenStr(" ", Whitespace),
            TokenStr("$yellow", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("action", Keyword(KeywordKind::Action)),
            TokenStr(" ", Whitespace),
            TokenStr("every", Keyword(KeywordKind::Every)),
        ]
    );
}

#[test]
fn keyword_spellings() {
    for (text, kind) in crate::token::KEYWORDS {
        assert_eq!(lex(text), vec![TokenStr(text, Keyword(kind))]);
        assert_eq!(kind.as_str(), text);
        assert_eq!(KeywordKind::get(text), Some(kind));
    }

    assert_eq!(KeywordKind::U32.to_string(), "U32");
    assert_eq!(KeywordKind::String_.to_string(), "string");
    assert_eq!(KeywordKind::get("u32"), None);
}

#[test]
fn escape_newline() {
    let tokens = lex("escaped \\  \n    newline");
    assert_eq!(
        tokens,
        vec![
            TokenStr("escaped", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("\\  \n", Whitespace),
            TokenStr("    ", Whitespace),
            TokenStr("newline", Identifier),
        ]
    );
}

#[test]
fn escape_newline_error() {
    let (tokens, _) = lex_with_errors("escaped \\hello\n    newline");
    assert_eq!(
        tokens,
        vec![
            TokenStr("escaped", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("\\hello\n", Whitespace),
            TokenStr("    ", Whitespace),
            TokenStr("newline", Identifier),
        ]
    );
    assert_eq!(
        errors("escaped \\hello\n    newline"),
        expected_errors(&[("hello", "expected line continuation")])
    );

    // A backslash that ends the input
    assert_eq!(
        errors("a \\"),
        expected_errors(&[("\\", "expected line continuation")])
    );
}

#[test]
fn invalid_tokens() {
    let content = "\t $ ™™ < > %";
    let (tokens, _) = lex_with_errors(content);
    assert_eq!(
        tokens,
        vec![
            TokenStr("\t", Unknown),
            TokenStr(" ", Whitespace),
            TokenStr("$", Unknown),
            TokenStr(" ", Whitespace),
            TokenStr("™", Unknown),
            TokenStr("™", Unknown),
            TokenStr(" ", Whitespace),
            TokenStr("<", LeftAngle),
            TokenStr(" ", Whitespace),
            TokenStr(">", RightAngle),
            TokenStr(" ", Whitespace),
            TokenStr("%", Unknown),
        ]
    );
    assert_eq!(
        errors(content),
        expected_errors(&[
            ("\t", "unicode value 9, hex 0x9"),
            ("$", "invalid usage of '$', expected identifier"),
            ("™", "unicode value 8482, hex 0x2122"),
            ("™", "unicode value 8482, hex 0x2122"),
            ("<", "'<'"),
            (">", "'>'"),
            ("%", "unicode value 37, hex 0x25"),
        ])
    );

    let mut lexer = crate::Lexer::new("\t");
    lexer.by_ref().for_each(drop);
    let crate::LexerError::InvalidToken { notes, .. } = lexer.errors().next().unwrap();
    assert_eq!(
        *notes,
        vec![
            "embedded tab characters are not allowed in FPP source files\n\
             try configuring your editor to convert tabs to spaces",
        ]
    );
}

#[test]
fn unclosed_strings() {
    let content = "\"abc\n    \"\n\"de\\";
    let (tokens, _) = lex_with_errors(content);
    assert_eq!(
        tokens,
        vec![
            TokenStr("\"abc", LiteralString),
            TokenStr("\n", Eol),
            TokenStr("    ", Whitespace),
            TokenStr("\"", LiteralString),
            TokenStr("\n", Eol),
            TokenStr("\"de\\", LiteralString),
        ]
    );
    assert_eq!(
        errors(content),
        expected_errors(&[
            ("\"abc", "missing string double quote closure"),
            ("\"", "missing string double quote closure"),
            ("\"de\\", "missing string double quote closure"),
        ])
    );

    let content = "\"\"\" asdaldkasl\nmore";
    assert_eq!(
        lex_with_errors(content).0,
        vec![TokenStr(content, LiteralMultilineString { indent: 1 })]
    );
    assert_eq!(
        errors(content),
        expected_errors(&[("\"\"\"", "unclosed multi-line string literal")])
    );
}

/// As in the reference implementation, a backslash escapes any character of a
/// single-line string literal, also a newline
#[test]
fn backslash_newline_in_string_is_part_of_it() {
    for content in ["\"ab\\\ncd\"", "\"ab\\\r\ncd\""] {
        assert_eq!(lex(content), vec![TokenStr(content, LiteralString)]);
    }
}

/// As in the reference implementation, a form feed is whitespace that does
/// not join the spaces around it
#[test]
fn form_feed_is_whitespace() {
    assert_eq!(
        lex("a \u{c}\u{c} b"),
        vec![
            TokenStr("a", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("\u{c}", Whitespace),
            TokenStr("\u{c}", Whitespace),
            TokenStr(" ", Whitespace),
            TokenStr("b", Identifier),
        ]
    );
}

/// As in the reference implementation, an end-of-input character ends the
/// input: the text after it is whitespace
#[test]
fn end_of_input_character_ends_the_input() {
    assert_eq!(
        lex("a\u{1a}b \"c"),
        vec![
            TokenStr("a", Identifier),
            TokenStr("\u{1a}b \"c", Whitespace)
        ]
    );
    assert_eq!(
        lex("# c\u{1a} d\ne"),
        vec![
            TokenStr("# c", Comment),
            TokenStr("\u{1a} d\ne", Whitespace)
        ]
    );
}

/// An end-of-input character ends an annotation and an unclosed single-line
/// string literal, and the input goes on after it
#[test]
fn end_of_input_character_in_annotation_and_string() {
    assert_eq!(
        lex("@ a\u{1a}b"),
        vec![
            TokenStr("@ a\u{1a}", PreAnnotation),
            TokenStr("b", Identifier)
        ]
    );
    let content = "\"a\u{1a}b";
    assert_eq!(
        lex_with_errors(content).0,
        vec![
            TokenStr("\"a\u{1a}", LiteralString),
            TokenStr("b", Identifier)
        ]
    );
    assert_eq!(
        errors(content),
        expected_errors(&[("\"a", "missing string double quote closure")])
    );
    // A backslash escapes the character
    assert_eq!(
        lex("\"a\\\u{1a}b\""),
        vec![TokenStr("\"a\\\u{1a}b\"", LiteralString)]
    );
}

/// Characters on which Java and `XID_Continue` of a later Unicode version
/// disagree
#[test]
fn identifier_part_is_the_one_of_java() {
    for ch in [
        '\u{37a}', '\u{2e2f}', '\u{309b}', '\u{fe7e}', '\u{0}', '\u{ad}',
    ] {
        assert!(crate::chars::is_identifier_part(ch), "{ch:?}");
    }
    for ch in ['\u{558}', '\u{1acf}', '\u{a7ce}', '\t', ' ', '\u{10000}'] {
        assert!(!crate::chars::is_identifier_part(ch), "{ch:?}");
    }
}

/// No letter may follow a number; a character that Java does not take as
/// part of an identifier is an invalid token of its own
#[test]
fn number_followed_by_a_character_that_is_no_identifier_part() {
    let errors = |text: &str| -> Vec<String> {
        let mut lexer = crate::Lexer::new(text);
        lexer.by_ref().for_each(drop);
        lexer
            .errors()
            .map(|crate::LexerError::InvalidToken { msg, .. }| msg.clone())
            .collect()
    };
    assert_eq!(errors("1.0a"), ["Invalid literal number"]);
    assert_eq!(errors("1.0\u{558}"), ["unicode value 1368, hex 0x558"]);
}

#[test]
fn crlf_is_a_newline() {
    let content = "@ a\r\n# b\r\nc \\\r\nd\r\n\r\n\"\"\"\r\n  e\r\n  \"\"\"";
    assert_eq!(
        lex(content),
        vec![
            TokenStr("@ a", PreAnnotation),
            TokenStr("\r\n", Eol),
            TokenStr("# b", Comment),
            TokenStr("\r\n", Eol),
            TokenStr("c", Identifier),
            TokenStr(" ", Whitespace),
            TokenStr("\\\r\n", Whitespace),
            TokenStr("d", Identifier),
            TokenStr("\r\n\r\n", Eol),
            TokenStr(
                "\"\"\"\r\n  e\r\n  \"\"\"",
                LiteralMultilineString { indent: 2 }
            ),
        ]
    );

    // A carriage return on its own is an invalid character
    assert_eq!(
        errors("a\rb"),
        expected_errors(&[("\r", "unicode value 13, hex 0xd")])
    );
}

#[test]
fn symbols() {
    let tokens = lex(r#": . , = () ) {} } [] ] -> - + ; / * << >>"#);

    assert_eq!(
        tokens
            .into_iter()
            .filter(|t| t.1 != Whitespace)
            .collect::<Vec<_>>(),
        vec![
            TokenStr(":", Colon),
            TokenStr(".", Dot),
            TokenStr(",", Comma),
            TokenStr("=", Equals),
            TokenStr("(", LeftParen),
            TokenStr(")", RightParen),
            TokenStr(")", RightParen),
            TokenStr("{", LeftCurly),
            TokenStr("}", RightCurly),
            TokenStr("}", RightCurly),
            TokenStr("[", LeftSquare),
            TokenStr("]", RightSquare),
            TokenStr("]", RightSquare),
            TokenStr("->", RightArrow),
            TokenStr("-", Minus),
            TokenStr("+", Plus),
            TokenStr(";", Semi),
            TokenStr("/", Slash),
            TokenStr("*", Star),
            TokenStr("<<", ShiftLeft),
            TokenStr(">>", ShiftRight),
        ]
    );
}

#[test]
fn token_kind_names() {
    let names: Vec<String> =
        crate::Lexer::new("@ a\na = [ (1, 2.0, \"s\") ] : b.c -> { x; -1 + 2 * 3 / 4 } @< b")
            .map(|token| token.kind.to_string())
            .filter(|name| name != "<whitespace>")
            .collect();
    assert_eq!(
        names.join(" "),
        "pre-annotation end of line identifier = [ ( literal integer , literal float , \
         literal string ) ] : identifier . identifier -> { identifier ; - literal integer + \
         literal integer * literal integer / literal integer } post-annotation"
    );
    let rest: Vec<String> = crate::Lexer::new("<< >> # c\n\"\"\"m\"\"\" module $")
        .map(|token| token.kind.to_string())
        .filter(|name| name != "<whitespace>")
        .collect();
    assert_eq!(
        rest.join(" "),
        "<< >> comment end of line literal multiline string module <unknown>"
    );
}

#[test]
fn remaining_text() {
    let mut lexer = crate::Lexer::new("a b");
    lexer.next();
    assert_eq!(lexer.as_str(), " b");
}

/// Which errors the lexer of the reference reports (`Lexer.scala`): a lone
/// `<` or `>` and a string without its closing quote leave it without a
/// token, which ends its reading where no token came before. The expected
/// values are those of the Scala tools (supplemental tests `rev5e_lex_*`).
#[test]
fn errors_that_the_reference_reports() {
    let reported = |content: &str| -> Vec<bool> {
        let mut lexer = crate::Lexer::new(content);
        lexer.by_ref().for_each(drop);
        lexer
            .errors()
            .map(
                |crate::LexerError::InvalidToken {
                     reference_reports, ..
                 }| *reference_reports,
            )
            .collect()
    };
    // No token yet: the first of these errors is the last
    assert_eq!(reported("<\n<\n"), [true, false]);
    assert_eq!(reported(">\n>\n"), [true, false]);
    assert_eq!(reported("\"a\n\"b\n"), [true, false]);
    assert_eq!(reported("$>\n~\n"), [true, true, false]);
    assert_eq!(reported(" \\\n<\n~"), [true, false]);
    // A token, a newline or a comment came before
    assert_eq!(reported("~\n<\n~\n"), [true, true, true]);
    assert_eq!(reported("\n<\n<\n"), [true, true]);
    assert_eq!(reported("# c\n<\n<\n"), [true, true]);
    assert_eq!(reported("a <\n<\n"), [true, true]);
    assert_eq!(reported("0x <\n<\n"), [true, true, true]);
}

/// The case "range syntax" of the reference (`LexerSpec`)
#[test]
fn range_syntax() {
    let kinds = |content| -> Vec<TokenKind> { lex(content).into_iter().map(|t| t.1).collect() };
    assert_eq!(kinds("in"), [Keyword(KeywordKind::In)]);
    assert_eq!(lex("$in"), [TokenStr("$in", Identifier)]);
    assert_eq!(kinds("--"), [MinusMinus]);
    assert_eq!(kinds("- -"), [Minus, Whitespace, Minus]);
    assert_eq!(kinds("--->"), [MinusMinus, RightArrow]);
    assert_eq!(kinds("---"), [MinusMinus, Minus]);
    assert_eq!(kinds("--\n"), [MinusMinus, Eol]);
}
