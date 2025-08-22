# syntax=docker/dockerfile:1

FROM debian:stable-slim

# Install Java (required for bundletool) and curl/ca-certificates, unzip
RUN apt-get update && \
    apt-get install -y --no-install-recommends openjdk-21-jre-headless curl ca-certificates unzip && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Bundletool version (adjust if needed)
ARG BUNDLETOOL_VERSION=1.15.6

# Download bundletool
RUN curl -fsSL -o bundletool.jar \
    https://github.com/google/bundletool/releases/download/${BUNDLETOOL_VERSION}/bundletool-all-${BUNDLETOOL_VERSION}.jar

# Option 1: copy an AAB at build time (replace with your filename)
# You can comment this out if you prefer mounting at runtime.
COPY app-release.aab /app/app-release.aab

# Allow override at runtime
ENV AAB_PATH=/app/app-release.aab

# Helper script to extract versionCode and versionName
RUN printf '%s\n' \
  '#!/bin/sh' \
  'set -e' \
  'AAB="${AAB_PATH:-/app/app-release.aab}"' \
  'if [ ! -f "$AAB" ]; then' \
  '  echo "Error: AAB not found at $AAB" >&2; exit 1;' \
  'fi' \
  'VERSION_CODE=$(java -jar /app/bundletool.jar dump manifest --bundle="$AAB" --xpath "/manifest/@android:versionCode" || true)' \
  'VERSION_NAME=$(java -jar /app/bundletool.jar dump manifest --bundle="$AAB" --xpath "/manifest/@android:versionName" || true)' \
  'printf "versionCode=%s\n" "$VERSION_CODE"' \
  'printf "versionName=%s\n" "$VERSION_NAME"' \
  > /app/get_version.sh && chmod +x /app/get_version.sh

ENTRYPOINT ["/app/get_version.sh"]
