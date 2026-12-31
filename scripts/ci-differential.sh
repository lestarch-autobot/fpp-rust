#!/bin/sh
# One part of the Differential check of CI (.github/workflows/ci.yml runs the
# parts as parallel jobs; the check passes only if every part does). Every
# part needs target/release (cargo build --release -p fpp) and the reference
# tools (scripts/fetch-reference.sh).
#
# usage: scripts/ci-differential.sh <part>
#        scripts/ci-differential.sh supplemental <shard> <shards>
set -eu
cd "$(dirname "$0")/.."

case "${1:-}" in
cli)
    # The command-line interface of every tool, the scripts themselves and
    # the manifest (the reference tools pass every reference test)
    scripts/differential-cli.sh
    scripts/test-differential.sh
    scripts/test-differential-corpus.sh
    # The scripts that change the settings of macOS, with stand-ins for its
    # utilities: a run inside another is refused and nothing is lost
    scripts/test-macos-settings.sh
    shellcheck -S warning scripts/*.sh scripts/fprime/*.sh
    # The index of the scripts names every script
    for script in scripts/*.sh scripts/*.py scripts/fprime/*.sh scripts/fprime/*.py; do
        grep -q "\`${script#scripts/}\`" scripts/README.md ||
            { echo "scripts/README.md does not name $script" >&2; exit 1; }
    done
    # The syntax of the workflow files: an invalid file never runs and
    # reports nothing
    curl -fsSL --retry 5 -o target/actionlint.tar.gz \
        https://github.com/rhysd/actionlint/releases/download/v1.7.7/actionlint_1.7.7_linux_amd64.tar.gz
    echo "023070a287cd8cccd71515fedc843f1985bf96c436b7effaecce67290e7e0757  target/actionlint.tar.gz" | sha256sum -c -
    mkdir -p target/actionlint
    tar -xzf target/actionlint.tar.gz -C target/actionlint actionlint
    # ... and the scripts in them: shellcheck at the level of the line above
    # (its info-level notes are not failures), pyflakes for the Python steps
    python3 -m pip install -q pyflakes==3.2.0
    SHELLCHECK_OPTS='-S warning' target/actionlint/actionlint \
        -ignore 'label "macos-15-intel" is unknown'
    # The lint itself: it rejects planted workflows, with shellcheck and
    # pyflakes at work (actionlint skips their checks when they are missing)
    scripts/test-workflow-lint.sh target/actionlint/actionlint
    # The Python scripts of the repository: undefined names, unused imports
    # (every Python file of the repository: actionlint only sees Python that
    # is inline in a workflow; the one file left out re-exports the native
    # module with a star import, which pyflakes cannot follow)
    git ls-files '*.py' ':!fpp_python/python/fpp/__init__.py' | xargs python3 -m pyflakes
    # A job without a time limit runs for six hours when a test hangs
    python3 scripts/check-job-timeouts.py
    # A pipe into `grep -q` or `head` fails the step when the writer is the
    # slower: status 141 under pipefail
    python3 scripts/check-pipes.py
    # A `cargo test` with a filter that matches no test passes: the wrapper
    # that requires the named tests refuses planted outputs
    python3 scripts/cargo-test-named.py --self-test
    python3 scripts/cargo-test-named.py --lint
    # A path filter that matches nothing, or leaves out a file the workflow
    # uses, never starts the workflow for it
    python3 scripts/check-path-filters.py --self-test
    python3 scripts/check-path-filters.py
    # The runner of the plants refuses a plant that is not caught, does not
    # apply or does not build
    python3 scripts/plants.py --self-test
    # A group or shard that selects no plant is an error, and the jobs of
    # the Plants workflow run every directory of tests/plants
    python3 scripts/plants.py --check-jobs
    # The launcher of the reference gives the JVM no option from the
    # environment but FPP_REF_JAVA_OPTIONS
    scripts/test-reference-launcher.sh
    # The jobs that the merge check takes as skipped by design are the jobs
    # with a condition, no more and no fewer
    python3 scripts/check-merge-head.py --self-test
    python3 scripts/lsp_answers.py --self-test
    python3 scripts/lsp-wrong-answers.py --self-test
    python3 scripts/mutation-survivors.py --self-test
    python3 scripts/check-platform-legs.py --self-test
    python3 scripts/coverage-summary.py --self-test
    # Every file of the tests that reads a clock is named by
    # docs/test-timing.md, with what the clock decides there
    python3 scripts/check-timing.py --self-test
    python3 scripts/check-timing.py
    # A module over 1,500 lines is named in the debt of STATUS.md
    python3 scripts/check-large-modules.py --self-test
    python3 scripts/check-large-modules.py
    # A column of the reference is a character of the editor
    python3 scripts/lsp-diagnostics-vs-check.py --self-test
    python3 scripts/conformance.py --update-manifest
    git diff --exit-code conformance/manifest.txt
    ;;
jvm)
    # What is written from the observed behaviour of the Java runtime
    # (docs/PROVENANCE.md): the tables of observed answers are what the
    # runtime answers, and the code does what the runtime does
    scripts/check-charsets.sh
    scripts/check-jdk-probes.sh
    scripts/check-native-encodings.sh
    scripts/charset-provenance.py
    ;;
node-ids)
    # The node identifiers and hashes that decide the order of the Scala hash
    # collections, then the tables of fpp_scala (generated by the Scala
    # runtime of the reference tools; the oracles are compiled by the first)
    # The lines of an output: none of an empty one, a carriage return is no end
    python3 -c 'import sys; sys.path.insert(0, "scripts"); from scala_oracle import lines
assert lines("") == [] and lines("a\n") == ["a"] and lines("a\r\nb") == ["a\r", "b"], "lines"'
    scripts/differential-node-ids.py reference/fpp/compiler/tools/fpp-syntax/test/empty.fpp
    scripts/differential-node-ids.py reference/fpp/compiler/tools \
        tests/supplemental/fpp-syntax/rev2s_node_ids \
        tests/supplemental/fpp-syntax/rev3s_node_ids \
        tests/supplemental/fpp-syntax/rev4s_node_ids \
        tests/supplemental/fpp-check/rev4s_qual_a \
        tests/supplemental/fpp-check/rev4s_qual_e
    java=${FPP_REF_JAVA:-java}
    scripts/check-reference-jdk.sh "$java"
    classpath=target/reference/bin/fpp.jar:target/oracle
    python3 scripts/scala-oracle/hash-cases.py > fpp_scala/tests/hashes.cases
    "$java" -XX:-UsePerfData -cp "$classpath" Hashes < fpp_scala/tests/hashes.cases > fpp_scala/tests/hashes.expected
    python3 scripts/scala-oracle/collection-cases.py > fpp_scala/tests/collection_order.cases
    "$java" -XX:-UsePerfData -cp "$classpath" CollectionOrder < fpp_scala/tests/collection_order.cases > fpp_scala/tests/collection_order.expected
    git diff --exit-code fpp_scala/tests
    ;;
oracles)
    # The hashes of the telemetry channel entries, and the symbols, implied
    # uses and used symbols that the Scala hash collections order. The floors
    # are the least numbers of models that must be compared and found the
    # same (about four fifths of what the runs find): a run that compares
    # next to nothing fails
    scripts/differential-entry-hashes.py --at-least 50 tests/supplemental/fpp-to-cpp
    scripts/differential-semantic-oracles.py --every 2 \
        --at-least SymbolIds=220,TreeIds=270,ImpliedUses=110,UsedSymbols=60 \
        tests/supplemental/fpp-to-dict tests/supplemental/fpp-to-cpp tests/supplemental/fpp-check
    ;;
audit)
    # Every call of the reference that iterates over a Set or Map is in the
    # audit; a sample of the runs of the reference is traced for more
    scripts/audit-scala-collections.py --static
    scripts/audit-scala-collections.py --every 40
    ;;
errors)
    # The error paths of fpp-check and fpp-to-cpp on generated invalid models
    scripts/differential-errors.sh
    # fpp-check at every boundary between two passes of the semantic check:
    # an error of each pass alone and before an error of each later pass
    scripts/differential-pass-boundaries.py
    # That script does not see a stop: each stop of the analysis removed
    # alone must fail the test of the stops
    scripts/mutate-stops.py
    # An exception of the reference is a value in the analysis: no developer
    # tool can end with the panic that a compiler tool makes of it
    scripts/check-no-raise.py
    # A number of the model decides neither the memory nor the time of a
    # developer tool (docs/MODEL-SIZES.md)
    scripts/model-sizes.py --developer-tools
    # Every use written with the name of a definition of every kind, and
    # token mutants of the reference models: the reference throws on some,
    # and at no site that the inventory says is not reached
    scripts/differential-wrong-kinds.py --tools fpp-check,fpp-locate-uses --mutants 500
    # The source line of an error is printed whole however long it is (the
    # developer tools cut it; the compiler tools must not)
    scripts/differential-long-lines.py
    ;;
xml)
    # fpp-from-xml on generated documents: around the buffer bounds of
    # Xerces, in the multi-byte charsets of Java, under every charset name
    # and alias of the Java runtime, and from the generators of the fifth
    # review. A fixed seed, so that a failure is reproducible, and a seed of
    # this run, so that every run tries documents that no run has tried (the
    # scripts print the seed). Then the benchmark on three large documents
    # (valid, mostly comments, rejected at its end), within the limits of
    # scripts/bench-from-xml.py against the reference on the JVM and against
    # its native image (built here from the jar, as in the part `syntax`).
    # First, the scripts themselves: each must fail on a defective tool.
    seed=${GITHUB_RUN_ID:-$$}
    scripts/test-differential-xml.sh
    python3 scripts/differential-xml-buffers.py --seed 1 --cases 300
    python3 scripts/differential-xml-buffers.py --seed "$seed" --cases 300
    python3 scripts/differential-xml-charsets.py --seed 1 --cases 5
    python3 scripts/differential-xml-charsets.py --seed "$seed" --cases 5
    python3 scripts/differential-xml-charset-names.py
    python3 scripts/differential-xml-generated.py --seed 1
    python3 scripts/differential-xml-generated.py --seed "$seed"
    if ! [ -x target/reference/native/fpp-from-xml ]; then
        FPP_GRAALVM_JAVA_HOME=$(scripts/fetch-reference-graalvm.sh)
        export FPP_GRAALVM_JAVA_HOME
        scripts/build-reference-native.sh
    fi
    scripts/check-reference-native.sh
    python3 scripts/bench-from-xml.py --gate --native target/reference/native --gate-native
    ;;
locales)
    # Every tool in locales made here with localedef (ISO-8859-1, EUC-JP,
    # German in UTF-8; Turkish, Azerbaijani and Lithuanian, which have
    # another upper case) and in C, also with a category or a locale that
    # is not installed: arguments, file names and output follow the
    # character set of the locale, and names the case of its language, as
    # in the Java runtime
    scripts/ci-locales.sh
    python3 scripts/differential-locales.py --self-test
    python3 scripts/differential-locales.py
    # The same on a system without /usr/bin/locale, made in a mount
    # namespace: the tools then look for the locale as the C library does,
    # in the directories and in the archive
    python3 scripts/differential-no-locale-utility.py --self-test
    python3 scripts/differential-no-locale-utility.py
    # The lookup itself against the C library (its utility `locale`), on
    # generated directories of locales and names of every spelling
    cargo build --quiet --release -p fpp --example locale-probe
    python3 scripts/differential-locale-lookup.py --self-test
    for seed in ${FPP_LOCALE_SEEDS:-1 2}; do
        python3 scripts/differential-locale-lookup.py "$seed" 2000
    done
    # and on damaged archives
    python3 scripts/differential-locale-lookup.py --archives
    ;;
dict-layout)
    scripts/differential-supplemental.sh fpp-to-dict fpp-to-layout
    scripts/differential-generated.sh
    # Names and text outside the character set of the locale, in UTF-8, C,
    # single-byte and multi-byte locales made here with localedef (Linux only)
    if test "$(uname)" = Linux; then
        test -f /usr/share/i18n/charmaps/EUC-JP.gz || test -f /usr/share/i18n/charmaps/EUC-JP ||
            { sudo apt-get update -q && sudo apt-get install -y -q locales; }
        python3 scripts/differential-dict-layout-locales.py --self-test
        python3 scripts/differential-dict-layout-locales.py
    fi
    ;;
cpp)
    # The generated C++ for every model of the reference test tree and of
    # F Prime at the pinned commit
    scripts/differential-cpp-corpus.py \
        --known conformance/differential-cpp-known.txt reference/fpp/compiler/tools
    # shellcheck source=scripts/fprime/pins.sh
    . scripts/fprime/pins.sh
    if [ "$(git -C target/fprime rev-parse HEAD 2>/dev/null)" != "$FPRIME_COMMIT" ]; then
        git init -q target/fprime
        git -C target/fprime fetch -q --depth 1 "$FPRIME_REPOSITORY" "$FPRIME_COMMIT"
        git -C target/fprime checkout -q FETCH_HEAD
    fi
    scripts/differential-cpp-corpus.py --per-directory \
        --exclude cmake/test --exclude Fw/SerializableFile target/fprime
    ;;
syntax)
    # The syntax errors on mutated sources (fixed seed), the syntax tools on
    # the inputs of the reviews, and the lossless syntax tree against the
    # compiler tools
    scripts/fuzz-syntax.py --seed 0 --count 600 reference/fpp/compiler/tools
    # The identifier characters of the lexer are those of the Java runtime
    scripts/java-identifier-part.py --check
    # The sources of scripts/syntax-productions.txt with each token deleted,
    # cut off at each token, and with each token changed: the error
    # selection of every production. The coverage check requires that these
    # inputs run every call of the grammar and tell every commit from its
    # absence; the self-test plants such defects and requires these checks
    # to report them. These are some 41,000 inputs, so the reference here is
    # its native image (built from the jar; the Reference workflow checks
    # that the two print the same): a JVM per input would take hours
    scripts/production-coverage.py
    if ! [ -x target/reference/native/fpp-syntax ]; then
        FPP_GRAALVM_JAVA_HOME=$(scripts/fetch-reference-graalvm.sh)
        export FPP_GRAALVM_JAVA_HOME
        scripts/build-reference-native.sh
    fi
    scripts/check-reference-native.sh
    (
        FPP_REFERENCE_BIN=$PWD/target/reference/native
        export FPP_REFERENCE_BIN
        scripts/fuzz-syntax.py --deletions --allow-reference-crashes --productions
        scripts/fuzz-syntax.py --truncations --allow-reference-crashes --productions
        scripts/fuzz-syntax.py --changes --allow-reference-crashes --productions
        # The errors of the lexer, and which of them the reference reports:
        # in one file, in two included files, and on every character class
        scripts/fuzz-syntax.py --lexer-errors --allow-reference-crashes
        scripts/fuzz-syntax.py --lexer-includes --allow-reference-crashes
        scripts/fuzz-syntax.py --code-points --allow-reference-crashes
        scripts/test-syntax-differential.sh
        # The mutated sources of the fourth review (15,108 files: every
        # token of the reference test sources of the state machines, the
        # topologies, the components and the definitions deleted, doubled,
        # replaced, swapped, or cut off)
        scripts/remove-tree.sh target/syntax-review4-mutations
        mkdir -p target/syntax-review4-mutations
        tar -xJf tests/corpus/syntax-review4-mutations.tar.xz -C target/syntax-review4-mutations
        scripts/differential-syntax.py --allow-reference-crashes fpp-syntax -- target/syntax-review4-mutations
    )
    scripts/differential-syntax.py --allow-reference-crashes fpp-syntax -a -- tests/corpus/syntax-review
    scripts/differential-syntax.py --allow-reference-crashes fpp-to-fpp -- tests/corpus/syntax-review
    cargo test --release -p fpp_lsp_parser --test corpus -- --ignored --nocapture
    ;;
docs)
    # The FPP examples of the user's guide and of the specification of the
    # reference: the guide's own rule (a block passes fpp-check or is marked
    # as an error), then every block against the reference tools
    scripts/differential-docs.py -v
    ;;
supplemental)
    # The expected output of the supplemental tests is what the reference
    # tools generate: regenerate one test in every <shards>, from <shard>
    shard=$2
    shards=$3
    scripts/ci-locales.sh
    find tests/supplemental -mindepth 2 -maxdepth 2 -type d | sort |
        sed 's|^tests/supplemental/||' |
        awk -v shard="$shard" -v shards="$shards" 'NR % shards == shard % shards' |
        xargs python3 scripts/supplemental.py --update > /dev/null
    git status --porcelain tests/supplemental
    test -z "$(git status --porcelain tests/supplemental)"
    ;;
*)
    echo "usage: $0 cli|node-ids|oracles|audit|errors|xml|locales|dict-layout|cpp|jvm|syntax|docs|supplemental <shard> <shards>" >&2
    exit 2
    ;;
esac
