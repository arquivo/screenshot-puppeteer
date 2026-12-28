FROM docker.io/library/node:26.13-trixie

# Install necessary dependencies for Puppeteer and Chromium
RUN apt-get update && apt-get install -y --no-install-recommends \
  fonts-liberation \
  libasound2 \
  libatk-bridge2.0-0 \
  libatk1.0-0 \
  libcups2 \
  libdrm2 \
  libgbm1 \
  libgtk-3-0 \
  libnspr4 \
  libnss3 \
  libx11-xcb1 \
  libxcomposite1 \
  libxdamage1 \
  libxrandr2 \
  xdg-utils \
  libu2f-udev \
  libxshmfence1 \
  libglu1-mesa \
  chromium \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

# Puppeteer setup: Skip Chromium download and use the installed Chromium
ENV PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true
ENV PUPPETEER_EXECUTABLE_PATH="/usr/bin/chromium"

ARG PORT=5000
ENV PORT=$PORT
EXPOSE $PORT

WORKDIR /app

# Copy package manager files and install dependencies
COPY ./package.json ./package-lock.json ./
RUN npm install

# Copy application and test files into their expected subdirectories
COPY ./app ./app
COPY ./tests ./tests

# Do not run Chromium as root, and leave no setuid or setgid binary to get root
# back with. Chromium's sandbox uses user namespaces, not a setuid helper (see
# chromium-seccomp.json). The node user comes with the base image.
RUN find / -xdev -perm /6000 -type f -exec chmod a-s {} +
USER node

# Start the application
CMD ["npm", "start"]
