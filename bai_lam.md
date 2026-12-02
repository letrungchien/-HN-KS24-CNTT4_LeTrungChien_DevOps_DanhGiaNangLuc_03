# Bài làm DevOps – ShopLite

Họ tên: Lê Trung Chiến
Mã sinh viên: (điền mã sinh viên của bạn)
Lớp: HN-KS24-CNTT4
Repository: https://github.com/letrungchien/-HN-KS24-CNTT4_LeTrungChien_DevOps_DanhGiaNangLuc_03

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [x] 4.1.1 Git  - [x] 4.1.2 Nginx  - [x] 4.1.3 PostgreSQL
- [ ] 4.2.1 Dockerfile  - [ ] 4.2.2 docker-compose  - [ ] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | `docker compose -f junior/docker-compose.yml up -d --build` báo không tìm thấy build context `./app` | File compose nằm trong thư mục `junior/` nên `./app` trỏ tới `junior/app` (không tồn tại) | Đổi `build: ./app` thành `build: ../app` trong `junior/docker-compose.yml` | `docker compose -f junior/docker-compose.yml config` và `docker compose -f junior/docker-compose.yml up -d --build` |
| 2 | Log `api` (`docker compose logs api`) báo `UnknownHostException: postgres` không kết nối được DB | `postgres` chỉ thuộc network `data`, còn `api` chỉ thuộc network `backend` nên hai container không thấy nhau | Thêm `data` vào danh sách `networks` của service `api` (`backend` và `data`) | `docker compose -f junior/docker-compose.yml logs api` |
| 3 | Log `api` báo `Connection refused` khi kết nối `postgres:5433` | `DB_PORT` bị đặt sai là `"5433"` trong khi PostgreSQL mặc định lắng nghe cổng `5432` trong container | Sửa `DB_PORT: "5432"` trong `junior/docker-compose.yml` | `curl -i http://localhost:8090/actuator/health` (kiểm tra `db.status` là `UP`) |
| 4 | Gọi `curl http://localhost:8090/api/products` báo `Empty reply from server` / `Connection reset` | `gateway` ánh xạ cổng `"8090:8080"`, nhưng `junior/nginx/default.conf` cấu hình Nginx `listen 80;` | Sửa `ports` của `gateway` thành `"8090:80"` | `curl -i http://localhost:8090/api/products` trả HTTP 200 |
| 5 | Khởi động lần đầu trên volume trống, `api` bị lỗi kết nối DB và phải restart lại; thiếu trạng thái `healthy` | `postgres` và `api` chưa có `healthcheck`, và `api.depends_on` không chờ `postgres` sẵn sàng | Thêm `healthcheck` (`pg_isready` cho `postgres`, `wget` `/actuator/health` cho `api`), dùng `condition: service_healthy` cho `depends_on`, thêm `restart: unless-stopped` cho 3 dịch vụ và `mem_limit: 512m` cho `api` | `docker compose -f junior/docker-compose.yml down -v && docker compose -f junior/docker-compose.yml up -d --build && docker compose -f junior/docker-compose.yml ps` (cả `postgres` và `api` đều `healthy`, RestartCount = 0) |

### Pipeline phát hành (release.yml): lỗi đã sửa

1. **Sai tên runner (`ubuntu-lastest`):** GitHub Actions không nhận diện được runner → sửa thành `ubuntu-latest`.
2. **Thiếu `permissions` cho GHCR:** Job không có quyền ghi package (`403 Forbidden`) → thêm `permissions: contents: read` và `packages: write`.
3. **Sai thư mục chạy `./gradlew test`:** Lệnh chạy ở thư mục gốc repo thay vì `app/` → cấu hình `defaults.run.working-directory: app` và `chmod +x gradlew`.
4. **Sai registry (`ghcr.com`):** Đăng nhập thất bại → sửa thành `ghcr.io`.
5. **Sai đường dẫn Dockerfile (`file: Dockerfile`):** `docker/build-push-action` tìm từ root workspace → sửa thành `file: ./app/Dockerfile`.
6. **Nâng cao (4.3.4 c, d):** Tách job `test` và `image` (`needs: test`) để chỉ đẩy image khi test xanh, ép chữ thường tên chủ repo, gắn thêm tag `latest`, và truyền `build-args: APP_VERSION=${{ github.ref_name }}` để `GET /api/version` trả đúng tên tag.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Nhờ AI rà soát lỗi trong `junior/docker-compose.yml` và `junior/nginx/default.conf` | AI chỉ ra 4 lỗi cấu hình (sai context `./app`, lệch network `data`/`backend`, sai `DB_PORT` `5433`, sai cổng gateway `8090:8080`) và đề xuất thêm `healthcheck` + `condition: service_healthy`, `restart: unless-stopped`, `mem_limit: 512m` | **Giữ** toàn bộ phần sửa lỗi và `healthcheck` bằng `pg_isready` / `wget` vì khớp với `eclipse-temurin:17-jre-alpine` (có sẵn `wget`, không cần cài thêm `curl` làm tăng dung lượng image) và đúng yêu cầu 4.3.1, 4.3.4 |
| 2 | Nhờ AI kiểm tra các lỗi trong `.github/workflows/release.yml` và cách gắn `APP_VERSION` theo tag | AI chỉ ra lỗi chính tả `ubuntu-lastest`, thiếu `permissions`, sai `working-directory`, sai `ghcr.com`, sai `file: Dockerfile`; gợi ý tách job `test` -> `image` (`needs: test`), thêm tag `latest` và dùng `ARG APP_VERSION` + `build-args` | **Giữ** vì tách job giúp đảm bảo test xanh mới đẩy image, tự động lowercase `repository_owner` tránh lỗi tên image GHCR, và kiểm chứng bằng chạy pipeline thực tế trên tag `deploy-1` |
| 3 | Nhờ AI kiểm tra lại phần còn thiếu từ Pha 1 (`app/Dockerfile`, `docker-compose.yml`, `ci.yml`, `intern/*.sh`, `.gitignore`) | AI phát hiện `secrets.properties` chưa untracked, thiếu tag `v2.0.0`, sai tên/cổng trong `run_nginx.sh` và `run_db.sh`, và đề xuất tạo multi-stage `app/Dockerfile` (UID 1001, JRE 17 Alpine), `docker-compose.yml`, `ci.yml` | **Giữ và kiểm chứng lại** với từng tiêu chí trong bảng 5.1 của đề; bổ sung điền thông tin cá nhân vào `bai_lam.md` và test lại toàn bộ trên Codespaces |
