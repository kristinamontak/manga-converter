#!/usr/bin/env bash
#
# process_manga.sh
# Check if target directory has .cbz files to unarchive, then run PDF creation.
# Usage: ./process_manga.sh [directory]

set -euo pipefail

# Resolve the directory where this script resides
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
TARGET_DIR="${1:-.}"

if [[ ! -d "$TARGET_DIR" ]]; then
    echo "Error: Directory '$TARGET_DIR' does not exist."
    exit 1
fi

echo "==> Processing Directory: $TARGET_DIR"

# Check for .cbz files using nullglob
shopt -s nullglob
cbz_files=( "$TARGET_DIR"/*.cbz )

if [[ ${#cbz_files[@]} -gt 0 ]]; then
    echo "Found ${#cbz_files[@]} .cbz file(s). Starting extraction..."
    "$SCRIPT_DIR/unarchive_cbz.sh" "$TARGET_DIR"
else
    echo "No .cbz files found. Skipping extraction step."
fi

echo "==> Starting PDF generation..."
"$SCRIPT_DIR/make_chapter_pdfs.sh" "$TARGET_DIR"

echo "==> All done!"
