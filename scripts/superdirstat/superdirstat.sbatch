
#!/bin/bash
#SBATCH --job-name=superdirstat
#SBATCH --partition=short
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=16G
#SBATCH --time=12:00:00
#SBATCH --output=/projects/able/scripts/northeastern-rc-software-modules-able/logs/superdirstat/%x-%j.out
#SBATCH --error=/projects/able/scripts/northeastern-rc-software-modules-able/logs/superdirstat/%x-%j.err

set -euo pipefail

# Repository paths
REPO_DIR="/projects/able/scripts/northeastern-rc-software-modules-able"
SCRIPT="${REPO_DIR}/scripts/superdirstat/superdirstat.py"
LOG_DIR="${REPO_DIR}/logs/superdirstat"

# Directory to scan (defaults to the entire ABLE project)
SCAN_DIR="${1:-/projects/able}"

# Optional configuration via environment variables
MAX_NODES="${MAX_NODES:-1000000000}"
MIN_FILE="${MIN_FILE:-0}"

# Generate a unique report filename
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
SCAN_NAME=$(basename "$(realpath "$SCAN_DIR")")
OUTPUT="${LOG_DIR}/${SCAN_NAME}_${TIMESTAMP}_${SLURM_JOB_ID}.html"

mkdir -p "$LOG_DIR"

# Print job information
echo "========================================"
echo "SuperDirStat filesystem analysis"
echo "========================================"
echo "Job ID:        ${SLURM_JOB_ID}"
echo "Compute node:  $(hostname)"
echo "User:          $(whoami)"
echo "Start time:    $(date)"
echo "Scan path:     ${SCAN_DIR}"
echo "Output file:   ${OUTPUT}"
echo "Maximum nodes: ${MAX_NODES}"
echo "Minimum file:  ${MIN_FILE} bytes"
echo "Python:        $(python3 --version)"
echo "========================================"

# Run SuperDirStat
/usr/bin/time -v python3 -u "$SCRIPT" \
    --one-file-system \
    --max-nodes "$MAX_NODES" \
    --min-file "$MIN_FILE" \
    "$SCAN_DIR" \
    "$OUTPUT"

# Report completion
echo "========================================"
echo "Completed: $(date)"
echo "Report:    ${OUTPUT}"
echo "Size:      $(du -h "$OUTPUT" | cut -f1)"
echo "========================================"
