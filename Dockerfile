FROM oven/bun:1.3.14
RUN apt-get update && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends git curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY managed-settings.json /etc/claude-code/managed-settings.json
WORKDIR /opt/claude-wrap
COPY package.json package-lock.json claude.ts ./
RUN bun install --lockfile-only && bun install --production --frozen-lockfile \
    && mkdir bin \
    && printf '#!/bin/sh\nexec bun /opt/claude-wrap/claude.ts "$@"\n' > bin/claude \
    && chmod +x bin/claude

RUN mkdir /workspace && chown bun:bun /workspace
USER bun
RUN curl -fsSL https://claude.ai/install.sh | bash
ENV PATH=/opt/claude-wrap/bin:/home/bun/.local/bin:$PATH \
    CLAUDE_CONFIG_DIR=/home/bun/.claude \
    AWS_REGION=ap-northeast-1

WORKDIR /workspace
CMD ["sleep", "infinity"]
