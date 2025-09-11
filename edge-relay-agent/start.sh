#!/bin/sh
# start.sh (v9: Fast Startup with Auto-Retry)

CONFIG_FILE="/config/streams.conf"
RETRY_DELAY=15
RELAY_MODE="${RELAY_MODE:-copy}"

# --- Function to run and perpetually monitor a single stream ---
run_and_monitor_stream() {
    local RTSP_URL=$1
    local RTMP_URL=$2
    local STREAM_NAME=$(echo "$RTMP_URL" | awk -F'/' '{print $NF}')

    echo "[$(date)] [INFO] Starting monitoring for stream: '${STREAM_NAME}'"

    while true; do
        if [ "$RELAY_MODE" = "recode" ]; then
            # --- CPU-INTENSIVE RE-ENCODE MODE ---
            echo "[$(date)] [PROCESS STARTED] Launching ffmpeg in RECODE mode for stream '${STREAM_NAME}'..."
            ffmpeg \
                -loglevel "error" \
                -fflags nobuffer -flags low_delay \
                -analyzeduration 500000 -probesize 500000 \
                -rtsp_transport tcp \
                -i "${RTSP_URL}" \
                -an \
                -vf "scale=-2:720,fps=15" \
                -c:v libx264 -preset veryfast -tune zerolatency -pix_fmt yuv420p -b:v 800k -g 30 \
                -f flv \
                "${RTMP_URL}"
        else
            # --- EFFICIENT PASSTHROUGH MODE ---
            echo "[$(date)] [PROCESS STARTED] Launching ffmpeg in PASSTHROUGH (-c copy) mode for stream '${STREAM_NAME}'..."
            ffmpeg \
                -loglevel "error" \
                -fflags nobuffer -flags low_delay \
                -analyzeduration 500000 -probesize 500000 \
                -rtsp_transport tcp \
                -i "${RTSP_URL}" \
                -c copy \
                -f flv \
                "${RTMP_URL}"
        fi

        local EXIT_CODE=$?
        echo "[$(date)] [WARN] ffmpeg for stream '${STREAM_NAME}' has exited with code ${EXIT_CODE}. Retrying in ${RETRY_DELAY} seconds..."
        sleep "${RETRY_DELAY}"
    done
}

# --- Main Script ---
echo "--- Edge Relay Agent Started (v9: Fast Startup) ---"
echo "RELAY_MODE is set to: ${RELAY_MODE}"
# ... (The rest of the robust parsing script remains the same)
if [ ! -f "$CONFIG_FILE" ]; then echo "[FATAL] Config file not found"; exit 1; fi
while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in \#* | "") continue ;; esac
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