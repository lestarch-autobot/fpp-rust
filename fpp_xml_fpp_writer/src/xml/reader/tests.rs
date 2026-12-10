//! The expected values are the ones that the reference prints.

use super::super::entity::MAX_NAME_LENGTH;
use super::*;

/// The location and message of the error for `bytes`.
fn error(bytes: &[u8]) -> String {
    let exception = read(bytes).unwrap_err().exception("a.xml");
    let (_, location) = exception.split_once("a.xml; ").unwrap();
    location.to_string()
}

fn utf16(text: &str, big_endian: bool) -> Vec<u8> {
    let bytes = |unit: u16| {
        if big_endian {
            unit.to_be_bytes()
        } else {
            unit.to_le_bytes()
        }
    };
    std::iter::once(0xFEFF)
        .chain(text.encode_utf16())
        .flat_map(bytes)
        .collect()
}

#[test]
fn malformed_input_in_delimited_text() {
    let cases: [(&[u8], i32); 8] = [
        (b"<a><!--xy\xff--></a>", 10),
        (b"<a><!--x\xff--></a>", 8),
        (b"<a><?p xy\xff?></a>", 10),
        (b"<!--xy\xff--><a/>", 7),
        (b"<a><![CDATA[xy\xff]]></a>", 13),
        (b"<a><![CDATA[xy]\xff]]></a>", 15),
        (b"<a><![CDATA[xyz\n\nab\xff]]></a>", 3),
        (b"<!--\na\xffcd\n-->\n<a/>", 1),
    ];
    for (bytes, column) in cases {
        let expected = format!("columnNumber: {column}; Invalid byte 1 of 1-byte");
        assert!(error(bytes).contains(&expected), "{}", error(bytes));
    }
}

#[test]
fn carriage_returns_and_the_first_characters_read() {
    let content = [b"<enum name=\"E\">".as_slice(), &[b'\r'; 17], b"&bogus;"].concat();
    assert!(error(&content).starts_with("lineNumber: 18; columnNumber: 7; The entity"));
    let value = b"<enum name=\"E\"><item name=\"A\" comment=\"\r<\"/></enum>";
    assert!(error(value).starts_with("lineNumber: 2; columnNumber: 0; The value"));
}

#[test]
fn a_name_that_fills_the_buffer() {
    let document = [b"<enum name=\"E\"><".as_slice(), &[b'a'; 9000]].concat();
    assert!(error(&document).starts_with(
        "lineNumber: 1; columnNumber: 17; JAXP00010005: The length of entity \"[xml]\" is \"8,192\""
    ));
}

#[test]
fn references_in_attribute_values_count_twice() {
    let document = |count: usize| format!("<a b=\"{}\"/>", "&gt;".repeat(count)).into_bytes();
    assert!(read(&document(50_000)).is_ok());
    assert!(error(&document(50_001)).contains("is \"100,001\" that exceeds"));
}

#[test]
fn ebcdic_is_detected() {
    // `<?xml version="1.0" encoding="IBM037"?><a/>` in IBM037
    let bytes = b"\x4C\x6F\xA7\x94\x93\x40\xA5\x85\x99\xA2\x89\x96\x95\x7E\x7F\xF1\x4B\xF0\x7F\x40\x85\x95\x83\x96\x84\x89\x95\x87\x7E\x7F\xC9\xC2\xD4\xF0\xF3\xF7\x7F\x6F\x6E\x4C\x81\x61\x6E";
    assert_eq!(&*read(bytes).unwrap().label, "a");
}

#[test]
fn lone_carriage_returns_shift_the_column() {
    let cases: [(&[u8], &str); 5] = [
        (
            b"<enum name=\"E\">\r<item name=\"A\"/>\r\r  <item name=\"B\" </enum>",
            "lineNumber: 4; columnNumber: 16; Element type \"item\"",
        ),
        (
            b"<enum>\r\r\r\r\r<a b</enum>",
            "lineNumber: 6; columnNumber: 0; Attribute name \"b\"",
        ),
        (
            b"<enum>\r\r\r\r\r\r<a b</enum>",
            "lineNumber: 7; Attribute name \"b\"",
        ),
        (
            b"<enum>\r\r\r\r\r\r\r<a b</enum>",
            "lineNumber: 8; columnNumber: -2; Attribute name \"b\"",
        ),
        (
            b"<enum>\r\n\n<a b</enum>",
            "lineNumber: 3; columnNumber: 5; Attribute name \"b\"",
        ),
    ];
    for (document, expected) in cases {
        let error = error(document);
        assert!(error.starts_with(expected), "{error}");
    }
}

