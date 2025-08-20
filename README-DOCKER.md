# Docker Setup for RAG Chatbot

This guide explains how to run the Course Materials RAG System using Docker.

## Prerequisites

- Docker installed (version 20.10 or higher)
- Docker Compose installed (version 2.0 or higher)
- An Anthropic API key for Claude

## Quick Start

### 1. Set up your environment

First, copy the example environment file and add your API key:

```bash
cp .env.example .env
```

Edit the `.env` file and add your Anthropic API key:
```
ANTHROPIC_API_KEY=your-actual-api-key-here
```

### 2. Start the application

Use the convenient docker-run script:

```bash
./docker-run.sh up
```

Or use Docker Compose directly:

```bash
docker-compose up -d
```

The application will be available at:
- **Web Interface**: http://localhost:8000
- **API Documentation**: http://localhost:8000/docs
- **Health Check**: http://localhost:8000/health

## Docker Run Script Commands

The `docker-run.sh` script provides convenient commands for managing the Docker containers:

| Command | Description |
|---------|-------------|
| `./docker-run.sh up` | Start the services in detached mode |
| `./docker-run.sh down` | Stop the services |
| `./docker-run.sh restart` | Restart the services |
| `./docker-run.sh build` | Build Docker images |
| `./docker-run.sh rebuild` | Rebuild images and restart services |
| `./docker-run.sh logs` | Show logs from all services |
| `./docker-run.sh status` | Show status of services |
| `./docker-run.sh shell` | Open a shell in the container |
| `./docker-run.sh clean` | Remove all containers, volumes, and images |
| `./docker-run.sh test` | Test if the application is healthy |
| `./docker-run.sh help` | Show help message |

## Docker Architecture

### Dockerfiles

The project includes two Dockerfile options:

1. **Dockerfile.simple** (default): A straightforward single-stage build that's easier to debug
2. **Dockerfile**: An advanced multi-stage build optimized for smaller image size

### docker-compose.yml

The Docker Compose configuration:
- Builds and runs the RAG chatbot service
- Mounts volumes for:
  - ChromaDB data persistence (`chroma_data`)
  - Course documents (`./docs`)
  - Frontend files (`./frontend`)
- Exposes port 8000
- Includes health checks for monitoring
- Configures proper networking

### Volumes

- **chroma_data**: Persistent storage for the vector database
- **docs**: Course documents (mounted read-only)
- **frontend**: Web interface files (mounted read-only for development)

## Development Workflow

### Making Code Changes

1. Make your changes to the code
2. Rebuild the container:
   ```bash
   ./docker-run.sh rebuild
   ```

### Viewing Logs

To see real-time logs from the container:
```bash
./docker-run.sh logs
```

### Accessing the Container Shell

To debug or inspect the running container:
```bash
./docker-run.sh shell
```

## Production Considerations

For production deployment:

1. **Remove volume mounts for code**: The frontend and backend code should be baked into the image
2. **Use the multi-stage Dockerfile**: Switch to `Dockerfile` for a smaller image
3. **Set proper environment variables**: Use secrets management for API keys
4. **Enable HTTPS**: Add a reverse proxy like nginx or traefik
5. **Configure resource limits**: Add CPU and memory limits in docker-compose.yml
6. **Use a separate ChromaDB service**: Uncomment the chromadb service in docker-compose.yml

Example production docker-compose.yml modifications:

```yaml
services:
  rag-chatbot:
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 4G
        reservations:
          cpus: '1'
          memory: 2G
    restart: always
```

## Troubleshooting

### Container won't start

1. Check if port 8000 is already in use:
   ```bash
   lsof -i :8000
   ```

2. Check container logs:
   ```bash
   ./docker-run.sh logs
   ```

### API key issues

Ensure your `.env` file contains a valid Anthropic API key:
```bash
cat .env | grep ANTHROPIC_API_KEY
```

### Permission issues

If you encounter permission errors with ChromaDB:
```bash
docker-compose down -v  # Remove volumes
./docker-run.sh rebuild  # Rebuild from scratch
```

### Health check failures

Test the health endpoint manually:
```bash
curl http://localhost:8000/health
```

## Clean Up

To completely remove all Docker resources created by this project:

```bash
./docker-run.sh clean
```

This will remove:
- All containers
- All volumes (including ChromaDB data)
- All images

## Security Notes

- Never commit `.env` files with real API keys
- Use Docker secrets for production deployments
- The container runs as a non-root user (appuser) for security
- Network isolation is configured between services