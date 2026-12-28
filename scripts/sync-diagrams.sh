#!/bin/bash

set -euo pipefail

SCRIPT_DIR=$(dirname "$(readlink -f "$0")")
SOURCE_DIR="${SCRIPT_DIR}/../../notopia/docs/src/public/diagrams"
TARGET_DIR="${SCRIPT_DIR}/../src/assets/sync-diagrams"
REPORT_DIR="${SCRIPT_DIR}/../src"

if [[ ! -d "$SOURCE_DIR" ]]; then
	echo "Error: source directory not found: $SOURCE_DIR" >&2
	exit 1
fi

shopt -s nullglob
sources=("$SOURCE_DIR"/*.svg)
if ((${#sources[@]} == 0)); then
	echo "Error: no SVG files found in $SOURCE_DIR" >&2
	exit 1
fi

declare -A seen_names=()
names=()
selected_sources=()

for file in "${sources[@]}"; do
	if [[ ! -f "$file" ]]; then
		echo "Error: source is not a regular file: $file" >&2
		exit 1
	fi

	src_name=$(basename "$file")

	# Remove the first word (d2 or plantuml) and the dash
	# Then remove the hash and the dash before it
	# d2-architecture-diagram-df3208fc3327cf9cf1f49877af40f47a.svg -> architecture-diagram.svg
	# plantuml-class-diagram-note-d82ce413f7d221d63afffc90487dccd4.svg -> class-diagram-note.svg
	temp="${src_name#*-}"
	if [[ "$temp" =~ ^(.+)-[a-f0-9]{32}\.svg$ ]]; then
		new_name="${BASH_REMATCH[1]}.svg"
	else
		new_name="$temp"
	fi

	if [[ -n "${seen_names[$new_name]:-}" ]]; then
		echo "Error: name collision after normalization: $src_name and ${seen_names[$new_name]} -> $new_name" >&2
		exit 1
	fi

	seen_names[$new_name]=$src_name
done

work_dir=$(mktemp -d "${TMPDIR:-/tmp}/sync-diagrams.XXXXXX")
staging_dir=""
trap 'rm -rf -- "$work_dir"; [[ -z "$staging_dir" ]] || rm -rf -- "$staging_dir"' EXIT

cp -a -- "$REPORT_DIR" "$work_dir/src"
mkdir -p "$work_dir/src/assets/sync-diagrams"
for name in "${!seen_names[@]}"; do
	cp -- "$SOURCE_DIR/${seen_names[$name]}" "$work_dir/src/assets/sync-diagrams/$name"
done

if ! image_sources=$(typst eval 'query(image).map(it => it.source)' --in "$work_dir/src/main.typ"); then
	echo "Error: cannot determine the diagrams used by the report" >&2
	exit 1
fi
references=$(jq -r '[.[] | select(type == "string" and test("(^|/)sync-diagrams/[^/]+\\.svg$")) | split("/") | last] | unique[]' <<<"$image_sources")
if [[ -z "$references" ]]; then
	echo "Error: no sync-diagrams images used by the report" >&2
	exit 1
fi

while IFS= read -r name; do
	if [[ -z "${seen_names[$name]:-}" ]]; then
		echo "Error: referenced diagram is missing from source: $name" >&2
		exit 1
	fi
	names+=("$name")
	selected_sources+=("$SOURCE_DIR/${seen_names[$name]}")
done <<<"$references"

parent_dir=$(dirname "$TARGET_DIR")
mkdir -p "$parent_dir"
staging_dir=$(mktemp -d "${TARGET_DIR}.tmp.XXXXXX")

if [[ -d "$TARGET_DIR" ]]; then
	cp -a -- "$TARGET_DIR/." "$staging_dir/"
	rm -f -- "$staging_dir"/*.svg
fi

for i in "${!selected_sources[@]}"; do
	cp -- "${selected_sources[$i]}" "$staging_dir/${names[$i]}"
done

backup_dir=""
if [[ -e "$TARGET_DIR" ]]; then
	backup_dir=$(mktemp -d "${TARGET_DIR}.bak.XXXXXX")
	rmdir "$backup_dir"
	mv -- "$TARGET_DIR" "$backup_dir"
fi

if ! mv -- "$staging_dir" "$TARGET_DIR"; then
	if [[ -n "$backup_dir" ]]; then
		mv -- "$backup_dir" "$TARGET_DIR"
	fi
	echo "Error: failed to replace target directory: $TARGET_DIR" >&2
	exit 1
fi

if [[ -n "$backup_dir" ]]; then
	rm -rf "$backup_dir"
fi

for i in "${!selected_sources[@]}"; do
	echo "Copied: $(basename "${selected_sources[$i]}") -> ${names[$i]}"
done

echo "Sync complete. Files copied to $TARGET_DIR"
