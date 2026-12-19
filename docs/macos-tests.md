# Tests that do not run on macOS

Every test of the workspace that is compiled for Linux only (any `cfg`
that names `target_os = "linux"`, on the test, its module or its file),
with the reason. `scripts/check-macos-tests.py` (run by CI) fails when a test is
compiled for Linux only and is not in this table, or is in the table and
no longer is. The script runs on Linux and reads the sources, so it holds
while the macOS jobs of CI are off ([macos-ci.md](macos-ci.md)): the tests
below are the ones that a run on a macOS machine does not have either.

| Test file | Test | Why not on macOS |
| --- | --- | --- |
| `fpp/tests/default_value_memory.rs` | `nested_struct_defaults_stay_within_the_memory_of_the_reference` | limits the address space with `ulimit -v`, which macOS does not enforce |
| `fpp/tests/default_value_memory.rs` | `chains_of_definitions_stay_within_bounded_memory_and_time` | as above |
| `fpp/tests/default_value_memory.rs` | `string_values_end_at_the_limit_of_the_java_runtime` | as above |
| `fpp/tests/default_value_memory.rs` | `diamonds_of_definitions_stay_within_bounded_memory_and_time` | as above |
| `fpp/tests/default_value_memory.rs` | `integer_values_end_at_the_limit_of_the_java_runtime` | as above |
| `fpp/tests/out_of_memory.rs` | `a_tool_that_runs_out_of_memory_says_so_once_and_exits_with_status_1` | `ulimit -v` |
| `fpp_format/tests/out_of_memory.rs` | `running_out_of_memory_is_reported_once_with_status_1` | `ulimit -v` |
| `fpp_lsp_server/tests/out_of_memory.rs` | `the_outcomes_are_told_apart_by_the_whole_of_standard_error` | `ulimit -v` |
| `fpp_lsp_server/tests/out_of_memory.rs` | `a_server_without_memory_for_its_threads_says_so_and_exits_with_status_1` | `ulimit -v` |
| `fpp_lsp_server/tests/out_of_memory.rs` | `a_crash_of_the_server_is_no_end_of_the_loader` | `ulimit -v` (the file) |
| `fpp_lsp_server/tests/out_of_memory.rs` | `a_process_that_aborts_is_judged_by_what_it_wrote` | `ulimit -v` (the file) |
| `fpp/tests/ascii_reads_no_locale.rs` | `a_run_of_ascii_alone_opens_no_file_of_locales` | plants the file of the locale as a named pipe through `LOCPATH`, which only the C library of Linux (glibc) reads |
| `fpp_layout_writer/src/java_files.rs` | `create_directories_does_what_the_runtime_does` | replays answers of the Java runtime that were recorded on Linux: the texts of the operating system and what it allows on a directory differ on macOS (the module is `cfg(all(test, target_os = "linux"))`) |
| `fpp/tests/layout_locale.rs` | `a_stale_file_outside_ascii_stays_in_the_c_locale` | the expected results are the reference's on Linux: on macOS the Java runtime reads file names as UTF-8 in every locale (`scripts/differential-locales.py --system` covers macOS) |
| `fpp/tests/layout_locale.rs` | `a_stale_file_outside_ascii_is_deleted_in_a_utf8_locale` | as above |
| `fpp/tests/layout_locale.rs` | `a_directory_outside_ascii_is_no_path_in_the_c_locale` | as above |
| `fpp/tests/layout_locale.rs` | `a_directory_outside_ascii_is_created_in_a_utf8_locale` | as above |
| `fpp/tests/layout_locale.rs` | `a_dictionary_directory_outside_ascii_is_no_path_in_the_c_locale` | as above |
| `fpp/tests/layout_locale.rs` | `a_dictionary_directory_that_is_not_there_is_an_error_in_a_utf8_locale` | as above |
| `fpp/tests/restart_without_backtrace.rs` | `the_tool_starts_once_without_the_variable_and_twice_with_it` | reads the arguments and environment of the child from `/proc` |
| `fpp/tests/restart_without_backtrace.rs` | `the_tool_starts_again_whatever_the_value_of_the_variable` | as above |
| `fpp/tests/restart_without_backtrace.rs` | `the_tool_that_started_again_has_the_same_name_and_arguments` | as above |
| `fpp/tests/restart_without_backtrace.rs` | `the_streams_and_the_status_are_those_of_the_tool_that_did_not_start_again` | as above (one file; the test itself needs no `/proc`) |
| `fpp/tests/restart_without_backtrace.rs` | `closed_standard_input_is_still_seen_as_closed` | as above |
| `fpp/tests/restart_without_backtrace.rs` | `a_user_cannot_name_standard_input_closed` | as above |
| `fpp/tests/restart_without_backtrace.rs` | `a_signal_ends_the_tool_that_started_again_as_it_ends_the_other` | as above |
| `fpp/tests/template_author.rs` | `a_user_without_a_password_entry_is_a_question_mark` | needs a user namespace (`unshare --user`) |
| `fpp/tests/template_author.rs` | `the_author_is_the_real_user_and_not_the_effective_user` | needs `setpriv` |
| `fpp_lsp_server/tests/supervisor_states.rs` | `a_worker_that_is_stopped_before_it_runs` | finds the child that has not run its program yet in `/proc/<pid>/task` |
| `fpp_lsp_server/tests/worker_start.rs` | `a_worker_stopped_before_its_program_runs_ends_with_the_input` | finds the child that has not run its program yet in `/proc/<pid>/task` (the file) |
| `fpp_lsp_server/tests/worker_start.rs` | `a_worker_stopped_before_its_program_runs_ends_with_a_signal` | finds the child that has not run its program yet in `/proc/<pid>/task` (the file) |
| `fpp_lsp_server/tests/memory.rs` | `alternating_edits` | reads the resident set from `/proc`; on macOS the soak (`scripts/robustness-soak.py`) holds the resident bound |
| `fpp_lsp_server/tests/memory.rs` | `distinct_invalid_edits` | as above |
| `fpp_lsp_server/tests/unread_flood.rs` | `a_flood_that_is_not_read_ends_the_session_within_the_stated_memory` | reads the peak resident set from `/proc` |

The Python tests skip by what the system has, on any platform:
`test_robustness.py` skips one test without `/dev/zero`, one without
`signal.pthread_kill`, one without `os.fork`, one before Python 3.12 (no
subinterpreters), and on macOS the test that limits the address space
(`RLIMIT_AS` is enforced on Linux only) and the test that counts the
threads of the process in `/proc/self/task`.

## Tests that do not run on Linux aarch64

Every test of the workspace that is compiled for one architecture only, with
the reason. `scripts/check-macos-tests.py` fails when a test has a gate of
`target_arch` and is not in this table, or is in the table and has none.

| Test file | Test | Runs on | Why not elsewhere |
| --- | --- | --- | --- |
| `fpp/tests/restart_without_backtrace.rs` | `the_tool_starts_once_without_the_variable_and_twice_with_it` | x86_64 (Linux with glibc) | counts the starts of the tool in the statistics that the loader of glibc writes (`LD_DEBUG=statistics`), which it writes on x86-64 only; the other tests of the file show the second start on every architecture of Linux |
