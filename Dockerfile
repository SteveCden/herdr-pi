# Use a lightweight Debian ARM64 base image
# Raspberry Pi 4/5 typically runs 64-bit OS, so arm64 is preferred
FROM arm64v8/debian:bookworm-slim

# Install dependencies: curl for the installer, ca-certificates for SSL, 
# and procps/iproute2 for general terminal utilities
RUN apt-get update && apt-get install -y \
    curl \
    ca-certificates \
    procps \
    iproute2 \
    && rm -rf /var/lib/apt/lists/*

# Set the working directory
WORKDIR /home/herdr

# Install herdr-core
# We use the official install script. 
# Note: The installer might try to detect a shell; we ensure it's non-interactive.
RUN curl -fsSL https://releases.herdr.dev/core/install.sh | sh

# Herdr-core uses a socket for communication. 
# If you want to connect from your laptop to the Pi, 
# you might need to expose ports or use SSH.
# For a basic server setup, we just want the process to stay running.

# Create a entrypoint script to handle starting the server
RUN echo '#!/bin/bash\n\
# Start herdr-core server in the background\n\
hc server start\n\
# Keep the container alive by tailing logs or staying in foreground\n\
tail -f /dev/null' > /entrypoint.sh && chmod +x /entrypoint.sh

# Expose any specific ports if herdr-core adds a web interface later
# Currently, it is primarily a CLI/Socket-based tool.
EXPOSE 8080 

ENTRYPOINT ["/entrypoint.sh"]