#!/usr/bin/env python3
"""Models in which a number that the user writes is very large, through
every tool: no number of a model may decide how much memory a tool takes.

A model here is one base model with one of its numbers (`SIZES`: the size
of an array, of a port array, of a string, of a queue, an identifier, an
index of a connection, ...) set to one of `VALUES`: 0, 1, 2^16, 2^31-1 and
the bounds of the integer types around which the reference changes what it
accepts. The largest value that `fpp-check` accepts for each number is
among them; the run prints it.

    scripts/model-sizes.py --generate DIR    # write the models, and the largest
                                             # value of each number that fpp-check
                                             # (target/release) accepts: accepted.txt
    scripts/model-sizes.py --check DIR       # DIR holds exactly these models
    scripts/model-sizes.py --developer-tools # fpp-format, fpp-query, fpp-diagram
    scripts/model-sizes.py --reference       # the compiler tools against the reference

`--developer-tools` runs `fpp-format`, `fpp-query` with every preset and
`fpp-diagram` with every kind, mode and format on every model, each in a
process of its own with a limit of address space (`--memory`, MiB) and of
time (`--seconds`). A run fails by name when the tool is ended by a signal
(an abort on a failed allocation, a kill), when it runs out of time, and
when its status is not 0 or 1 or it reports a panic.

`--reference` runs the compiler tools of fpp-rust (`target/release`) on the
same models against the reference, the jar and the native image
(`target/reference/bin`, `target/reference/native`): standard output,
standard error, status and written files must be the same.

The language server and the Python bindings take the same models from
`tests/model-sizes` (`fpp_lsp_server/tests/sweep.rs`,
`fpp_python/tests/test_model_sizes.py`); `docs/MODEL-SIZES.md` lists the
places where a number of a model decides an allocation or a loop.
"""

import argparse
import concurrent.futures
import glob
import os
import resource
import signal
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

