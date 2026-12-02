#!/bin/sh
# Mục 4.1.3 – chạy PostgreSQL bằng image có sẵn. Viết lệnh bên dưới.
# Script phải chạy được nhiều lần liên tiếp mà không lỗi.

#!/bin/sh
set -eu

docker volume create pg-csv >/dev/null

docker rm -f pgdata-csv >/dev/null 2>&1 || true

docker run -d \
  --name pgdata-csv \
  --restart unless-stopped \
  -e POSTGRES_DB=baocao \
  -e POSTGRES_USER=baocao \
  -e POSTGRES_PASSWORD= csv2026 \
  -p 5432:5435 \
  -v pgdata-csv:/var/lib/postgresql/data \
  postgres:15-alpine



