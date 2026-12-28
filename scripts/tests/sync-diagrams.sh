#!/usr/bin/env bash
set -euo pipefail

script_dir=$(dirname "$(readlink -f "$0")")
work=$(mktemp -d "${TMPDIR:-/tmp}/sync-diagrams-test.XXXXXX")
trap 'rm -rf -- "$work"' EXIT

report="$work/report"
source_dir="$work/notopia/docs/src/public/diagrams"
target="$report/src/assets/sync-diagrams"
mkdir -p "$report/scripts" "$source_dir" "$target"
cp "$script_dir/../sync-diagrams.sh" "$report/scripts/sync-diagrams.sh"

hash=0123456789abcdef0123456789abcdef
svg='<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"></svg>'
printf '%s\n' "$svg" >"$source_dir/d2-used-$hash.svg"
printf '%s\n' "$svg" >"$source_dir/d2-unused-$hash.svg"
printf '%s\n' "$svg" >"$target/old.svg"
printf 'keep\n' >"$target/notes.txt"
cat >"$report/src/main.typ" <<'EOF'
#image("assets/sync-diagrams/used.svg")
// #image("assets/sync-diagrams/unused.svg")
EOF
printf '#image("assets/sync-diagrams/unused.svg")\n' >"$report/src/not-included.typ"

"$report/scripts/sync-diagrams.sh" >/dev/null
cmp "$source_dir/d2-used-$hash.svg" "$target/used.svg"
[[ ! -e "$target/old.svg" && ! -e "$target/unused.svg" ]]
[[ $(cat "$target/notes.txt") == keep ]]

mv "$source_dir/d2-used-$hash.svg" "$work/used.svg"
if "$report/scripts/sync-diagrams.sh" >"$work/output" 2>&1; then
	echo "Expected missing source to fail" >&2
	exit 1
fi
grep -q 'referenced diagram is missing from source: used.svg' "$work/output"
cmp "$work/used.svg" "$target/used.svg"
mv "$work/used.svg" "$source_dir/d2-used-$hash.svg"

cp "$source_dir/d2-used-$hash.svg" "$source_dir/plantuml-used-$hash.svg"
if "$report/scripts/sync-diagrams.sh" >"$work/output" 2>&1; then
	echo "Expected normalized-name collision to fail" >&2
	exit 1
fi
grep -q 'name collision' "$work/output"
cmp "$source_dir/d2-used-$hash.svg" "$target/used.svg"
rm "$source_dir/plantuml-used-$hash.svg"

printf 'Không có hình.\n' >"$report/src/main.typ"
if "$report/scripts/sync-diagrams.sh" >"$work/output" 2>&1; then
	echo "Expected no referenced diagrams to fail" >&2
	exit 1
fi
grep -q 'no sync-diagrams images used' "$work/output"
cmp "$source_dir/d2-used-$hash.svg" "$target/used.svg"

echo "All sync-diagrams tests passed."