#: The base model: every `{name}` is a number of `SIZES`
BASE = """\
type FwSizeStoreType = U16
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwTlmPacketizeIdType = U16
type FwPacketDescriptorType = U16
type FwIdType = U32
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwDpPriorityType = U32
type FwSizeType = U64
type FwQueuePriorityType = U32
type FwSignedSizeType = I64
type FwEnumStoreType = I32
type FwTaskPriorityType = U32
type FwIndexType = I16
type FwAssertArgType = I32
type FwTraceIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
constant FW_OBJ_SIMPLE_REG_BUFF_SIZE = 255
constant FW_QUEUE_SIMPLE_QUEUE_ENTRIES = 16
constant FW_ASSERT_COUNT_MAX = 10
constant FW_CONTEXT_DONT_CARE = 0xFF
constant FW_SERIALIZE_TRUE_VALUE = 0xFF
constant FW_SERIALIZE_FALSE_VALUE = 0x00
module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port Log
  port LogText
  port Time
  port Tlm
  port PrmGet
  port PrmSet
  port DpRequest
  port DpResponse
  port DpSend
  port DpGet
  enum DpState { UNTRANSMITTED, PARTIAL, TRANSMITTED }
  enum SerialStatus { OK }
  enum DeserialStatus { OK }
  enum Enabled { DISABLED, ENABLED }
  enum ParamValid { INVALID, VALID }
  enum CmdResponse { OK }
  enum Wait { WAIT, NO_WAIT }
  enum Success { FAILURE, SUCCESS }
  enum TlmValid { INVALID, VALID }
  enum Active { ACTIVE, INACTIVE }
  struct TimeValue { seconds: U32 }
  struct TimeIntervalValue { seconds: U32 }
  module DpCfg { enum ProcType { A } }
}
constant c = {constant}
constant sum = c + {constant_operand}
constant elements = [ {constant_element}, 2 ]
enum E : U64 { X = {enum_constant}, Y = 0 }
array A = [{array}] U8
array Inner = [2] U8
array Outer = [{array_of_arrays}] Inner
array Strings = [{array_of_strings}] string size 4
array Wide = [3] string size {array_string}
array Defaulted = [{array_with_default}] U32 default 7
struct St { m: [{member_array}] U32, s: string size {member_string}, e: E }
type Str = string size {alias_string}
constant size_of = sizeof(A) + sizeof(St)
port P
port R(s: string size {port_string}, a: A, o: Outer)
state machine M {
  action act
  signal sig
  initial enter S
  state S { on sig do { act } enter T }
  state T
}
passive component C {
  output port q: [{output_ports}] P
  sync input port r: [{input_ports}] P
  output port matched_out: [{matched_ports}] P
  sync input port matched_in: [{matched_ports}] P
  match matched_out with matched_in
  output port numbered: [{numbered_ports}] P
}
active component Act {
  async input port a: [{async_ports}] P priority {port_priority}
  internal port ip(x: U32) priority {internal_priority}
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product request port productRequestOut
  async product recv port productRecvIn priority {product_priority}
  product send port productSendOut
  async command CMD(s: string size {command_string}) opcode {opcode} priority {command_priority}
  event Ev(a: U32) severity activity high id {event} format "{{}}" throttle {throttle}
  event Timed severity warning low format "x" throttle 2 every {{ seconds = {throttle_seconds}, useconds = {throttle_useconds} }}
  telemetry Ch: U32 id {channel} low {{ red {limit} }}
  telemetry Arr: A
  telemetry Struct: St
  param Prm: U32 default {param_default} id {param} set opcode {set_opcode} save opcode {save_opcode}
  param ArrPrm: A
  product record Rec: U32 id {record}
  product record Many: A array
  product container Cont id {container} default priority {container_priority}
  state machine instance sm: M priority {state_machine_priority}
}
instance c1: C base id {base_id}
instance c2: C base id 0x20000000
instance act: Act base id 0x30000000 queue size {queue} stack size {stack} priority {priority} cpu {cpu}
passive component TimeSrc { sync input port t: Fw.Time }
instance ts: TimeSrc base id 0x40000000
deployment topology T {
  instance c1
  instance c2
  instance act
  instance ts
  connections G {
    c1.q[{output_index}] -> c2.r[{input_index}]
    c1.numbered -> c2.r
    c2.numbered -> act.a
  }
  time connections instance ts
  telemetry packets Pk {
    packet One id {packet} group {packet_group} { act.Ch }
    packet Two group 1 { act.Arr
      act.Struct }
  } omit { }
}
"""

#: The numbers of the base model, each with the value it has while another
#: one is varied
SIZES = {
    "constant": 1,
    "constant_operand": 1,
    "constant_element": 1,
    "enum_constant": 1,
    "array": 3,
    "array_of_arrays": 2,
    "array_of_strings": 2,
    "array_string": 4,
    "array_with_default": 2,
    "member_array": 2,
    "member_string": 4,
    "alias_string": 4,
    "port_string": 4,
    "output_ports": 2,
    "input_ports": 2,
    "matched_ports": 2,
    "numbered_ports": 2,
    "async_ports": 2,
    "port_priority": 1,
    "internal_priority": 1,
    "product_priority": 1,
    "command_string": 4,
    "opcode": 1,
    "command_priority": 1,
    "event": 1,
    "throttle": 3,
    "throttle_seconds": 1,
    "throttle_useconds": 1,
    "channel": 1,
    "limit": 1,
    "param_default": 1,
    "param": 1,
    "set_opcode": 0x20,
    "save_opcode": 0x21,
    "record": 1,
    "container": 2,
    "container_priority": 1,
    "state_machine_priority": 1,
    "base_id": 0x10000000,
    "queue": 10,
    "stack": 1024,
    "priority": 1,
    "cpu": 1,
    "output_index": 0,
    "input_index": 0,
    "packet": 0,
    "packet_group": 0,
}

#: The values of each number
VALUES = [
    0, 1, 2**16, 2**31 - 2, 2**31 - 1, 2**31, 2**32 - 1, 2**32,
    2**63 - 1, 2**63, 2**64 - 1, 2**64,
]

