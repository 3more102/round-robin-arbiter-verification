#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
sed "s/holding <= 1'b1;/holding <= 1'b0;/" rtl/rr_arbiter.sv > "$d/no-hold.sv"
sed "s/IDX_BITS'(chosen + 1)/IDX_BITS'(chosen)/" rtl/rr_arbiter.sv > "$d/no-advance.sv"
for case in no-hold no-advance; do
    if make test RTL="$d/$case.sv" PORTS=3 SEEDS=11 >"$d/$case.log" 2>&1; then
        echo "Mutation unexpectedly passed: $case" >&2
        exit 1
    fi
    grep 'FATAL:.*expected=' "$d/$case.log"
done
