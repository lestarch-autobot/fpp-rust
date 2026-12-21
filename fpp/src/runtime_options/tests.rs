use super::*;

fn taken(arguments: &[&str]) -> Option<Vec<String>> {
    match take(arguments.iter().map(OsString::from)) {
        Arguments::Tool(tool) => Some(
            tool.iter()
                .map(|argument| argument.to_string_lossy().into_owned())
                .collect(),
        ),
        Arguments::Exit(_) => None,
    }
}

#[test]
fn run_time_options_are_taken_out_wherever_they_stand() {
    let tool = taken(&[
        "-Dx=y",
        "-u",
        "-Xmx1g",
        "--",
        "-XX:+PrintGC",
        "a.fpp",
        "-Xss1m",
    ]);
    assert_eq!(tool.unwrap(), ["-u", "--", "a.fpp"]);
}

#[test]
fn other_arguments_are_for_the_tool() {
    let arguments = [
        "-X",
        "-Xfoo",
        "-XX",
        "-XXfoo",
        "-d",
        "-xx:+PrintGC",
        "-Xlog:gc",
    ];
    assert_eq!(taken(&arguments).unwrap(), arguments);
}

#[test]
fn a_malformed_option_ends_the_process() {
    for argument in [
        "-Xmx",
        "-Xmx1kb",
        "-XX:",
        "-XX:Bogus",
        "-XX:PrintGC",
        "-XX:+MaxRAM",
    ] {
        assert!(taken(&[argument, "a.fpp"]).is_none(), "{argument}");
    }
}

#[test]
fn numbers_are_read_as_the_runtime_reads_them() {
    assert_eq!(number::parse(" +1K\n"), Some(1024));
    assert_eq!(number::parse("16777216t"), Some(0));
    assert_eq!(number::parse("-9223372036854775808"), Some(i64::MIN));
    assert_eq!(number::parse("\u{ff11}\u{0663}"), Some(13));
    for text in [
        "",
        "k",
        "1 k",
        "0x1",
        "1.5g",
        "9223372036854775808",
        "\u{a0}1",
    ] {
        assert_eq!(number::parse(text), None, "{text:?}");
    }
}

#[test]
fn sizes_are_printed_unsigned_in_the_largest_unit_that_divides_them() {
    assert_eq!(number::size(40 << 30), "40g");
    assert_eq!(number::size(-1), "-1");
    assert_eq!(number::size(-1024), "18014398509481983k");
    assert_eq!(number::size(i64::MIN), "8388608t");
    assert_eq!(number::size(34359738369), "34359738369");
}

#[test]
fn a_name_is_proposed_from_its_share_of_adjacent_characters() {
    assert!(is_similar("PrintG", "PrintGC"));
    assert!(is_similar("printGC", "PrintGC"));
    assert!(!is_similar("PrntGC", "PrintGC"));
    assert!(!is_similar("MaxHeap", "MaxHeapSize"));
    assert!(is_similar(
        "SafepointPromptne",
        "SafepointPromptnessWarningNanos"
    ));
    assert!(!is_similar(
        "SafepointPromptne",
        "SafepointPromptnessFailureNanos"
    ));
}