#: Models with more than one large number: the sizes multiply
EXTRA = {
    "nested_arrays": {"array_of_arrays": 2**31 - 1, "array": 2**31 - 1, "member_array": 2**31 - 1},
    "all_port_arrays": {name: 2**31 - 1 for name in ("output_ports", "input_ports", "async_ports")},
    "three_million_ports": {"output_ports": 3_000_000},
    "all_strings": {
        name: 2**31 - 1
        for name in ("array_string", "member_string", "alias_string", "port_string", "command_string")
    },
    "last_index": {"output_ports": 2**31 - 1, "output_index": 2**31 - 2},
    "all_arrays_with_default": {"array_with_default": 2**31 - 1, "array_of_strings": 2**31 - 1},
}


def models():
    """`{file name: text}`, the base model first"""
    def text(values):
        out = BASE
        for name, value in dict(SIZES, **values).items():
            out = out.replace("{" + name + "}", str(value))
        return out.replace("{{", "{").replace("}}", "}")

    out = {"base.fpp": text({})}
    for name in SIZES:
        for value in VALUES:
            out[f"{name}_{value}.fpp"] = text({name: value})
    for name, values in EXTRA.items():
        out[f"{name}.fpp"] = text(values)
    return out


def generate(directory):
    os.makedirs(directory, exist_ok=True)
    for name, text in models().items():
        with open(os.path.join(directory, name), "w") as out:
            out.write(text)
    if os.path.exists(os.path.join(ROOT, "target", "release", "fpp-check")):
        with open(os.path.join(directory, "accepted.txt"), "w") as out:
            out.write(accepted(directory))


def check(directory):
    wanted = models()
    found = {os.path.basename(path) for path in glob.glob(os.path.join(directory, "*.fpp"))}
    wrong = sorted(found ^ set(wanted))
    for name in sorted(found & set(wanted)):
        with open(os.path.join(directory, name)) as text:
            if text.read() != wanted[name]:
                wrong.append(name)
    if wrong:
        print(f"{directory} is not what scripts/model-sizes.py --generate writes: {wrong[:10]}")
        return 1
    print(f"{len(wanted)} models")
    return 0


def accepted(directory):
    """`{number: the largest of VALUES with which fpp-check accepts the model}`
    as text, one `name value` per line (`none` when it accepts no value)"""
    tool = os.path.join(ROOT, "target", "release", "fpp-check")
    largest = {}
    for name in SIZES:
        for value in VALUES:
            done = subprocess.run(
                [tool, os.path.join(directory, f"{name}_{value}.fpp")], capture_output=True)
            if done.returncode == 0:
                largest[name] = value
    return "".join(f"{name} {largest.get(name, 'none')}\n" for name in SIZES)


def check_accepted(directory):
    """`accepted.txt` of the directory is what fpp-check accepts: the
    bindings take the models to sweep from it"""
    with open(os.path.join(directory, "accepted.txt")) as listed:
        if listed.read() != accepted(directory):
            print(f"{directory}/accepted.txt is not what scripts/model-sizes.py --generate writes")
            return 1
    return 0


def limited(memory):
    def set_limits():
        if sys.platform.startswith("linux"):
            resource.setrlimit(resource.RLIMIT_AS, (memory << 20, memory << 20))
        resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    return set_limits


def run(command, cwd, memory, seconds):
    """(status or the name of what ended the run, stdout, stderr)"""
    try:
        done = subprocess.run(
            command, cwd=cwd, capture_output=True, timeout=seconds, preexec_fn=limited(memory),
            stdin=subprocess.DEVNULL)
    except subprocess.TimeoutExpired:
        return f"no end within {seconds} s", b"", b""
    if done.returncode < 0:
        return f"ended by signal {-done.returncode}", done.stdout, done.stderr
    return done.returncode, done.stdout, done.stderr


