#!/usr/bin/env bash
set -euo pipefail

#usage() {
#    echo "Usage: $(basename "$0") <input.scad> [output_dir]" >&2
#    exit 1
#}
#
#if [[ $# -lt 1 || $# -gt 2 ]]; then
#    usage
#fi

scad_file="${1:-$(dirname $0)/enclosure.scad}"
output_dir="${2:-$(dirname $0)/stl}"

if [[ ! -f "$scad_file" ]]; then
    echo "Error: SCAD file not found: $scad_file" >&2
    exit 1
fi

if ! command -v openscad >/dev/null 2>&1; then
    echo "Error: 'openscad' is not installed or not in PATH." >&2
    exit 1
fi

mkdir -p "$output_dir"

base_name="$(basename "$scad_file" .scad)"
parts=("base" "lid" "both" "assembled")

for part in "${parts[@]}"; do
    out_file="${output_dir}/${base_name}_${part}.stl"
    echo "Generating ${out_file} (part=\"${part}\")..."
    openscad -o "$out_file" -D "part=\"${part}\"" "$scad_file"
done

echo "Done. All STL files generated in: $output_dir"
