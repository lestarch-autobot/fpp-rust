//! The options that the native image of `fprime-fpp` 4.0.0a3 knows after
//! `-XX:`: those of its listing (`-XX:PrintFlags=`), in the order in which
//! it proposes them for a misspelt name (seen for the names that are
//! proposed together; the order of the others cannot be seen).

use super::Heap;

/// What an option takes, as far as the answer to a malformed one needs it.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(super) enum Kind {
    /// `-XX:+Name` or `-XX:-Name`.
    Boolean,
    /// A number of 64 bits.
    Long,
    /// A number of 32 bits.
    Int,
    /// A size of the heap.
    Heap(Heap),
    /// A number; the runtime warns that the named option replaces this one.
    Deprecated(&'static str),
    /// Any text.
    Text,
    /// `MissingRegistrationReportingMode`: one of four names.
    ReportingMode,
    /// `PrintFlags`: a category of options, which the runtime lists.
    PrintFlags,
    /// `PrintFlagsWithExtraHelp`: the runtime prints help and ends.
    ExtraHelp,
    /// `DiagnosticDetails`: `pattern:level` entries.
    DiagnosticDetails,
}

use Kind::{Boolean, Int, Long, Text};

pub(super) const OPTIONS: [(&str, Kind); 52] = [
    ("ActiveProcessorCount", Int),
    ("AutomaticReferenceHandling", Boolean),
    ("DiagnosticDetails", Kind::DiagnosticDetails),
    ("DisableExplicitGC", Boolean),
    ("DumpHeapAndExit", Boolean),
    ("EnableSignalHandling", Boolean),
    ("InitialCollectionPolicy", Text),
    ("InstallSegfaultHandler", Boolean),
    ("LoopOnFatalError", Boolean),
    ("MaxNewSize", Kind::Heap(Heap::New)),
    ("MaxRAM", Long),
    ("MaximumHeapSizePercent", Int),
    ("MaximumYoungGenerationSizePercent", Int),
    ("CollectYoungGenerationSeparately", Boolean),
    ("MinHeapSize", Kind::Heap(Heap::Min)),
    ("MaxHeapSize", Kind::Heap(Heap::Max)),
    ("MaxHeapFree", Long),
    ("MinTLABSize", Long),
    ("PercentTimeInIncrementalCollection", Int),
    ("PrintFlagsWithExtraHelp", Kind::ExtraHelp),
    ("PrintFlags", Kind::PrintFlags),
    ("PrintGCSummary", Boolean),
    ("PrintGC", Boolean),
    ("PrintGCTimes", Boolean),
    ("PrintVMInfoAndExit", Boolean),
    ("ReportFatalErrorOnOutOfMemoryError", Boolean),
    ("ExitOnOutOfMemoryError", Boolean),
    ("ImplicitExceptionWithoutStacktraceIsFatal", Boolean),
    ("MemoryMaskingAndFencing", Boolean),
    ("MissingRegistrationReportingMode", Kind::ReportingMode),
    ("MissingRegistrationWarnContextLines", Int),
    ("ReservedAddressSpaceSize", Long),
    ("SoftRefLRUPolicyMSPerMB", Int),
    ("StackSize", Long),
    ("TLABSize", Long),
    ("ResizeTLAB", Boolean),
    ("TearDownWarningSeconds", Long),
    (
        "TearDownFailureNanos",
        Kind::Deprecated("TearDownFailureSeconds"),
    ),
    ("SafepointPromptnessFailureNanos", Long),
    (
        "TearDownWarningNanos",
        Kind::Deprecated("TearDownWarningSeconds"),
    ),
    ("SafepointPromptnessWarningNanos", Long),
    ("TearDownFailureSeconds", Long),
    ("TraceClassLoading", Boolean),
    ("TraceHeapChunks", Boolean),
    ("TraceMetadata", Text),
    ("TraceMetadataConditionPackages", Text),
    ("UnsafeDumpOtherThreadStacksOnFatalError", Boolean),
    ("UsePerfData", Boolean),
    ("VerboseGC", Boolean),
    ("VerifyAfterGC", Boolean),
    ("VerifyBeforeGC", Boolean),
    ("VerifyDuringGC", Boolean),
];
