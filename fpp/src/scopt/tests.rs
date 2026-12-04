//! Tests of the option parser.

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
fn values_drop_trailing_empty_strings() {
    let imports = |value: &str| matches(&["-i", value]).values("imports");
    assert_eq!(imports("a,,b"), ["a", "", "b"]);
    assert_eq!(imports(",a"), ["", "a"]);
    assert_eq!(imports("a,,"), ["a"]);
    assert!(imports(",").is_empty());
    assert_eq!(imports(""), [""]);
    assert!(matches(&[]).values("imports").is_empty());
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
