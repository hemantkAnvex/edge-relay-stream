# Edge Relay Agent Deployment Guide

Follow these simple steps to start streaming your cameras to the central server.

### Step 1: Install Docker

If you haven't already, please install Docker on this machine. Follow the official instructions for your operating system: [https://docs.docker.com/engine/install/](https://docs.docker.com/engine/install/)

### Step 2: Configure Your Streams

Open the `streams.conf` file in this directory with a text editor.

-   Replace the example lines with the actual RTSP URLs for your cameras.
-   For the RTMP URL, use the endpoint address and unique stream keys provided to you by the service administrator.
-   Save the file.

### Step 3: Run the Agent

Open a terminal or command prompt on this machine. Navigate to this directory (`client-deployment-example`).

Copy and paste the following command, then press Enter. This will download the agent, start it in the background, and configure it to restart automatically if the system reboots.

```bash
docker run -d --restart always \
  -v "$(pwd)/streams.conf":/config/streams.conf:ro \
  your-username/edge-relay:latest