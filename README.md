# Blog - Modern Blogging Platform

A modern blogging platform built with Ruby on Rails and Bootstrap.

## Features

- **User Authentication**: Sign up, sign in with Devise
- **User Roles**: Admin, Author, Reader
- **Blog Posts**: Create, edit, and manage blog posts
- **Rich Text Editor**: Action Text for content creation
- **Comments System**: Comment on posts with moderation
- **Like System**: Like and unlike posts
- **Admin Dashboard**: Manage users and content
- **Responsive Design**: Bootstrap-based modern UI
- **SEO Optimized**: Meta tags and structured data

## Tech Stack

- **Backend**: Ruby on Rails 8.0
- **Database**: PostgreSQL
- **Frontend**: Bootstrap 5, Stimulus, Turbo
- **Authentication**: Devise
- **File Storage**: Active Storage
- **Rich Text**: Action Text
- **Deployment**: Docker

## Quick Start

### Using Docker (Recommended)

1. Clone the repository:
```bash
git clone <repository-url>
cd blog-web
```

2. Start the application:
```bash
docker compose up -d
```

3. Access the application:
- Open http://localhost:3001 in your browser

### Manual Setup

1. Install dependencies:
```bash
bundle install
```

2. Setup database:
```bash
rails db:create db:migrate db:seed
```

3. Start the server:
```bash
rails server
```

## Default Users

After running `db:seed`, you can login with:

- **Admin**: admin@example.com / password
- **Author**: author@example.com / password
- **Reader**: reader@example.com / password

## Development

### Docker Commands

```bash
# Start services
docker compose up -d

# Stop services
docker compose down

# View logs
docker compose logs -f web

# Run Rails console
docker compose exec web ./bin/rails console

# Run database migrations
docker compose exec web ./bin/rails db:migrate

# Run tests
docker compose exec web ./bin/rails test
```

### Project Structure

```
app/
├── controllers/     # Rails controllers
├── models/         # ActiveRecord models
├── views/          # ERB templates
└── assets/         # CSS, JS, images

config/
├── routes.rb       # Application routes
└── database.yml    # Database configuration

db/
├── migrate/        # Database migrations
└── seeds.rb        # Sample data
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License.