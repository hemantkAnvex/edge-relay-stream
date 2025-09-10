# 📡 Edge Relay Multi-Stream Agent

## 📖 Overview
This project provides a lightweight, **Docker-based agent** designed to:
- Pull multiple **RTSP video streams** from a local network  
- Relay them efficiently to a central **RTMP server** for processing  

⚡ It uses **FFmpeg** to **remux streams without transcoding**, making it suitable for **low-power edge devices**.  

---

## 🏛️ Project Architecture
The project is divided into two components:

- **`edge-relay-agent/`** → Source code (Dockerfile, start.sh) for building the agent image  
- **`deployment/`** → Host directory for placing `streams.conf` (stream configuration)  

---

## 🛠️ Build the Docker Image (Developers)
If you want to build or modify the image:  

```bash
# Navigate to the agent directory
cd edge-relay-agent

# Build the Docker image (replace 'your-username' with Docker Hub or private registry path)
docker build -t your-username/edge-relay:latest .

# (Optional) Push the image to a registry
docker push your-username/edge-relay:latest
```

---

## 🚀 Deploy the Agent

### Step 1: Prepare Configuration
1. Create a `deployment` directory on your machine:  
   - Windows: `C:\edge-relay\deployment`  
   - Linux/macOS: `/home/user/edge-relay/deployment`  

2. Inside, create a `streams.conf` file  

3. Add camera URLs, one per line in the format:  
   ```
   RTSP_URL,RTMP_URL
   ```

---

### Step 2: Run the Container

#### For Linux & macOS
```bash
docker run -d --restart always   -v "$(pwd)/streams.conf":/config/streams.conf:ro   --name edge-relay-instance   your-username/edge-relay:latest
```

#### For Windows (Command Prompt)
```dos
docker run -d --restart always -v "%cd%\streams.conf":/config/streams.conf:ro --name edge-relay-instance your-username/edge-relay:latest
```

#### For Windows (PowerShell)
```powershell
docker run -d --restart always -v "${pwd}\streams.conf":/config/streams.conf:ro --name edge-relay-instance your-username/edge-relay:latest
```

---

### Step 3: Manage the Container

#### Check logs
```bash
docker logs edge-relay-instance -f
```

#### Stop container
```bash
docker stop edge-relay-instance
```

#### Start container
```bash
docker start edge-relay-instance
```

#### Remove container
```bash
docker stop edge-relay-instance
docker rm edge-relay-instance
```

---
