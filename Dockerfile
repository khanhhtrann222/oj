# Use Docker-in-Docker image so we can run docker-compose inside the container
FROM docker:24-dind

# Install docker-compose v2 plugin
RUN apk add --no-cache docker-compose

# Set working directory
WORKDIR /app

# Copy compose file and any local data into the image
COPY docker-compose.yml .
# Copy data directory if it exists (config, test cases, etc.)
# The COPY instruction is intentionally lenient — if data/ is absent the build still succeeds
COPY . .

# Expose the ports declared in docker-compose.yml
EXPOSE 8080 443

# Entrypoint script: start the Docker daemon (required by dind), bring compose
# services up, then tail /dev/null so the container stays alive for Railway.
CMD ["sh", "-c", "\
  # Start the Docker daemon in the background \n\
  dockerd-entrypoint.sh &\n\
  # Wait until the daemon is ready \n\
  until docker info >/dev/null 2>&1; do\n\
    echo 'Waiting for Docker daemon...'\n\
    sleep 1\n\
  done\n\
  echo 'Docker daemon is ready.'\n\
  # Bring up all services defined in docker-compose.yml \n\
  docker-compose up -d\n\
  echo 'docker-compose services started. Tailing logs...'\n\
  # Follow compose logs so Railway sees output and the container stays running \n\
  docker-compose logs -f\n\
"]
