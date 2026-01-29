#!/bin/bash
# clear
# source /Data_large/marine/PythonProjects/SAR/sarpyx/.venv/bin/activate
eval "$(conda shell.bash hook)"
conda activate sar_env
BASE_DIR="/Data/gdaga/sarpyx_new/sarpyx"
SCRIPT="$BASE_DIR/pyscripts/decode_single.py"
LOGFILE="$BASE_DIR/logs/decode.log"
OUTPUT_DIR="$BASE_DIR/data/2_decoded"
set -euo pipefail

# Add BASE_DIR to PYTHONPATH so sarpyx modules can be imported
export PYTHONPATH="$BASE_DIR:${PYTHONPATH:-}"

input_file="$1"
filename="$(basename "$input_file")"

echo "[$(date)] Starting decode" | tee -a "$LOGFILE"
python "$SCRIPT" --input $1 --output "$OUTPUT_DIR/$filename"  
# >> "$LOGFILE" 2>&1
# EXIT_CODE=$?
# echo "[$(date)] Finished with exit code $EXIT_CODE" | tee -a "$LOGFILE"
