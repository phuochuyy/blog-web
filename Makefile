# Makefile for Blog Web Application

.PHONY: help build up down restart logs shell db-setup db-migrate db-seed test clean

# Default target
help: ## Show this help message
	@echo "Available commands:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# Docker commands
build: ## Build Docker images
	docker-compose build

up: ## Start all services
	docker-compose up -d

down: ## Stop all services
	docker-compose down

restart: ## Restart all services
	docker-compose restart

logs: ## Show logs for all services
	docker-compose logs -f

logs-web: ## Show logs for web service
	docker-compose logs -f web

logs-db: ## Show logs for database service
	docker-compose logs -f db

# Development commands
shell: ## Open Rails console in web container
	docker-compose exec web bash

console: ## Open Rails console
	docker-compose exec web bundle exec rails console

# Database commands
db-setup: ## Setup database (create, migrate, seed)
	docker-compose exec web bundle exec rails db:create db:migrate db:seed

db-migrate: ## Run database migrations
	docker-compose exec web bundle exec rails db:migrate

db-seed: ## Seed database
	docker-compose exec web bundle exec rails db:seed

db-reset: ## Reset database (drop, create, migrate, seed)
	docker-compose exec web bundle exec rails db:drop db:create db:migrate db:seed

# Testing
test: ## Run tests
	docker-compose exec web bundle exec rails test

test-system: ## Run system tests
	docker-compose exec web bundle exec rails test:system

# Maintenance
clean: ## Clean up Docker resources
	docker-compose down -v
	docker system prune -f

clean-all: ## Clean up all Docker resources including images
	docker-compose down -v --rmi all
	docker system prune -af

# Bundle commands
bundle-install: ## Install gems
	docker-compose exec web bundle install

bundle-update: ## Update gems
	docker-compose exec web bundle update

# Asset commands
assets-precompile: ## Precompile assets
	docker-compose exec web bundle exec rails assets:precompile

# Production commands
deploy: ## Deploy using Kamal
	docker-compose exec web bundle exec kamal deploy
