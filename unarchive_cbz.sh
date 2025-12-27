#!/usr/bin/env bash
#
# unarchive_cbz.sh
# Unzips all .cbz files in the current directory into folders named after the files.
# Requirements: unzip

set -euo pipefail
shopt -s nullglob

ROOT="${1:-.}"

for cbz in "$ROOT"/*.cbz; do
    # Get the directory and filename parts
    dir_name=$(dirname "$cbz")
    base_name=$(basename "$cbz")
    folder_name="${base_name%.cbz}"
    target_folder="$dir_name/$folder_name"
    
    echo "→ Extracting: $cbz"
    
    # Create directory and unzip into it
    mkdir -p "$target_folder"
    if command -v ditto >/dev/null 2>&1; then
        ditto -x -k "$cbz" "$target_folder"
    else
        unzip -q "$cbz" -d "$target_folder"
    fi
done

echo "Done! You can now run ./make_chapter_pdfs.sh \"$ROOT\""
