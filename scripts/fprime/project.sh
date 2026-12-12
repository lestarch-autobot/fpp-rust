#!/bin/bash
# ----------------------------------------------------------------------
# Make an F Prime project outside the F Prime repository, the layout that a
# user of F Prime has: a directory with its own copy of F Prime in
# lib/fprime, the Ref deployment, and a CMakeLists.txt that does not turn
# on the validation flags of F Prime (-Wshadow -Werror).
#
# usage: scripts/fprime/project.sh <fprime-checkout> <project-dir>
#
# The copy of F Prime is the commit that is checked out, without the changes
# of the work tree: so without patches/cmd-dispatcher-opcode.patch, which
# such a project does not need (docs/FPRIME.md). Build it with
# `build.sh <fprime-checkout> <output-dir> project`, which calls this script
# with a directory whose name has a space and non-ASCII letters.
# ----------------------------------------------------------------------
set -euo pipefail

fprime=$(cd "$1" && pwd)
project=$2
remove=$(cd "$(dirname "$0")/.." && pwd)/remove-tree.sh
# Only a project that this script made is replaced: it has the marker
made=.made-by-fpp-rust-project
"$remove" --marker "$made" "$project"
mkdir -p "$project/lib/fprime"
project=$(cd "$project" && pwd)
: > "$project/$made"

git -C "$fprime" archive HEAD | tar -x -C "$project/lib/fprime"
cp -R "$project/lib/fprime/TestDeploymentsProject/Ref" "$project/Ref"
"$remove" --below "$project" "$project/lib/fprime/TestDeploymentsProject" "$project/lib/fprime/FppTestProject"

cat > "$project/settings.ini" <<'EOF'
[fprime]
framework_path: lib/fprime
project_root: .
default_cmake_options: FPRIME_ENABLE_FRAMEWORK_UTS=OFF
    FPRIME_ENABLE_AUTOCODER_UTS=OFF
EOF

# The CMakeLists.txt of a project made by fprime-bootstrap: F Prime is
# included as a library, so neither its CMakeLists.txt nor that of
# TestDeploymentsProject (both call fprime_add_validation_flags) is used.
cat > "$project/CMakeLists.txt" <<'EOF'
cmake_policy(SET CMP0048 NEW)
cmake_minimum_required(VERSION 3.28)
project(Ref VERSION 1.0.0 LANGUAGES C CXX)

include("${CMAKE_CURRENT_LIST_DIR}/lib/fprime/cmake/FPrime.cmake")
fprime_setup_included_code()
add_fprime_subdirectory("${CMAKE_CURRENT_LIST_DIR}/Ref/")
EOF