def developer_commands(release):
    """(name, command without the model) of every run of a developer tool"""
    out = [("fpp-format", [os.path.join(release, "fpp-format"), "--stdin-file"])]
    for rules in sorted(glob.glob(os.path.join(ROOT, "fpp_query", "presets", "*.toml"))):
        preset = os.path.basename(rules)
        out.append((f"fpp-query {preset}", [os.path.join(release, "fpp-query"), "--rules", rules]))
        out.append((f"fpp-query --json {preset}",
                    [os.path.join(release, "fpp-query"), "--json", "--rules", rules]))
    diagram = os.path.join(release, "fpp-diagram")
    for kind, name in (("component", "C"), ("component", "Act"), ("topology", "T"),
                       ("connection-group", "T.G")):
        out.append((f"fpp-diagram {kind} {name}", [diagram, "--kind", kind, "--name", name]))
    out.append(("fpp-diagram topology T --hide-unused-ports",
                [diagram, "--kind", "topology", "--name", "T", "--hide-unused-ports"]))
    for mode in ("uml", "flattened"):
        for fmt in ("mermaid", "sprotty"):
            out.append((f"fpp-diagram state-machine M {mode} {fmt}",
                        [diagram, "--kind", "state-machine", "--name", "M", "--mode", mode,
                         "--format", fmt]))
    return out


def developer_tools(directory, memory, seconds):
    release = os.path.join(ROOT, "target", "release")
    build = subprocess.run(
        ["cargo", "build", "--release", "-p", "fpp", "-p", "fpp_format", "-p", "fpp_query",
         "-p", "fpp_diagram"],
        cwd=ROOT)
    if build.returncode or check_accepted(directory):
        return 1
    commands = developer_commands(release)
    names = sorted(models())

    def one(name):
        failures = []
        statuses = {}
        for what, command in commands:
            if command[-1] == "--stdin-file":
                # fpp-format rewrites a file it is given: it reads this one
                with open(os.path.join(directory, name), "rb") as text:
                    try:
                        done = subprocess.run(
                            command[:-1] + ["--stdin"], stdin=text, capture_output=True,
                            timeout=seconds, preexec_fn=limited(memory))
                        status, stderr = done.returncode, done.stderr
                        if status < 0:
                            status = f"ended by signal {-status}"
                    except subprocess.TimeoutExpired:
                        status, stderr = f"no end within {seconds} s", b""
            else:
                status, _, stderr = run(command + [name], directory, memory, seconds)
            statuses[what] = status
            if status not in (0, 1) or b"panicked" in stderr or b"memory allocation" in stderr:
                failures.append(f"{name}: {what}: {status}: "
                                f"{stderr.decode(errors='replace').strip()[:300]}")
        return failures, statuses

    failed = []
    counts = {}
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool:
        for failures, statuses in pool.map(one, names):
            failed += failures
            for what, status in statuses.items():
                counts.setdefault(what.split(" ")[0], {}).setdefault(status, 0)
                counts[what.split(" ")[0]][status] += 1
    for line in failed:
        print(line)
    for tool, by_status in sorted(counts.items()):
        print(f"{tool}: " + ", ".join(f"{n} with status {s}" for s, n in sorted(by_status.items(), key=str)))
    print(f"{len(names)} models, {len(commands)} runs of a developer tool on each "
          f"within {memory} MiB and {seconds} s: {len(failed)} failed")
    return 1 if failed else 0


#: The compiler tools, each with its arguments before the model; `{out}` is
#: a new directory
COMPILER_TOOLS = [
    ("fpp-check", []),
    ("fpp-check", ["-u", "{out}/unconnected.txt"]),
    ("fpp-depend", []),
    ("fpp-filenames", []),
    ("fpp-locate-defs", []),
    ("fpp-locate-uses", []),
    ("fpp-to-cpp", ["-d", "{out}"]),
    ("fpp-to-cpp", ["-d", "{out}", "-u"]),
    ("fpp-to-cpp", ["-d", "{out}", "-t"]),
    ("fpp-to-dict", ["-d", "{out}"]),
    ("fpp-to-layout", ["-d", "{out}"]),
    ("fpp-to-fpp", []),
    ("fpp-syntax", []),
]


