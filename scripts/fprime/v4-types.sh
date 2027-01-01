#!/bin/bash
# ----------------------------------------------------------------------
# Compile the C++ of vector and range types with the headers of nasa/fprime,
# and run a small program on the types. The reference has no C++ that
# compiles for either (docs/V4.md), so no comparison with it shows that
# ours does.
#
# usage: scripts/fprime/v4-types.sh <checkout of nasa/fprime> [<bin>]
#
# <checkout> is what scripts/fprime/checkout.sh makes, <bin> has fpp-to-cpp
# (default: target/release). CXX names the compiler (default: g++).
# ----------------------------------------------------------------------
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
fprime=$(cd "$1" && pwd)
bin=$(cd "${2:-$here/../../target/release}" && pwd)
work=$(mktemp -d)
trap 'cd /; "$here"/../remove-tree.sh "$work"' EXIT
cp "$here"/v4-types/* "$work"
cd "$work"

prefixes=$work,$fprime/default,$fprime/cmake/platform/unix,$fprime
find "$fprime/default/config" "$fprime/cmake/platform/unix" "$fprime/Fw" \
  -name '*.fpp' -not -path '*/test/*' | sort > models
# generate <directory> <model>: with every other model as an import
generate() {
  mkdir -p "$1"
  "$bin/fpp-to-cpp" -d "$1" -p "$prefixes" -i "$(grep -vxF "$2" models | paste -sd, -)" "$2"
}
# The constants of all models of the configuration are in one file
mapfile -t config < <(grep '/default/config/' models)
mkdir -p gen/config
"$bin/fpp-to-cpp" -d gen/config -p "$prefixes" \
  -i "$(grep -v '/default/config/' models | paste -sd, -)" "${config[@]}"
while read -r model
do
  case $model in
    */default/config/*) ;;
    */cmake/platform/*) generate gen/Platform "$model" ;;
    *) generate "gen/$(dirname "${model#"$fprime"/}")" "$model" ;;
  esac
done < models
generate gen/model "$work/model.fpp"

# What the build system of F Prime chooses: here the stubs of the Os layer
cp "$fprime"/Os/Stub/selection/*.hpp gen/config

compile() {
  "${CXX:-g++}" -std=c++14 -DBUILD_UT -DTGT_OS_TYPE_LINUX -DASSERT_FILE_ID=1 \
    -Wall -Wextra -Wno-unused-parameter -Wconversion -Wsign-compare -Werror \
    -Igen/model -Igen -I"$fprime/default" -I"$fprime/default/config" -Igen/config -Igen/Platform \
    -I"$fprime/cmake/platform/unix/Platform" -I"$fprime/cmake/platform/unix" -I"$fprime" -I. \
    -c "$1" -o "$2"
}
export -f compile
export fprime

mkdir objects
{
  for source in gen/model/*.cpp main.cpp
  do
    echo "$source objects/$(basename "$source" .cpp).o"
  done
  # What the program links: no component and no port
  for source in gen/config/*.cpp \
    "$fprime"/Fw/Types/{Assert,ConstStringBase,SerialBuffer,Serializable,StringBase,StringUtils,snprintf_format,fputs_assert_hook}.cpp \
    gen/Fw/*/*EnumAc.cpp
  do
    echo "$source objects/fw-$(basename "$source" .cpp).o"
  done
} > job-list
# shellcheck disable=SC2016
xargs -P "$(getconf _NPROCESSORS_ONLN)" -L1 bash -c 'compile "$0" "$1"' < job-list

count=$(find gen/model -name '*.cpp' | wc -l)
find objects -name '*.o' -not -name '*ComponentAc.o' -not -name '*PortAc.o' > linked
# shellcheck disable=SC2046
"${CXX:-g++}" $(cat linked) -o program
./program
echo "$count generated files compile, and the program passes"
