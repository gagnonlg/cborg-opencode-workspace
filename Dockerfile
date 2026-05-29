FROM python:3.11-slim

# Environment setup
ENV WORKSPACE=/workspace \
    XDG_CONFIG_HOME=/root/.config \
    PYTHONDONTWRITEBYTECODE=1 \
    PATH="/workspace/venv/bin:$PATH"

# Base dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    nodejs \
    npm \
    build-essential \
    emacs \
    && pip install --no-cache-dir --upgrade pip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# opencode
ARG OPENCODE_VERSION=1.15.12
ARG OPENAI_COMPATIBLE_VERSION=2.0.48
RUN npm install -g opencode-ai@${OPENCODE_VERSION} @ai-sdk/openai-compatible@${OPENAI_COMPATIBLE_VERSION}

# superpowers
ARG SUPERPOWERS_VERSION=v5.1.0
RUN mkdir -p /opt/config/opencode/plugins \
             /opt/config/opencode/skills && \
    git clone https://github.com/obra/superpowers.git /opt/superpowers && \
    git -C /opt/superpowers checkout $SUPERPOWERS_VERSION && \
    ln -s /opt/superpowers/.opencode/plugins/superpowers.js /opt/config/opencode/plugins/superpowers.js && \
    ln -s /opt/superpowers/skills /opt/config/opencode/skills/superpowers

# opencode config
COPY opencode.json /opt/config/opencode/opencode.json

WORKDIR /workspace

# An inline entrypoint that seeds the config into memory at boot
ENTRYPOINT ["/bin/bash", "-c", "mkdir -p /root/.config/opencode && cp -a /opt/config/opencode/. /root/.config/opencode/ && exec \"$@\"", "--"]

# Default command if none is provided
CMD ["/bin/bash"]
