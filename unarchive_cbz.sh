#!/usr/bin/env bash
#
# unarchive_cbz.sh
# Unzips all .cbz files in the specified directory (default: .) into folders named after the files.
# Handles nested folders automatically to prevent double directory structure.
# Requirements: ditto (macOS) or unzip

set -euo pipefail
# Enable nullglob so patterns with no matches expand to empty string
# Enable dotglob so * matches hidden files (important for counting correctly)
shopt -s nullglob dotglob

ROOT="${1:-.}"

for cbz in "$ROOT"/*.cbz; do
    # Get the directory and filename parts
    dir_name=$(dirname "$cbz")
    base_name=$(basename "$cbz")
    folder_name="${base_name%.cbz}"
    target_folder="$dir_name/$folder_name"
    
    # Check if target directory exists and is not empty
    if [[ -d "$target_folder" ]]; then
        existing_items=( "$target_folder"/* )
        if [[ ${#existing_items[@]} -gt 0 ]]; then
            echo "→ Skipping: $cbz (Target already exists and is not empty)"
            continue
        fi
    fi

    echo "→ Extracting: $cbz"
    
    # Create a temporary directory for extraction
    temp_dir=$(mktemp -d)
    
    # Extract to temp dir
    if command -v ditto >/dev/null 2>&1; then
        ditto -x -k "$cbz" "$temp_dir"
    else
        unzip -q "$cbz" -d "$temp_dir"
    fi
    
    # Inspect the extracted content to decide how to move it
    items=( "$temp_dir"/* )
    
    # Prepare target directory
    mkdir -p "$target_folder"
    
    # Logic to flatten single top-level directory
    # If there is exactly ONE item and it is a DIRECTORY, we assume it's a wrapper folder.
    if [[ ${#items[@]} -eq 1 && -d "${items[0]}" ]]; then
        echo "   (Flattening nested directory structure)"
        # Move the content of that internal folder to the target
        ditto "${items[0]}" "$target_folder"
    else
        # It's a flat archive (files in root) or has multiple folders.
        # Move everything from temp_dir to target.
        ditto "$temp_dir" "$target_folder"
    fi
    
    # Cleanup temporary directory
    rm -rf "$temp_dir"
done

echo "Done! You can now run ./make_chapter_pdfs.sh \"$ROOT\""