#[test]
fn entity_references_are_limited() {
    let document = |references: &str| {
        format!("<enum name=\"E\"><comment>{references}</comment></enum>").into_bytes()
    };
    assert!(read(&document(&"&amp;".repeat(MAX_ENTITY_REFERENCES))).is_ok());
    let character_references = "&amp;".repeat(MAX_ENTITY_REFERENCES) + "&#65;";
    assert!(read(&document(&character_references)).is_ok());
    assert_eq!(
        error(&document(&"&amp;".repeat(MAX_ENTITY_REFERENCES + 1))),
        "lineNumber: 1; columnNumber: 500030; JAXP00010003: The length of entity \"[xml]\" \
         is \"100,001\" that exceeds the \"100,000\" limit set by \
         \"jdk.xml.maxGeneralEntitySizeLimit\"."
    );
    let attribute = format!(
        "<enum c=\"{}\">&gt;</enum>",
        "&lt;".repeat(MAX_ENTITY_REFERENCES)
    );
    assert!(error(attribute.as_bytes()).contains("JAXP00010003"));
}

#[test]
fn jdk_limits() {
    let nested = "<a>".repeat(MAX_ELEMENT_DEPTH + 1);
    assert!(error(nested.as_bytes()).contains("JAXP00010006"));
    let name = format!("<{}/>", "a".repeat(MAX_NAME_LENGTH + 1));
    assert!(error(name.as_bytes()).contains("JAXP00010005"));
    let attributes: String = (0..=MAX_ATTRIBUTES)
        .map(|i| format!(" a{i}=\"\""))
        .collect();
    assert!(error(format!("<a{attributes}/>").as_bytes()).contains("JAXP00010002"));
}

#[test]
fn cdata_sections_alone_in_an_element_get_spaces() {
    let cases = [
        (
            "<enum><![CDATA[a]]><![CDATA[b]]></enum>",
            "<enum><![CDATA[a]]> <![CDATA[b]]></enum>",
        ),
        (
            "<enum><![CDATA[a]]><![CDATA[]]><![CDATA[b]]></enum>",
            "<enum><![CDATA[a]]> <![CDATA[b]]></enum>",
        ),
        (
            "<enum><![CDATA[]]]]><![CDATA[>]]></enum>",
            "<enum><![CDATA[]]]]> <![CDATA[>]]></enum>",
        ),
        (
            "<enum><![CDATA[a]]><![CDATA[]]>x<![CDATA[b]]></enum>",
            "<enum><![CDATA[a]]>x<![CDATA[b]]></enum>",
        ),
        (
            "<enum><![CDATA[a]]><![CDATA[b]]>x</enum>",
            "<enum><![CDATA[a]]><![CDATA[b]]>x</enum>",
        ),
        (
            "<enum><![CDATA[a]]><!--c--><![CDATA[b]]></enum>",
            "<enum><![CDATA[a]]><!--c--><![CDATA[b]]></enum>",
        ),
        ("<enum>x<![CDATA[]]>y</enum>", "<enum>xy</enum>"),
    ];
    for (document, expected) in cases {
        let elem = read(document.as_bytes()).unwrap();
        assert_eq!(Node::Elem(Box::new(elem)).to_string(), expected);
    }
}

#[test]
fn utf16_byte_order_mark_and_declaration() {
    let declared = |encoding: &str| {
        format!("<?xml version=\"1.0\" encoding=\"{encoding}\"?><enum name=\"E\"/>")
    };
    assert!(read(&utf16(&declared("UTF-16"), false)).is_ok());
    assert_eq!(
        error(&utf16(&declared("UTF-8"), false)),
        "lineNumber: 1; columnNumber: 40; The markup in the document preceding the root \
         element must be well-formed."
    );
    assert_eq!(
        error(&utf16(&declared("ISO-8859-1"), true)),
        "lineNumber: 1; columnNumber: 44; Content is not allowed in prolog."
    );
    let mut odd = utf16("<enum name=\"E\"/>", false);
    odd.push(b'\n');
    assert_eq!(
        error(&odd),
        "lineNumber: 1; columnNumber: 16; Expected byte 2 of 2-byte UTF-8 sequence."
    );
}
