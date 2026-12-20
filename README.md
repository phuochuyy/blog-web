# BlogHub

A blogging platform built with Ruby on Rails 8: posts, comments, likes, search and an admin area.

## Features

- Sign-up and sign-in with Devise, with admin, author and reader roles
- Posts with categories, tags, drafts, SEO fields and friendly URLs
- Threaded comments, likes and RSS feeds
- Search and filtering with Ransack
- Admin area with statistics, plus account locking with email notifications
- Fragment caching and pre-computed statistics views

## Tech stack

Ruby 3.4, Rails 8.1, PostgreSQL, Redis, Devise, Ransack, Kaminari, Bootstrap 5, Turbo and Stimulus, Minitest.

## Getting started

Prerequisites: Ruby 3.4.13, Docker, ImageMagick (for image uploads).

```bash
cp .env.example .env
docker compose up -d db redis     # PostgreSQL on 5434, Redis on 6380
bundle install
bin/rails db:prepare db:seed
./bin/run rails server            # http://localhost:3000
```

`./bin/run` loads `.env` before Ruby starts.

Demo users (password `Password123!`):

- Admin: `admin@blog.com`
- Authors: `author1@blog.com` to `author6@blog.com`
- Readers: `reader1@blog.com` to `reader4@blog.com`

## Running tests

```bash
bin/rails test
bundle exec rubocop
bundle exec brakeman
```

GitHub Actions runs the same three checks on every push and pull request.

## Project structure

```
app/
├── controllers/   pages, admin area, feeds and search
├── models/        posts, comments, likes, tags, users and statistics views
├── views/         ERB templates with fragment caching
├── services/      business logic
├── mailers/       email notifications
└── jobs/          background jobs
db/                migrations, schema and seeds
test/              Minitest tests
```
