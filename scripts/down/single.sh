#!/bin/bash
# =======================================================================================

# source /Data_large/marine/PythonProjects/SAR/sarpyx/.venv/bin/activate
# STEP1: Download product
echo "================ Downloading: $1 ====================="
eval "$(conda shell.bash hook)"
conda activate sar_env
BASE_DIR="/Data/gdaga/sarpyx_new/sarpyx"
CONFIG_FILE="/Data/gdaga/.s5cfg"
SCRIPT="$BASE_DIR/pyscripts/down.py"
PRD_PATH="$BASE_DIR/data/1_downloaded"

python "$SCRIPT" --filename "$1" --output_dir $PRD_PATH --config_file $CONFIG_FILE

EXIT_CODE=$?
echo "================ Completed: $1 ====================="
echo ""
echo ""
echo "----------------- EXIT CODE: $EXIT_CODE -----------------"
# =======================================================================================