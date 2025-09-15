#!/bin/bash

# Docker Compose scripts for Blog Web project

case "$1" in
    "start")
        echo "Starting Blog Web project..."
        docker compose up -d
        echo "Waiting for services to be ready..."
        sleep 10
        echo "Running database migrations..."
        docker compose exec web bundle exec rails db:migrate
        echo "✅ Blog Web is running at http://localhost:3000"
        ;;
    "stop")
        echo "Stopping Blog Web project..."
        docker compose down
        echo "✅ Blog Web stopped"
        ;;
    "restart")
        echo "Restarting Blog Web project..."
        docker compose down
        docker compose up -d
        echo "Waiting for services to be ready..."
        sleep 10
        echo "✅ Blog Web restarted at http://localhost:3000"
        ;;
    "logs")
        docker compose logs -f
        ;;
    "shell")
        docker compose exec web bash
        ;;
    "db")
        docker compose exec web bundle exec rails dbconsole
        ;;
    "migrate")
        docker compose exec web bundle exec rails db:migrate
        ;;
    "console")
        docker compose exec web bundle exec rails console
        ;;
    "build")
        echo "Building Blog Web project..."
        docker compose build
        echo "✅ Build completed"
        ;;
    "clean")
        echo "Cleaning up Blog Web project..."
        docker compose down --volumes --remove-orphans
        docker system prune -f
        echo "✅ Cleanup completed"
        ;;
    *)
        echo "Blog Web Docker Scripts"
        echo "Usage: $0 {start|stop|restart|logs|shell|db|migrate|console|build|clean}"
        echo ""
        echo "Commands:"
        echo "  start    - Start the project with database setup"
        echo "  stop     - Stop the project"
        echo "  restart  - Restart the project"
        echo "  logs     - Show logs from all services"
        echo "  shell    - Open bash shell in web container"
        echo "  db       - Open database console"
        echo "  migrate  - Run database migrations"
        echo "  console  - Open Rails console"
        echo "  build    - Build Docker images"
        echo "  clean    - Clean up containers and volumes"
        exit 1
        ;;
esac
