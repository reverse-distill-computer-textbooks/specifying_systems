#!/bin/sh
set -eu
if [ "$#" -ne 1 ]; then
    echo "Usage: sh models/check.sh /path/to/tla2tools.jar" >&2
    exit 2
fi
case "$1" in
    /*) jar=$1 ;;
    *) jar=$PWD/$1 ;;
esac
test -f "$jar"
output=$(mktemp -d)
trap 'rm -rf -- "$output"' EXIT
cd "$(dirname "$0")"
check() {
    config=$1
    expected=$2
    diagnostic=$3
    result=0
    java -XX:+UseParallelGC -cp "$jar" tlc2.TLC -workers 1 -metadir "$output/$config" \
        -config "$config.cfg" Depot.tla >"$output/$config.log" 2>&1 || result=$?
    if [ "$result" != "$expected" ] || ! grep -Fq "$diagnostic" "$output/$config.log"; then
        cat "$output/$config.log" >&2
        return 1
    fi
    echo "$config: $diagnostic"
}
check Fair 0 "No error has been found"
grep -Fq "16 distinct states found" "$output/Fair.log"
check NoFair 13 "Temporal properties were violated"
grep -Fq "Stuttering" "$output/NoFair.log"
check BadCapacity 12 "Invariant Bounds is violated"
