# BlogHub - Modern Blogging Platform

BlogHub là một nền tảng blog hiện đại được xây dựng với Ruby on Rails, cung cấp trải nghiệm viết và đọc blog tuyệt vời với giao diện đẹp mắt và tính năng phong phú.

## ✨ Tính năng chính

### 🔐 Hệ thống xác thực và phân quyền
- **Đăng ký/Đăng nhập** với Devise
- **3 loại người dùng**: Admin, Author, Reader
- **Bảo mật nâng cao** với xác thực email và khóa tài khoản
- **Quản lý quyền hạn** chi tiết cho từng vai trò

### 📝 Quản lý nội dung
- **Tạo và chỉnh sửa blog posts** với rich text editor
- **Upload hình ảnh** với Active Storage
- **SEO tối ưu** với meta tags, Open Graph, Twitter Cards
- **Slug tự động** cho URL thân thiện
- **Trạng thái xuất bản** (Published/Draft)

### 🎨 Giao diện người dùng
- **Responsive design** với Tailwind CSS
- **Giao diện hiện đại** với animations và transitions
- **Dark/Light mode** (đang phát triển)
- **Mobile-first** approach

### 🚀 Performance và SEO
- **Caching** với Rails cache
- **Optimized queries** để tránh N+1 problems
- **Meta tags** đầy đủ cho SEO
- **Structured data** cho search engines
- **PWA ready** với manifest và service worker

## 🛠 Công nghệ sử dụng

- **Backend**: Ruby on Rails 8.0
- **Database**: PostgreSQL
- **Frontend**: Tailwind CSS, Stimulus, Turbo
- **Authentication**: Devise
- **File Storage**: Active Storage
- **Rich Text**: Action Text
- **Deployment**: Docker, Kamal

## 📋 Yêu cầu hệ thống

- Ruby 3.1+
- Rails 8.0+
- PostgreSQL 12+
- Node.js 18+ (cho Tailwind CSS)
- Docker (tùy chọn)

## 🚀 Cài đặt và chạy dự án

### 1. Clone repository
```bash
git clone <repository-url>
cd blog-web
```

### 2. Cài đặt dependencies
```bash
bundle install
npm install
```

### 3. Cấu hình database
```bash
# Tạo database
rails db:create

# Chạy migrations
rails db:migrate

# Seed data (tùy chọn)
rails db:seed
```

### 4. Chạy ứng dụng
```bash
# Development mode
bin/dev

# Hoặc chạy riêng lẻ
rails server
```

### 5. Truy cập ứng dụng
- **Website**: http://localhost:3000
- **Admin Panel**: http://localhost:3000/admin/dashboard

## 🐳 Chạy với Docker

```bash
# Build và chạy với Docker Compose
docker-compose up --build

# Chạy migrations trong container
docker-compose exec web rails db:migrate
```

## 👥 Quản lý người dùng

### Tạo tài khoản Admin đầu tiên
```bash
rails console
user = User.create!(
  name: "Admin User",
  email: "admin@example.com",
  password: "password123",
  password_confirmation: "password123",
  role: "admin"
)
```

### Các vai trò người dùng
- **Admin**: Toàn quyền quản lý hệ thống
- **Author**: Có thể tạo, chỉnh sửa, xóa bài viết của mình
- **Reader**: Chỉ có thể đọc và bình luận

## 📁 Cấu trúc dự án

```
app/
├── controllers/          # Controllers
│   ├── admin/           # Admin controllers
│   └── users/           # User management
├── models/              # Models và business logic
├── views/               # Templates
│   ├── admin/           # Admin views
│   ├── blog_posts/      # Blog post views
│   └── devise/          # Authentication views
├── assets/              # CSS, JS, Images
└── javascript/          # Stimulus controllers

config/
├── routes.rb            # Routing
├── database.yml         # Database config
└── initializers/        # App configuration

db/
├── migrate/             # Database migrations
└── schema.rb            # Database schema
```

## 🔧 Cấu hình

### Environment Variables
Tạo file `.env` trong thư mục gốc:
```env
DATABASE_URL=postgresql://username:password@localhost/blog_web_development
SECRET_KEY_BASE=your_secret_key_here
```

### Database Configuration
Chỉnh sửa `config/database.yml` nếu cần:
```yaml
development:
  adapter: postgresql
  database: blog_web_development
  username: your_username
  password: your_password
  host: localhost
  port: 5432
```

## 🧪 Testing

```bash
# Chạy tất cả tests
rails test

# Chạy tests cho model cụ thể
rails test test/models/blog_post_test.rb

# Chạy system tests
rails test:system
```

## 📊 Monitoring và Logs

```bash
# Xem logs trong development
tail -f log/development.log

# Xem logs trong production
tail -f log/production.log
```

## 🚀 Deployment

### Với Kamal
```bash
# Cấu hình deployment
kamal config

# Deploy
kamal deploy
```

### Với Docker
```bash
# Build production image
docker build -t blog-web .

# Run production container
docker run -p 3000:3000 blog-web
```

## 🤝 Đóng góp

1. Fork dự án
2. Tạo feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Mở Pull Request

## 📝 Roadmap

### ✅ Đã hoàn thành
- [x] Hệ thống xác thực với Devise
- [x] CRUD cho blog posts
- [x] Upload hình ảnh với Active Storage
- [x] Rich text editor với Action Text
- [x] Responsive design với Tailwind CSS
- [x] SEO optimization
- [x] Admin panel cơ bản

### 🚧 Đang phát triển
- [ ] Hệ thống bình luận
- [ ] Tìm kiếm và lọc
- [ ] Like/Favorite system
- [ ] Tags và categories
- [ ] Social sharing
- [ ] RSS feeds
- [ ] Email notifications

### 📋 Kế hoạch tương lai
- [ ] Multi-language support
- [ ] API endpoints
- [ ] Mobile app
- [ ] Analytics dashboard
- [ ] Content moderation tools
- [ ] Advanced SEO tools

## 🐛 Báo lỗi

Nếu bạn gặp lỗi, vui lòng tạo issue với thông tin:
- Mô tả lỗi
- Steps to reproduce
- Expected behavior
- Screenshots (nếu có)
- Environment info

## 📄 License

Dự án này được phân phối dưới MIT License. Xem file `LICENSE` để biết thêm chi tiết.

## 👨‍💻 Tác giả

**Huy** - [@your-github](https://github.com/your-github)

## 🙏 Acknowledgments

- [Ruby on Rails](https://rubyonrails.org/) - Web framework
- [Tailwind CSS](https://tailwindcss.com/) - CSS framework
- [Devise](https://github.com/heartcombo/devise) - Authentication
- [Hotwire](https://hotwired.dev/) - Modern web development

---

⭐ Nếu dự án này hữu ích, hãy cho một star nhé!