# 1. Base image
FROM node:20-bookworm-slim

# 2. Install system dependencies
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    ffmpeg \
    curl \
    && rm -rf /var/lib/apt/lists/*

# 3. Install yt-dlp
RUN curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o /usr/local/bin/yt-dlp \
    && chmod a+rx /usr/local/bin/yt-dlp

# 4. Set working directory
WORKDIR /app

# 5. Copy everything
COPY . .

# 6. EMERGENCY DIAGNOSTIC - PROVE FOLDER EXISTENCE
# This will fail the build with a custom message if folders are missing
RUN echo "--- CHECKING FILES ---" && \
    ls -la && \
    if [ ! -d "client" ]; then echo "!!! CRITICAL ERROR: FOLDER 'client' NOT FOUND IN GITHUB REPO !!!"; exit 1; fi && \
    if [ ! -d "server" ]; then echo "!!! CRITICAL ERROR: FOLDER 'server' NOT FOUND IN GITHUB REPO !!!"; exit 1; fi

# 7. Install dependencies using relative paths (avoiding workspace issues)
RUN npm install && \
    npm install --prefix client && \
    npm install --prefix server

# 8. Build the client
RUN npm run build --prefix client

# 9. Expose port and set production variables
EXPOSE 5000
ENV PORT=5000
ENV NODE_ENV=production

# 10. Start the server
CMD ["node", "server/server.js"]
