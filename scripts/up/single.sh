#!/bin/bash
# This script uploads the dataset to Hugging Face using the CLI.
# Ensure you have the Hugging Face CLI installed and authenticated
# source /Data_large/marine/PythonProjects/SAR/sarpyx/.venv/bin/activate

eval "$(conda shell.bash hook)"
conda activate sar_env
set -euo pipefail  # Exit on error, undefined vars, pipe failures

# Usage: ./single.sh <folder> [user] [dataset] [base_log_dir]
# Arguments:
#   folder       - Dataset folder to upload (required)
#   user         - Hugging Face username (default: dagus01)
#   dataset      - Dataset name (default: pt4)
#   base_log_dir - Base directory for logs (default: /Data/gdaga/sarpyx_new/sarpyx)

FOLDER="${1:-}"
# Assert that the folder argument is provided
if [[ -z "$FOLDER" ]]; then
    echo "[ERROR] No dataset folder specified."
    echo "Usage: $0 <folder> [user] [dataset] [base_log_dir]"
    exit 1
fi

USER="${2:-LuigiQuartulli}"
DATASET="${3:-PT5}"
BASE_LOG_DIR="${4:-/Data/gdaga/sarpyx_new/sarpyx}"
LOG_DIR="$BASE_LOG_DIR/logs/up"
LOG_FILE="$LOG_DIR/upload_$(date '+%Y%m%d_%H%M%S').log"

# Create logs directory if it doesn't exist
mkdir -p "$LOG_DIR"

# Function to print timestamped messages
log() {
    local message="[$(date '+%Y-%m-%d %H:%M:%S')] $1"
    echo "$message"
    echo "$message" >> "$LOG_FILE"
}

# Function to check prerequisites
check_prerequisites() {
    log "🔍 Checking prerequisites..."
    
    # Check if huggingface-cli is installed
    if ! command -v huggingface-cli &> /dev/null; then
        log "❌ huggingface-cli not found. Please install it first: pip install huggingface_hub[cli]"
        exit 1
    fi
    
    # Check if user is authenticated
    if ! huggingface-cli whoami &> /dev/null; then
        log "❌ Not authenticated with Hugging Face. Please run: hf login"
        exit 1
    fi
    
    # Check if folder exists and is not empty
    if [[ ! -d "$FOLDER" ]]; then
        log "❌ Dataset folder does not exist: $FOLDER"
        exit 1
    fi
    
    if [[ -z "$(ls -A "$FOLDER" 2>/dev/null)" ]]; then
        log "❌ Dataset folder is empty: $FOLDER"
        exit 1
    fi
    
    log "✅ All prerequisites met"
}

# Function to get folder size
get_folder_size() {
    du -sh "$FOLDER" 2>/dev/null | cut -f1 || echo "unknown"
}

log "🚀 Starting dataset upload to Hugging Face..."
log "📂 Dataset folder: $FOLDER"
log "👤 User: $USER"
log "📊 Dataset: $DATASET"
log "📏 Folder size: $(get_folder_size)"
log "📝 Log file: $LOG_FILE"

check_prerequisites

log "⬆️  Starting upload..."
if hf upload-large-folder "$USER/$DATASET" "$FOLDER" --repo-type=dataset --num-workers 16 --no-bars; then
    log "✅ Upload completed successfully!"
    log "🌐 Dataset available at: https://huggingface.co/datasets/$USER/$DATASET"
else
    log "❌ Upload failed. Please check the error messages above."
    exit 1
fi