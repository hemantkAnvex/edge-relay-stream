# Dockerfile

# Use a small, efficient base image
FROM alpine:latest

# Install ffmpeg using the Alpine package manager
RUN apk update && apk add --no-cache ffmpeg

# Copy the startup script into the container
COPY start.sh /start.sh

# Make the script executable
RUN chmod +x /start.sh

# Set the script as the entrypoint. The container will run this script when it starts.
ENTRYPOINT ["/start.sh"]