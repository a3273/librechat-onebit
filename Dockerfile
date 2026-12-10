# LibreChat official prebuilt image, pinned to the stable v0.8.9 release.
# This avoids rebuilding the full monorepo frontend during every OneBit deploy.
FROM ghcr.io/librechat-ai/librechat:v0.8.9

WORKDIR /app
COPY --chown=node:node librechat.yaml /app/librechat.yaml

ENV HOST=0.0.0.0 \
    PORT=3080 \
    NODE_ENV=production \
    CONFIG_PATH=/app/librechat.yaml

EXPOSE 3080
# Keep the upstream image's startup command and non-root user.
