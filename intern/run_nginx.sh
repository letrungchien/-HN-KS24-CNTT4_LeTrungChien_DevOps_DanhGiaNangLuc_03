#!/bin/sh
# Mục 4.1.2 – chạy trang tĩnh bằng image nginx có sẵn.
# Script phải chạy được nhiều lần liên tiếp mà không lỗi.
set -eu

SITE_DIR="$(pwd)/intern/site"

if [ ! -d "$SITE_DIR" ]; then
    echo "Error: intern/site does not exist"
    exit 1
fi

docker rm -f nginx-tinh >/dev/null 2>&1 || true

docker run -d \
  --name nginx-tinh \
  --restart always \
  -p 8083:80 \
  -v "$SITE_DIR:/usr/share/nginx/html:ro" \
  nginx:1.26-alpine