def tree(directory):
    out = {}
    for path in sorted(glob.glob(os.path.join(directory, "**"), recursive=True)):
        if os.path.isfile(path):
            with open(path, "rb") as data:
                out[os.path.relpath(path, directory)] = data.read()
    return out


#: The memory (MiB) that a tool of the reference may take
REFERENCE_MEMORY = 3072


def watched(command, cwd, seconds, env):
    """(status, stdout, stderr) of the command, or "out of memory" when its
    resident memory passes `REFERENCE_MEMORY`, or "no end". The native image
    of the reference does not start with a limit of address space, so its
    memory is read while it runs."""
    import threading
    import time

    process = subprocess.Popen(
        command, cwd=cwd, env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        stdin=subprocess.DEVNULL, start_new_session=True)
    ended = []

    def watch():
        start = time.monotonic()
        while process.poll() is None:
            # The tool and what it started: a launcher is a shell
            resident = 0
            pids = [process.pid]
            for pid in pids:
                try:
                    with open(f"/proc/{pid}/statm") as statm:
                        resident += int(statm.read().split()[1]) * os.sysconf("SC_PAGE_SIZE")
                    with open(f"/proc/{pid}/task/{pid}/children") as children:
                        pids += [int(child) for child in children.read().split()]
                except (OSError, IndexError, ValueError):
                    pass
            if resident > REFERENCE_MEMORY << 20:
                ended.append("out of memory")
            elif time.monotonic() - start > seconds:
                ended.append("no end")
            if ended:
                os.killpg(process.pid, signal.SIGKILL)
                return
            time.sleep(0.05)

    watcher = threading.Thread(target=watch)
    watcher.start()
    out, err = process.communicate()
    watcher.join()
    if ended:
        return (ended[0],)
    if b"OutOfMemoryError" in err:
        return ("out of memory",)
    return process.returncode, out, err


#: The models on which a tool of the reference may run out of memory, by name
REFERENCE_OUT_OF_MEMORY = os.path.join(ROOT, "tests", "model-sizes", "reference-out-of-memory.txt")


