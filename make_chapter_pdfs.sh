#!/usr/bin/env bash
#
# make_chapter_pdfs.sh
# Traverse all sub-folders of the given root (default: .) and
# create a PDF for every chapter directory using ImageMagick.
# Resulting PDFs are saved to OUTPUT_DIR (default: $ROOT/pdfs).
# Requirements: bash 4+, ImageMagick (`magick` CLI)

set -euo pipefail
shopt -s nullglob

ROOT="${1:-.}"
OUTPUT_DIR="${2:-$ROOT/pdfs}"
JOBS="${3:-4}"

# Create output directory
mkdir -p "$OUTPUT_DIR"
echo "==> Saving PDFs to: $OUTPUT_DIR"
echo "==> Parallel jobs: $JOBS"

echo "==> Scanning for chapters in: $ROOT"
# Find all subdirectories (excluding root itself)
mapfile -t all_dirs < <(find "$ROOT" -type d ! -path "$ROOT" | sort)

chapters=()
for d in "${all_dirs[@]}"; do
    # Check if directory contains supported images
    imgs=( "$d"/*.jpg "$d"/*.jpeg "$d"/*.png "$d"/*.webp )
    if [[ ${#imgs[@]} -gt 0 ]]; then
        chapters+=("$d")
    fi
done

total_chapters=${#chapters[@]}

if [[ $total_chapters -eq 0 ]]; then
    echo "No chapters found containing images."
    exit 0
fi

echo "==> Found $total_chapters chapters to process."

for (( i=0; i<total_chapters; i++ )); do
    chapter_dir="${chapters[$i]}"
    current=$((i + 1))

    # Run processing in background
    (
        # Collect and sort images (re-evaluated inside subshell for safety)
        images=( "$chapter_dir"/*.jpg "$chapter_dir"/*.jpeg "$chapter_dir"/*.png "$chapter_dir"/*.webp )
        mapfile -t sorted_images < <(printf '%s\n' "${images[@]}" | sort -V)

        # Output PDF name matches the chapter directory
        chapter_name=$(basename "$chapter_dir")
        out_pdf="$OUTPUT_DIR/${chapter_name}.pdf"

        echo "[$current/$total_chapters] → Creating $out_pdf (${#sorted_images[@]} images)"
        magick "${sorted_images[@]}" -compress jpeg -quality 90 "$out_pdf"
    ) &

    # Limit the number of background jobs
    if [[ $(jobs -r -p | wc -l) -ge $JOBS ]]; then
        wait -n
    fi
done

# Wait for any remaining jobs to finish
wait
echo "==> Finished processing $total_chapters chapters."
echo "==> Results are available in: $OUTPUT_DIR"
