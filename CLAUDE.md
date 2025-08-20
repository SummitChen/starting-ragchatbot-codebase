# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Retrieval-Augmented Generation (RAG) system for course materials that enables semantic search and AI-powered Q&A. The system uses ChromaDB for vector storage, Anthropic Claude for response generation, and FastAPI for the web interface.

## Development Commands

### Docker (Recommended)

```bash
# Start the application with Docker
docker-compose up -d
# Or use the convenience script:
./docker-run.sh up

# Stop the application
docker-compose down
# Or:
./docker-run.sh down

# View logs
docker-compose logs -f
# Or:
./docker-run.sh logs

# Rebuild after code changes
./docker-run.sh rebuild

# Access the application:
# - Web UI: http://localhost:8000
# - API Docs: http://localhost:8000/docs
# - Health Check: http://localhost:8000/health
```

### Local Development with uv

```bash
# Install dependencies (NEVER use pip - always use uv)
uv sync

# Add new packages (NEVER use pip install)
uv add package_name
# Or for dev dependencies:
uv add --dev package_name

# Remove packages
uv remove package_name

# Run the application server locally
./run.sh
# Or manually (using uv to run the server):
cd backend && uv run uvicorn app:app --reload --port 8000

# Run any Python scripts (ALWAYS use uv run instead of python)
uv run script.py
# Or for module execution:
uv run -m module_name
```

## Important Notes

### Docker Deployment
- **Docker is the recommended way to run the application** for consistency and isolation
- The application uses `Dockerfile.simple` by default (can switch to `Dockerfile` for multi-stage build)
- ChromaDB data persists in a Docker volume named `chroma_data`
- Environment variables are loaded from `.env` file
- Health checks are configured for automatic container monitoring
- The application automatically loads course documents on startup

### Local Development
- **NEVER use `pip` for package management** - always use `uv add`, `uv remove`, `uv sync`
- **ALWAYS use `uv run` instead of `python`** for executing any Python code
- **The server is run with `uv run uvicorn`** not directly with uvicorn
- This project uses `uv` as the complete Python environment and package manager
- All Python commands should be prefixed with `uv run` to ensure correct environment
- Package dependencies are managed in `pyproject.toml`, not `requirements.txt`

## Git Commit Guidelines

- **NEVER include "Created by Claude", "Generated with Claude", or similar attributions in commit messages**
- Keep commit messages professional and focused on the changes made
- Follow conventional commit format when applicable

## Architecture Overview

### Core Components

The system follows a modular architecture with clear separation of concerns:

1. **RAGSystem** (`backend/rag_system.py`) - Main orchestrator that coordinates all components:
   - Manages document processing, vector storage, AI generation, and session handling
   - Implements the core query flow with tool-based search
   - Handles course document ingestion and metadata management

2. **VectorStore** (`backend/vector_store.py`) - ChromaDB-based vector storage:
   - Maintains two collections: `course_catalog` (metadata) and `course_content` (chunked content)
   - Implements semantic search with filtering by course name and lesson number
   - Uses SentenceTransformer embeddings for similarity search

3. **AIGenerator** (`backend/ai_generator.py`) - Claude API integration:
   - Manages tool-based interactions with Claude
   - Handles conversation context and tool execution
   - Uses a static system prompt optimized for educational content

4. **DocumentProcessor** (`backend/document_processor.py`) - Document parsing and chunking:
   - Extracts course metadata and content from various file formats
   - Chunks content with configurable size and overlap
   - Creates CourseChunk objects for vector storage

5. **SearchTools** (`backend/search_tools.py`) - Tool-based search implementation:
   - CourseSearchTool provides structured search interface for Claude
   - ToolManager coordinates tool registration and execution
   - Tracks sources from searches for citation

### Data Flow

1. **Document Ingestion**: Files → DocumentProcessor → Course/CourseChunk objects → VectorStore
2. **Query Processing**: User query → RAGSystem → AIGenerator (with tools) → SearchTool → VectorStore → Response
3. **Session Management**: Maintains conversation history per session for context-aware responses

### Key Design Decisions

- **Tool-based Search**: Claude uses a search tool rather than direct context injection, allowing more intelligent query routing
- **Dual Collection Strategy**: Separate collections for course metadata and content enable efficient filtering
- **Chunking with Overlap**: Configurable chunk size (1000 chars) and overlap (200 chars) preserve context
- **Session-based Context**: Optional session IDs maintain conversation history for follow-up questions

## Environment Setup

Required environment variable in `.env`:
```bash
ANTHROPIC_API_KEY=your_anthropic_api_key_here
```

## API Endpoints

- `POST /api/query` - Process a query with optional session_id
- `GET /api/courses` - Get course statistics and titles
- `GET /health` - Health check endpoint for container monitoring
- Static files served at root for frontend

## Directory Structure

```
.
├── backend/
│   ├── app.py              # FastAPI application and endpoints
│   ├── rag_system.py       # Main orchestrator
│   ├── vector_store.py     # ChromaDB integration
│   ├── ai_generator.py     # Claude API integration
│   ├── document_processor.py # Document parsing
│   ├── search_tools.py     # Tool-based search
│   ├── session_manager.py  # Conversation history
│   ├── models.py           # Data models
│   └── config.py           # Configuration
├── frontend/
│   └── index.html          # Web interface
├── docs/                   # Course documents directory
├── chroma_data/           # ChromaDB persistence
├── docker-compose.yml      # Docker orchestration configuration
├── Dockerfile.simple       # Simple single-stage Docker build (default)
├── Dockerfile             # Multi-stage optimized Docker build
├── docker-run.sh          # Convenience script for Docker operations
├── .dockerignore          # Files to exclude from Docker context
├── README-DOCKER.md       # Docker setup and usage documentation
└── .env                   # Environment variables (create from .env.example)
```

## Docker Commands Reference

The `docker-run.sh` script provides these commands:

| Command | Description |
|---------|-------------|
| `./docker-run.sh up` | Start services in detached mode |
| `./docker-run.sh down` | Stop services |
| `./docker-run.sh restart` | Restart services |
| `./docker-run.sh build` | Build Docker images |
| `./docker-run.sh rebuild` | Rebuild and restart services |
| `./docker-run.sh logs` | Show logs from all services |
| `./docker-run.sh status` | Show container status |
| `./docker-run.sh shell` | Open shell in container |
| `./docker-run.sh clean` | Remove all containers, volumes, and images |
| `./docker-run.sh test` | Test if application is healthy |
| `./docker-run.sh help` | Show help message |

## Path Handling

The application automatically detects and adjusts paths based on the environment:
- **Local development**: Uses relative paths (`../frontend`, `../docs`)
- **Docker environment**: Uses absolute paths (`/app/frontend`, `/app/docs`)
- Paths are configurable via environment variables: `FRONTEND_DIR`, `DOCS_DIR`