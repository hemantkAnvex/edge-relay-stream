#!/bin/sh
# start.sh (v7: Production Ready - Re-encoding with Auto-Retry)

CONFIG_FILE="/config/streams.conf"
RETRY_DELAY=15

# --- Function to run and perpetually monitor a single stream ---
run_and_monitor_stream() {
    local RTSP_URL=$1
    local RTMP_URL=$2
    local STREAM_NAME=$(echo "$RTMP_URL" | awk -F'/' '{print $NF}')

    echo "[$(date)] [INFO] Starting monitoring for stream: '${STREAM_NAME}'"

    while true; do
        echo "[$(date)] [PROCESS STARTED] Launching ffmpeg for stream '${STREAM_NAME}'..."
        
        # Optimized FFmpeg command with re-encoding to 720p @ 15fps
        ffmpeg \
            -loglevel "error" \
            -fflags nobuffer -flags low_delay \
            -rtsp_transport tcp \
            -i "${RTSP_URL}" \
            -an \
            -vf "scale=-2:720,fps=15" \
            -c:v libx264 -preset veryfast -tune zerolatency -pix_fmt yuv420p -b:v 800k -g 30 \
            -f flv \
            "${RTMP_URL}"

        local EXIT_CODE=$?
        echo "[$(date)] [WARN] ffmpeg for stream '${STREAM_NAME}' has exited with code ${EXIT_CODE}. Retrying in ${RETRY_DELAY} seconds..."
        sleep "${RETRY_DELAY}"
    done
}

# --- Main Script ---
echo "--- Edge Relay Agent Started (v7: Production Ready) ---"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "[FATAL] Configuration file not found at ${CONFIG_FILE}"
    exit 1
fi
echo "[INFO] Configuration file found. Launching all stream monitors..."

# Use a robust loop that avoids subshell issues.
while IFS= read -r line || [ -n "$line" ]; do
    # Skip comments and empty lines
    case "$line" in
        \#* | "") continue ;;
    esac

    # Parse the line, trimming whitespace
    RTSP_URL=$(echo "$line" | cut -d',' -f1 | xargs)
    RTMP_URL=$(echo "$line" | cut -d',' -f2- | xargs)

    if [ -n "$RTSP_URL" ] && [ -n "$RTMP_URL" ]; then
        run_and_monitor_stream "${RTSP_URL}" "${RTMP_URL}" &
    else
        echo "[WARN] Skipping malformed line in config: ${line}"
    fi
done < "${CONFIG_FILE}"

echo "[INFO] All stream monitors have been launched. The agent is now stable."
wait