# BlogHub - Modern Blogging Platform

A feature-rich blogging platform built with Ruby on Rails 8.0, featuring advanced caching, analytics, and admin management.

## ✨ Key Features

- **🔐 Authentication & Authorization**: Devise with role-based access (Admin/Author/Reader)
- **📝 Content Management**: Rich text editor, categories, tags, and media uploads
- **💬 Interactive Features**: Comments system with moderation and replies
- **📊 Analytics Dashboard**: Comprehensive reporting and performance metrics
- **⚡ High Performance**: Advanced caching (891x faster than DB queries)
- **📧 Email Notifications**: Automated notifications for all user activities
- **🔍 Advanced Search**: Full-text search with filters and suggestions
- **📱 Responsive Design**: Bootstrap 5 with modern UI/UX

## 🚀 Quick Start

### Docker (DB + Redis only — app chạy trên host)

Trong lúc phát triển, Docker chỉ dùng cho database và Redis; Rails chạy trên máy local (chưa đóng gói app trong container).

```bash
git clone <repository-url>
cd blog-web
# Tạo .env từ mẫu (đã set sẵn DATABASE_*, REDIS_URL cho Docker db+redis)
cp .env.example .env
# Chỉnh .env nếu cần (mật khẩu DB, port Redis...)
docker compose up -d db redis
bundle install
bundle exec rails db:prepare db:seed
./bin/run rails server
```
Truy cập: http://localhost:3000. Dùng **`./bin/run rails server`** (thay cho `bundle exec rails server`) để load `.env` trước khi Ruby khởi động và tắt cảnh báo "already initialized constant".

### Cài đặt hoàn toàn thủ công (PostgreSQL + Redis trên máy)
```bash
bundle install
rails db:create db:migrate db:seed
rails server
```

## 👥 Default Users (sau khi chạy db:seed)
- **Admin**: admin@blog.com / Password123!
- **Authors**: author1@blog.com … author6@blog.com / Password123!
- **Readers**: reader1@blog.com … reader4@blog.com / Password123!

## 🛠️ Tech Stack

- **Backend**: Ruby on Rails 8.0, PostgreSQL
- **Frontend**: Bootstrap 5 (via gem), Stimulus, Turbo
- **Caching**: Fragment caching, Redis-ready
- **Security**: CSRF protection, rate limiting, secure headers
- **Deployment**: Docker, production-ready

## 📈 Performance Features

- **Fragment Caching**: Blog posts and comments cached individually
- **Database Views**: Pre-computed analytics for fast reporting
- **Query Optimization**: Includes, counter caches, and smart indexing
- **Cache Invalidation**: Automatic cache cleanup on data changes

## 🔧 Development

```bash
# Docker: chỉ db và redis
docker compose up -d              # Khởi động db, redis
docker compose logs -f db        # Xem log PostgreSQL
docker compose logs -f redis     # Xem log Redis

# Rails chạy trên host (dùng ./bin/run để load .env + tắt cảnh báo Ruby)
./bin/run rails server
./bin/run rails console
bundle exec rails db:migrate
bundle exec rails db:seed
```

**Biến môi trường:** Development dùng file `.env` (Rails load qua dotenv-rails). Có sẵn `.env.example` — copy thành `.env` và chỉnh nếu cần. Khi dùng Docker db/redis: `DATABASE_HOST=localhost`, `DATABASE_PORT=5434`, `REDIS_URL=redis://localhost:6380/1`. Production cấu hình `DATABASE_*` và `REDIS_URL` theo môi trường triển khai.

## 🔄 CI (GitHub Actions)

Mỗi push/PR lên `main` hoặc `master` sẽ chạy:

- **test**: PostgreSQL 16, `db:create` + `db:schema:load`, chạy toàn bộ test (`rails test`)
- **lint**: RuboCop (rubocop-rails-omakase)
- **security**: Brakeman (fail nếu có cảnh báo High/Medium)

Workflow: `.github/workflows/ci.yml`.

## 📁 Project Structure

```
app/
├── controllers/     # Controllers with caching & security
├── models/         # ActiveRecord with validations & callbacks
├── views/          # ERB templates with fragment caching
├── services/       # Business logic (Analytics, etc.)
├── mailers/        # Email notification system
└── jobs/           # Background job processing

db/
├── migrate/        # Database migrations with constraints
└── schema.rb       # Database schema with views
```

## 🎯 Enterprise Features

- **Database Integrity**: Check constraints and data validation
- **Error Handling**: Centralized exception handling with logging
- **Security**: XSS/CSRF protection, rate limiting, secure sessions
- **Monitoring**: Comprehensive logging and performance metrics
- **Scalability**: Caching strategy ready for high traffic

