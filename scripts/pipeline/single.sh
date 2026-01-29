#!/bin/bash
set -euo pipefail

# Initialize conda for bash shell
eval "$(conda shell.bash hook)"
conda activate sar_env

BASE_PATH="/Data/gdaga/sarpyx_new/sarpyx" #"/Data_large/marine/PythonProjects/SAR/sarpyx/"
LOGFILE="$BASE_PATH/logs/decoder/full_log_$1.log"

# Validate required argument
if [[ -z "${1:-}" ]]; then
    echo "Error: Missing required argument" >&2
    exit 1
fi

TARGET_ID="$1"

load_zarr_paths() {
    local search_dir="$1"
    [[ -d "$search_dir" ]] || { echo "Directory not found: $search_dir" >&2; exit 1; }
    
    local zarr_files
    zarr_files=$(find "$search_dir" -maxdepth 1 -type d -name '*.zarr')
    [[ -n "$zarr_files" ]] || { echo "No .zarr files found in: $search_dir" >&2; exit 1; }
    
    echo "$zarr_files"
}

#------------- 1. Download
echo "Starting download for: $TARGET_ID"
"$BASE_PATH/scripts/down/single.sh" "$TARGET_ID"


#------------- 2. Decode
echo "Starting decode for: $TARGET_ID"
"$BASE_PATH/scripts/decode/single.sh" "$BASE_PATH/data/1_downloaded/$TARGET_ID"
rm -rf $BASE_PATH/data/1_downloaded/$TARGET_ID # Cleanup Down

# Fix: Use correct path and add error handling
decoded_json_path="$BASE_PATH/data/2_decoded/$TARGET_ID/*.json"
if ls $decoded_json_path 1> /dev/null 2>&1; then
    mkdir -p "$BASE_PATH/data/map/"
    cp $decoded_json_path "$BASE_PATH/data/map/"
else
    echo "Warning: No JSON files found in decoded directory: $decoded_json_path" >&2
fi


#------------- 3. Focus
echo "Starting focus processing for: $TARGET_ID"
decoded_dir="$BASE_PATH/data/2_decoded/$TARGET_ID"
zarr_files=$(load_zarr_paths "$decoded_dir")

# Processing
while IFS= read -r zarr_file; do
    echo "Processing zarr file: $zarr_file"
    zarr_basename=$(basename "$zarr_file")
    "$BASE_PATH/scripts/focus/single.sh" "$zarr_file"
done <<< "$zarr_files"

# Cleanup Decoded:
if [[ -d "$BASE_PATH/data/2_decoded/$TARGET_ID" ]]; then
    rm -rf "$BASE_PATH/data/2_decoded/$TARGET_ID"
    echo "Cleaned up decoded directory for: $TARGET_ID"
else
    echo "Warning: Decoded directory not found for cleanup: $TARGET_ID" >&2
fi

#------------- 4. Upload
echo "Starting upload for: $TARGET_ID"
upload_dir="$BASE_PATH/data/3_parsed/$TARGET_ID"
"$BASE_PATH/scripts/up/single.sh" "$upload_dir"

# Cleanup with error handling
if [[ -d "$upload_dir" ]]; then
    rm -rf "$upload_dir"
    echo "Cleaned up parsed directory for: $TARGET_ID"
else
    echo "Warning: Parsed directory not found for cleanup: $upload_dir" >&2
fi


#------------- 4. Finish
echo "Pipeline completed successfully for: $TARGET_ID"
exit 0