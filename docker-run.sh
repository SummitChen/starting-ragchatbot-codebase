#!/bin/bash

# Docker run script for the RAG Chatbot application
# This script manages Docker containers for the application

set -e  # Exit on error

# Colours for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No colour

# Function to print coloured messages
print_msg() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Check if .env file exists
if [ ! -f .env ]; then
    if [ -f .env.example ]; then
        print_warning ".env file not found. Creating from .env.example..."
        cp .env.example .env
        print_error "Please set your ANTHROPIC_API_KEY in the .env file before running."
        exit 1
    else
        print_error ".env file not found. Please create one with your ANTHROPIC_API_KEY."
        echo "Example:"
        echo "  echo 'ANTHROPIC_API_KEY=your_key_here' > .env"
        exit 1
    fi
fi

# Check if ANTHROPIC_API_KEY is set in .env
if ! grep -q "ANTHROPIC_API_KEY=" .env || grep -q "ANTHROPIC_API_KEY=$" .env || grep -q "ANTHROPIC_API_KEY=your_" .env; then
    print_error "ANTHROPIC_API_KEY is not properly set in .env file"
    exit 1
fi

# Parse command line arguments
COMMAND=${1:-up}
DETACHED=""
BUILD_FLAG=""

case "$COMMAND" in
    up|start)
        print_msg "Starting RAG Chatbot services..."
        docker-compose up -d
        print_msg "Services started successfully!"
        print_msg "Application available at: http://localhost:8000"
        print_msg "API documentation at: http://localhost:8000/docs"
        print_msg "To view logs, run: ./docker-run.sh logs"
        ;;
    
    down|stop)
        print_msg "Stopping RAG Chatbot services..."
        docker-compose down
        print_msg "Services stopped successfully!"
        ;;
    
    restart)
        print_msg "Restarting RAG Chatbot services..."
        docker-compose restart
        print_msg "Services restarted successfully!"
        ;;
    
    build)
        print_msg "Building Docker images..."
        docker-compose build --no-cache
        print_msg "Build completed successfully!"
        ;;
    
    rebuild)
        print_msg "Rebuilding and starting services..."
        docker-compose down
        docker-compose build --no-cache
        docker-compose up -d
        print_msg "Services rebuilt and started successfully!"
        print_msg "Application available at: http://localhost:8000"
        ;;
    
    logs)
        print_msg "Showing logs (press Ctrl+C to exit)..."
        docker-compose logs -f
        ;;
    
    status)
        print_msg "Checking service status..."
        docker-compose ps
        ;;
    
    shell)
        print_msg "Opening shell in the container..."
        docker-compose exec rag-chatbot /bin/bash
        ;;
    
    clean)
        print_warning "This will remove all containers, volumes, and images for this project."
        read -p "Are you sure? (y/N) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            print_msg "Cleaning up Docker resources..."
            docker-compose down -v --rmi all
            print_msg "Cleanup completed!"
        else
            print_msg "Cleanup cancelled."
        fi
        ;;
    
    test)
        print_msg "Testing the application health endpoint..."
        if curl -f http://localhost:8000/health 2>/dev/null; then
            echo
            print_msg "Health check passed! Application is running."
        else
            print_error "Health check failed. Please check if the application is running."
            print_msg "Run './docker-run.sh logs' to see the logs."
            exit 1
        fi
        ;;
    
    help|--help|-h)
        echo "Docker run script for RAG Chatbot"
        echo ""
        echo "Usage: ./docker-run.sh [COMMAND]"
        echo ""
        echo "Commands:"
        echo "  up, start    Start the services in detached mode (default)"
        echo "  down, stop   Stop the services"
        echo "  restart      Restart the services"
        echo "  build        Build Docker images"
        echo "  rebuild      Rebuild images and restart services"
        echo "  logs         Show logs from all services"
        echo "  status       Show status of services"
        echo "  shell        Open a shell in the container"
        echo "  clean        Remove all containers, volumes, and images"
        echo "  test         Test if the application is healthy"
        echo "  help         Show this help message"
        echo ""
        echo "Examples:"
        echo "  ./docker-run.sh              # Start services (same as 'up')"
        echo "  ./docker-run.sh logs         # View logs"
        echo "  ./docker-run.sh rebuild      # Rebuild and restart everything"
        ;;
    
    *)
        print_error "Unknown command: $COMMAND"
        echo "Run './docker-run.sh help' for usage information."
        exit 1
        ;;
esac