def reference(directory, seconds, only, shard):
    import scratch

    with open(REFERENCE_OUT_OF_MEMORY) as lines:
        exempt = {line.strip() for line in lines if line.strip() and not line.startswith("#")}

    sets = {
        "fpp-rust": os.path.join(ROOT, "target", "release"),
        "jar": os.path.join(ROOT, "target", "reference", "bin"),
        "native": os.path.join(ROOT, "target", "reference", "native"),
    }
    for name, path in sets.items():
        if not os.path.exists(os.path.join(path, "fpp-check")):
            print(f"no {name} tools in {path}")
            return 1
    names = [name for name in sorted(models()) if not only or name in only]
    unknown = sorted(exempt - set(models()))
    if unknown:
        print(f"{os.path.relpath(REFERENCE_OUT_OF_MEMORY, ROOT)} names no model: {unknown}")
        return 1
    if shard:
        index, _, count = shard.partition("/")
        names = names[int(index)::int(count)]
    tools = [(tool, args) for tool, args in COMPILER_TOOLS
             if all(os.path.exists(os.path.join(path, tool)) for path in sets.values())]
    scratch_root = os.path.join(ROOT, "target", "model-sizes")
    os.makedirs(scratch_root, exist_ok=True)
    environment = dict(os.environ, FPP_REF_JAVA_OPTIONS=f"-Xmx{REFERENCE_MEMORY}m")

    def one(job):
        index, name, (tool, args) = job
        results = {}
        # The same directory for the three tool sets: the tools write its
        # path into what they generate
        work = os.path.join(scratch_root, str(index), "w")
        for which, path in sets.items():
            os.makedirs(os.path.join(work, "out"))
            command = [os.path.join(path, tool)] + [a.replace("{out}", "out") for a in args]
            result = watched(command + [os.path.join(directory, name)], work, seconds, environment)
            results[which] = result + (tree(work),) if len(result) == 3 else result
            scratch.remove_tree(os.path.join(scratch_root, str(index)))
        return name, tool, args, results

    jobs = [(index, name, tool) for index, (name, tool) in
            enumerate((name, tool) for name in names for tool in tools)]
    differences = 0
    exhausted = {}
    accepted = {}
    with concurrent.futures.ThreadPoolExecutor(max(1, (os.cpu_count() or 2) // 2)) as pool:
        for name, tool, args, results in pool.map(one, jobs):
            mine = results["fpp-rust"]
            if tool == "fpp-check" and not args and mine[0] == 0:
                size, _, value = name[:-4].rpartition("_")
                if value.isdigit():
                    accepted[size] = max(accepted.get(size, -1), int(value))
            for which in ("jar", "native"):
                theirs = results[which]
                if theirs == mine:
                    continue
                if theirs == ("out of memory",) and len(mine) == 4:
                    # The reference needs memory by the number of the model
                    # and fpp-rust does not: HISTORY.md, "Huge arrays"
                    exhausted.setdefault(name, set()).add(f"{tool} ({which})")
                    if name in exempt:
                        continue
                    differences += 1
                    print(f"NOT LISTED in {os.path.relpath(REFERENCE_OUT_OF_MEMORY, ROOT)}: "
                          f"{tool} {' '.join(args)} {name}: the {which} ran out of "
                          f"{REFERENCE_MEMORY} MiB and fpp-rust answered")
                    continue
                differences += 1
                print(f"DIFFER from {which}: {tool} {' '.join(args)} {name}: fpp-rust "
                      f"{mine[0]} {mine[2][:200] if len(mine) > 1 else ''}")
                print(f"  {which}: {theirs[0]} {theirs[2][:200] if len(theirs) > 1 else ''}")
                if len(mine) == 4 and len(theirs) == 4 and mine[3] != theirs[3]:
                    files = sorted(f for f in set(mine[3]) | set(theirs[3])
                                   if mine[3].get(f) != theirs[3].get(f))
                    print(f"  files that differ: {files[:5]}")
    for size in SIZES:
        print(f"largest value of {size} that fpp-check accepts: {accepted.get(size, 'none')}")
    for name, runs in sorted(exhausted.items()):
        print(f"the reference ran out of {REFERENCE_MEMORY} MiB, fpp-rust answered: {name}: "
              f"{', '.join(sorted(runs))}")
    # A listed model that the reference answers is compared like any other:
    # its line says that nothing checks it, so it must go
    for name in sorted((exempt & set(names)) - set(exhausted)):
        differences += 1
        print(f"LISTED in {os.path.relpath(REFERENCE_OUT_OF_MEMORY, ROOT)} and the reference "
              f"did not run out of memory: {name}: remove its line")
    print(f"{len(names)} models, {len(tools)} runs of a compiler tool on each, against the jar "
          f"and the native image: {differences} differ or are listed wrongly; on "
          f"{len(exhausted)} models the reference ran out of memory")
    return 1 if differences else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--generate", metavar="DIR")
    parser.add_argument("--check", metavar="DIR")
    parser.add_argument("--developer-tools", action="store_true")
    parser.add_argument("--reference", action="store_true")
    parser.add_argument("--models", default=os.path.join(ROOT, "tests", "model-sizes"))
    parser.add_argument("--memory", type=int, default=1024, help="MiB of address space")
    parser.add_argument("--seconds", type=int, default=60)
    parser.add_argument("--only", action="append", default=[], help="a model, by file name")
    parser.add_argument("--shard", metavar="I/N", help="with --reference: every N-th model from the I-th")
    args = parser.parse_args()
    status = 0
    if args.generate:
        generate(args.generate)
    if args.check:
        status |= check(args.check)
    if args.developer_tools:
        status |= check(args.models) or developer_tools(args.models, args.memory, args.seconds)
    if args.reference:
        status |= check(args.models) or reference(args.models, max(args.seconds, 300), args.only, args.shard)
    return status


if __name__ == "__main__":
    sys.exit(main())
