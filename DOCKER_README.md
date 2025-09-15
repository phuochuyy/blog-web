# Blog Web - Docker Setup

Dự án blog web Rails với Docker Compose.

## Yêu cầu

- Docker
- Docker Compose

## Cách chạy dự án

### Sử dụng script tiện ích (Khuyến nghị)

```bash
# Chạy dự án (bao gồm setup database)
./docker-scripts.sh start

# Dừng dự án
./docker-scripts.sh stop

# Restart dự án
./docker-scripts.sh restart

# Xem logs
./docker-scripts.sh logs

# Mở shell trong container
./docker-scripts.sh shell

# Mở Rails console
./docker-scripts.sh console

# Chạy migrations
./docker-scripts.sh migrate

# Build lại images
./docker-scripts.sh build

# Dọn dẹp hoàn toàn
./docker-scripts.sh clean
```

### Sử dụng Docker Compose trực tiếp

```bash
# Build và chạy
docker compose up -d

# Chạy migrations
docker compose exec web bundle exec rails db:migrate

# Dừng
docker compose down

# Dừng và xóa volumes
docker compose down --volumes
```

## Truy cập ứng dụng

- **Web App**: http://localhost:3000
- **Database**: localhost:3306
  - Username: `blog`
  - Password: `[Set in environment variables]`
  - Database: `blog_development`

## Cấu trúc dự án

- `docker-compose.yml` - Cấu hình Docker Compose
- `Dockerfile.dev` - Dockerfile cho development
- `init.sql` - Script khởi tạo MySQL
- `docker-scripts.sh` - Script tiện ích

## Troubleshooting

### Database connection issues
```bash
# Kiểm tra logs database
docker compose logs db

# Restart database
docker compose restart db
```

### Application issues
```bash
# Kiểm tra logs ứng dụng
docker compose logs web

# Rebuild và restart
docker compose down
docker compose build
docker compose up -d
```

### Clean restart
```bash
# Dọn dẹp hoàn toàn và restart
./docker-scripts.sh clean
./docker-scripts.sh start
```
