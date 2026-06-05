FROM node:18-bullseye

# Install dependencies
RUN apt-get update && apt-get install -y curl zstd

# Install Ollama
RUN curl -fsSL https://ollama.com/install.sh | sh

WORKDIR /app

# Copy app
COPY server.js .

# Install Node deps
RUN npm init -y && npm install express @azure/cosmos cors

# Preload model during build
RUN ollama serve & sleep 10 && ollama pull phi

# Expose API port
EXPOSE 3000

# Host of Ollama is 0.0.0.0:11434 to be accessible from outside the container
# Why 0.0.0.0 ? Because by default, Ollama listens on localhost (127.0.0.1), which is not accessible from outside the container. 
# By setting it to 0.0.0.0, it listens on all network interfaces, making it accessible from outside the container.
CMD bash -c "\
  OLLAMA_HOST=0.0.0.0:11434 ollama serve & \
  sleep 15 && \
  node server.js"