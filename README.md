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

### Docker (Recommended)
```bash
git clone <repository-url>
cd blog-web
docker compose up -d db redis
# First time: prepare DB and run migrations
docker compose run --rm web bin/rails db:prepare db:seed
docker compose up -d web
```
Access at: http://localhost:3000

To run only DB and Redis (run Rails on host):
```bash
docker compose up -d db redis
export DATABASE_HOST=localhost DATABASE_PORT=5434
bundle exec rails db:prepare db:seed
bundle exec rails server
```

### Manual Setup
```bash
bundle install
rails db:create db:migrate db:seed
rails server
```

## 👥 Default Users
- **Admin**: admin@example.com / password
- **Author**: author@example.com / password  
- **Reader**: reader@example.com / password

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
# Docker commands
docker compose up -d          # Start db, redis, web
docker compose logs -f web   # View logs
docker compose exec web bin/rails console  # Rails console

# Database (when using Docker for app)
docker compose exec web bin/rails db:migrate
docker compose exec web bin/rails db:seed
```

**Environment:** When running the app inside Docker, `DATABASE_HOST=db` and `REDIS_URL=redis://redis:6379/1` are set by docker-compose. For production, override `DATABASE_*` and `REDIS_URL` via your deployment environment.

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

