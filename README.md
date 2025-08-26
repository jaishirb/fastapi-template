# ShadAI Monolith

A FastAPI-based monolithic application with PostgreSQL, Redis, Celery, and Nginx, all containerized with Docker Compose.

## Architecture

The application consists of the following services:

- **FastAPI App**: Main web application with health endpoints
- **PostgreSQL**: Database for persistent data storage
- **Redis**: Message broker for Celery tasks and caching
- **Celery Worker**: Background task processing
- **Celery Beat**: Periodic task scheduler
- **Nginx**: Reverse proxy and load balancer

## Tech Stack

- **Backend**: FastAPI with Python 3.13
- **Database**: PostgreSQL 16 with SQLModel ORM
- **Task Queue**: Celery with Redis broker
- **Migration**: Alembic for database migrations
- **Containerization**: Docker & Docker Compose
- **Package Management**: uv (ultra-fast Python package installer)

## Project Structure

```
shadai-monolith/
├── app/
│   ├── __init__.py
│   ├── main.py              # FastAPI application
│   ├── models.py            # SQLModel database models
│   ├── database.py          # Database connection and session
│   ├── celery.py            # Celery configuration
│   ├── tasks.py             # Celery tasks
│   └── sessions/
│       └── models.py        # Additional models
├── alembic/                 # Database migrations
│   ├── versions/            # Migration files
│   └── env.py              # Alembic environment config
├── docker-compose.yml       # Main compose configuration
├── base.yml                 # Base service definitions
├── Dockerfile              # Application container image
├── nginx.conf              # Nginx configuration
├── Makefile                # Development commands
├── pyproject.toml          # Python dependencies
├── alembic.ini             # Alembic configuration
└── .env.example            # Environment variables template
```

## Quick Start

### 1. Environment Setup

Copy the environment template and configure:
```bash
cp .env.example .env
```

Edit `.env` with your preferred values:
```env
DATABASE_URL=postgresql://shadai:shadai123@db:5432/shadai
REDIS_URL=redis://redis:6379/0
POSTGRES_DB=shadai
POSTGRES_USER=shadai
POSTGRES_PASSWORD=shadai123
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
```

### 2. Start the Application

```bash
# Build and start all services
make up

# View logs
make logs

# Check service status
docker compose ps
```

The application will be available at:
- **Web App**: http://localhost:8000
- **Health Check**: http://localhost:8000/health
- **Database**: localhost:5432
- **Redis**: localhost:6379

### 3. Database Migrations

Create and apply your first migration:
```bash
# Create a new migration
make migration MSG="Initial user model"

# Apply migrations
make migrate

# Rollback last migration (if needed)
make rollback
```

## Available Commands

### Docker Operations
- `make up` - Start all services
- `make down` - Stop services and clean up (removes db data and migrations)
- `make build` - Build Docker images
- `make logs` - Show service logs
- `make shell` - Access app container shell

### Database Migrations
- `make migration MSG="description"` - Create new migration
- `make migrate` - Apply pending migrations
- `make rollback` - Rollback last migration
- `make reset-db` - Reset database completely

### Local Development (without containers)
- `make local-migration MSG="description"` - Create migration locally
- `make local-migrate` - Apply migrations locally
- `make local-rollback` - Rollback locally

## Development

### Adding New Models

1. Create your SQLModel in `app/models.py`:
```python
from sqlmodel import SQLModel, Field
from typing import Optional

class Product(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    name: str = Field(index=True)
    price: float
    description: Optional[str] = None
```

2. Import the model in `alembic/env.py`:
```python
from app.models import User, Product  # Add new models here
```

3. Create and apply migration:
```bash
make migration MSG="Add product model"
make migrate
```

### Adding Celery Tasks

Add tasks to `app/tasks.py`:
```python
from .celery import app

@app.task
def process_data(data: dict):
    # Your task logic here
    return {"status": "completed", "data": data}
```

### API Development

Add new endpoints to `app/main.py`:
```python
@app.get("/api/products")
async def get_products():
    # Your endpoint logic
    return {"products": []}
```

## Configuration

### Environment Variables

The application uses the following environment variables:

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_URL` | PostgreSQL connection string | `postgresql://shadai:shadai123@db:5432/shadai` |
| `REDIS_URL` | Redis connection string | `redis://redis:6379/0` |
| `POSTGRES_DB` | Database name | `shadai` |
| `POSTGRES_USER` | Database user | `shadai` |
| `POSTGRES_PASSWORD` | Database password | `shadai123` |
| `POSTGRES_HOST` | Database host | `localhost` |
| `POSTGRES_PORT` | Database port | `5432` |

### Docker Compose Services

#### App Service
- **Port**: 8000:80 (via Nginx)
- **Volumes**: 
  - `./app:/app/app` (hot reload)
  - `./alembic:/app/alembic` (migrations)
  - `./alembic.ini:/app/alembic.ini` (config)

#### Database Service
- **Port**: 5432:5432
- **Volumes**: `./db-data:/var/lib/postgresql/data/`
- **Note**: Data is removed on `make down`

#### Redis Service
- **Port**: 6379:6379
- **No persistent volumes** (ephemeral)

## Troubleshooting

### Common Issues

1. **Migration errors**: Make sure all models are imported in `alembic/env.py`
2. **Database connection**: Verify PostgreSQL container is running and env vars are correct
3. **Celery import errors**: Ensure the celery module name matches in `base.yml`
4. **Port conflicts**: Check if ports 8000, 5432, or 6379 are already in use

### Logs and Debugging

```bash
# View all service logs
make logs

# View specific service logs
docker compose logs app
docker compose logs postgres
docker compose logs worker

# Access container shell for debugging
make shell
```

### Reset Everything

To start completely fresh:
```bash
make down  # Stops containers, removes db data and migrations
make up    # Start fresh
make migration MSG="Initial migration"
make migrate
```

## Production Considerations

This setup is for development. For production:

1. **Security**: Change default passwords and use secrets management
2. **Persistence**: Configure proper volume management for PostgreSQL
3. **Scaling**: Consider separating services across multiple containers/hosts
4. **Monitoring**: Add logging, metrics, and health checks
5. **SSL/TLS**: Configure HTTPS in Nginx
6. **Environment**: Use production-grade environment variables

## License

MIT License - see [LICENSE](LICENSE) file for details.

This project is free to use, modify, and distribute for any purpose.