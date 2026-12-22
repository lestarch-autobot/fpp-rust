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

/// The status with which the native `fpp-check` of fprime-fpp 4.0.0a3 ends
/// on these options and a valid model (`tests/native-options` has its
/// output): 0 where the tool runs or the runtime prints and ends.
const NATIVE_STATUS: &[(&[&str], i32)] = &[
    (&["-XX:"], 1),
    (&["-XX:+"], 1),
    (&["-XX:-"], 1),
    (&["-XX:+Bogus"], 1),
    (&["-XX:-Bogus"], 1),
    (&["-XX:Bogus"], 1),
    (&["-XX:Bogus=1"], 1),
    (&["-XX:+Bogus=1"], 1),
    (&["-XX:="], 1),
    (&["-XX:=x"], 1),
    (&["-XX:+=x"], 1),
    (&["-XX:+PrintGC=1"], 1),
    (&["-XX:-PrintGC=true"], 1),
    (&["-XX:PrintGC"], 1),
    (&["-XX:PrintGC=true"], 1),
    (&["-XX:PrintGC="], 1),
    (&["-XX:+MaxRAM"], 1),
    (&["-XX:-MaxHeapSize"], 1),
    (&["-XX:MaxRAM"], 1),
    (&["-XX:MaxRAM="], 1),
    (&["-XX:MaxRAM=x"], 1),
    (&["-XX:MaxRAM=1g"], 0),
    (&["-XX:MaxRAM=-1"], 0),
    (&["-XX:MaxRAM=", "1"], 1),
    (&["-XX:MaxHeapSize=foo"], 1),
    (&["-XX:MaxHeapSize=1g"], 0),
    (&["-XX:MaxHeapSize=40g"], 1),
    (&["-XX:MinHeapSize=40g"], 1),
    (&["-XX:MaxNewSize=40g"], 1),
    (&["-XX:MinHeapSize=1m"], 0),
    (&["-XX:MaxNewSize=1m"], 0),
    (&["-XX:ActiveProcessorCount=1"], 0),
    (&["-XX:ActiveProcessorCount=x"], 1),
    (&["-XX:ActiveProcessorCount=2147483648"], 1),
    (&["-XX:ActiveProcessorCount=-2147483649"], 1),
    (&["-XX:ActiveProcessorCount=3g"], 1),
    (&["-XX:SoftRefLRUPolicyMSPerMB=1k"], 0),
    (&["-XX:StackSize=1m"], 0),
    (&["-XX:StackSize=x"], 1),
    (&["-XX:MaxHeapFree=1m"], 0),
    (&["-XX:ReservedAddressSpaceSize=1g"], 0),
    (&["-XX:TearDownWarningSeconds=1"], 0),
    (&["-XX:TearDownFailureSeconds=x"], 1),
    (&["-XX:TearDownFailureNanos=1"], 0),
    (&["-XX:TearDownWarningNanos=1"], 0),
    (&["-XX:TearDownFailureNanos=x"], 1),
    (&["-XX:TearDownWarningNanos="], 1),
    (&["-XX:MissingRegistrationReportingMode=Warn"], 0),
    (&["-XX:MissingRegistrationReportingMode=Throw"], 0),
    (&["-XX:MissingRegistrationReportingMode=Exit"], 0),
    (&["-XX:MissingRegistrationReportingMode=ExitTest"], 0),
    (&["-XX:MissingRegistrationReportingMode=warn"], 1),
    (&["-XX:MissingRegistrationReportingMode="], 1),
    (&["-XX:MissingRegistrationWarnContextLines=1"], 0),
    (&["-XX:LogFile="], 1),
    (&["-XX:LogFile"], 1),
    (&["-XX:+LogFile"], 1),
    (&["-XX:LogFil=x"], 1),
    (&["-XX:PrintFlags"], 1),
    (&["-XX:PrintFlags=user"], 1),
    (&["-XX:PrintFlags=All"], 1),
    (&["-XX:PrintFlags=User,x"], 1),
    (&["-XX:PrintFlags=User,"], 1),
    (&["-XX:PrintFlags=,User"], 1),
    (&["-XX:+PrintFlags"], 1),
    (&["-XX:PrintFlagsWithExtraHelp"], 1),
    (&["-XX:+PrintFlagsWithExtraHelp"], 1),
    (&["-XX:DiagnosticDetails="], 1),
    (&["-XX:DiagnosticDetails"], 1),
    (&["-XX:DiagnosticDetails=b"], 1),
    (&["-XX:DiagnosticDetails=DumpThreads:0"], 1),
    (&["-XX:DiagnosticDetails=DumpThreads:+1"], 0),
    (&["-XX:DiagnosticDetails=DumpThreads:1,b"], 1),
    (&["-XX:DiagnosticDetails=b,a:1"], 1),
    (&["-XX:DiagnosticDetails=DumpThreads:1,,DumpRegisters:2"], 1),
    (&["-XX:DiagnosticDetails=,DumpThreads:1"], 1),
    (&["-XX:DiagnosticDetails=DumpThreads:2147483648"], 1),
    (&["-XX:DiagnosticDetails=*:x"], 1),
    (&["-XX:DiagnosticDetails=a:b:c"], 1),
    (&["-XX:DiagnosticDetails=a::1"], 1),
    (&["-XX:DiagnosticDetails=,"], 1),
    (&["-XX:DiagnosticDetails=:1"], 1),
    (&["-XX:DiagnosticDetails=a:"], 1),
    (&["-XX:DiagnosticDetails=DumpThreads:1,"], 1),
    (&["-XX:DiagnosticDetails=DumpThreads:1,,"], 1),
    (&["-XX:printGC"], 1),
    (&["-XX:+printGC"], 1),
    (&["-XX:+PrintG"], 1),
    (&["-XX:+PrntGC"], 1),
    (&["-XX:+PrintGCC"], 1),
    (&["-XX:+MaxHeap"], 1),
    (&["-XX:MaxHeapSiz=1"], 1),
    (&["-XX:+ExitOnOutOfMemoryErro"], 1),
    (&["-XX:+SafepointPromptne"], 1),
    (&["-XX:+TearDown"], 1),
    (&["-XX:+TearDownNanos"], 1),
    (&["-XX:+Verify"], 1),
    (&["-XX:+VerifyGC"], 1),
    (&["-XX:+VerifyBeforeG"], 1),
    (&["-XX:+TraceMetadat"], 1),
    (&["-XX:+TLABSiz"], 1),
    (&["-XX:+PrintFlag"], 1),
    (&["-XX:+Size"], 1),
    (&["-XX:+GC"], 1),
    (&["-XX:+é"], 1),
    (&["-XX:+PrintGC+"], 1),
    (&["-XX:+", "PrintGC"], 1),
    (&["-XX:++PrintGC"], 1),
    (&["-XX:+-PrintGC"], 1),
    (&["-XX:-+PrintGC"], 1),
    (&["-XX:+DumpHeapAndExit"], 1),
    (&["-XX:-DumpHeapAndExit"], 0),
    (&["-XX:-PrintVMInfoAndExit"], 0),
    (&["-XX:+PrintGCSummaryy"], 1),
    (&["-XX:UsePerfData"], 1),
    (&["-XX:-UsePerfData"], 0),
    (&["-XX:-DisableExplicitGC"], 0),
    (&["-XX:-AutomaticReferenceHandling"], 0),
    (&["-XX:+CollectYoungGenerationSeparately"], 0),
    (&["-XX:-EnableSignalHandling"], 0),
    (&["-XX:-InstallSegfaultHandler"], 0),
    (&["-XX:+DumpHeapAndExit", "-XX:-DumpHeapAndExit"], 0),
    (&["-XX:-DumpHeapAndExit", "-XX:+DumpHeapAndExit"], 1),
    (&["-XX:+PrintVMInfoAndExit", "-XX:-PrintVMInfoAndExit"], 0),
];

#[test]
fn each_option_ends_with_the_status_of_the_native_image() {
    for (options, expected) in NATIVE_STATUS {
        let status = match take(options.iter().map(OsString::from)) {
            Arguments::Tool(tool) => {
                assert!(tool.is_empty(), "{options:?}");
                0
            }
            Arguments::Exit(status) => status,
        };
        assert_eq!(status, *expected, "{options:?}");
    }
}
