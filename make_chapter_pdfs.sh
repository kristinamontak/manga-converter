#!/usr/bin/env bash
#
# make_chapter_pdfs.sh
# Traverse all sub-folders of the given root (default: .) and
# create a PDF for every chapter directory using ImageMagick.
# Requirements: bash 4+, ImageMagick (`magick` CLI)

set -euo pipefail
shopt -s nullglob

ROOT="${1:-.}"

# Walk every directory under ROOT (depth ≥ 2 so we hit chapters, not the root itself)
find "$ROOT" -type d ! -path "$ROOT" | while IFS= read -r chapter_dir; do
    # Collect images in the chapter directory
    echo "Current directory: $chapter_dir"
    images=( "$chapter_dir"/*.jpg "$chapter_dir"/*.jpeg "$chapter_dir"/*.png "$chapter_dir"/*.webp)

    echo "Images count: ${#images[@]}"

    # Skip directories with no images at all
    if [[ ${#images[@]} -eq 0 ]]; then
        continue
    fi

    # Sort file lists
    IFS=$'\n' sorted_images=( $(printf '%s\n' "${images[@]}" | sort -V) )
    unset IFS

    echo "Sorted images count: ${#sorted_images[@]}"

    ordered=()
    if [[ ${#sorted_images[@]} -gt 0 ]]; then
        ordered+=( "${sorted_images[@]}" )
    fi

    echo "Ordered images count: ${#ordered[@]}"

    # Output PDF name matches the chapter directory (spaces kept)
    chapter_name=$(basename "$chapter_dir")
    out_pdf="$chapter_dir/${chapter_name}.pdf"

    echo "→ Creating $out_pdf"
    magick "${ordered[@]}" -compress jpeg -quality 90 "$out_pdf"
done