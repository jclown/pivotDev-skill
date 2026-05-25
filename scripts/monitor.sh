#!/bin/bash
# Monitor and retry script for prd-runner
# Usage: ./monitor.sh <frontend_log_file> <backend_log_file> <pivotdev_dir>
# Continuously monitors the log files and retries on failure

FRONTEND_LOG="$1"
BACKEND_LOG="$2"
PIVOTDEV_DIR="$3"

retry_and_wait() {
    local log_file="$1"
    local name="$2"
    local retry_log="${PIVOTDEV_DIR}/logs/retry_${name}.log"
    local retries=0

    while true; do
        sleep 5

        # Check if log file contains error indicators
        if grep -qiE "error|fail|exception|crash" "$log_file" 2>/dev/null; then
            # Check if this is a new error (not already logged)
            local last_error_line
            last_error_line=$(grep -inE "error|fail|exception|crash" "$log_file" | tail -1)

            if ! grep -qF "$last_error_line" "$retry_log" 2>/dev/null; then
                retries=$((retries + 1))
                echo "[$(date)] $name failed (attempt $retries): $last_error_line" >> "$retry_log"
                echo "[$(date)] Restarting $name..." >> "$retry_log"
                # Signal the orchestrator to restart
                echo "RETRY:$name" > "${PIVOTDEV_DIR}/logs/retry_signal_${name}"
            fi
        fi

        # Check for completion signal
        if [ -f "${PIVOTDEV_DIR}/logs/done_${name}" ]; then
            echo "[$(date)] $name completed" >> "$retry_log"
            return 0
        fi
    done
}

# Start monitoring both tasks
retry_and_wait "$FRONTEND_LOG" "frontend" &
FRONTEND_MON=$!

retry_and_wait "$BACKEND_LOG" "backend" &
BACKEND_MON=$!

# Wait for both monitors
wait $FRONTEND_MON
wait $BACKEND_MON

echo "[$(date)] Monitoring complete" >> "${PIVOTDEV_DIR}/logs/monitor.log"
