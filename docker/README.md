# SkyPortal Docker Setup

This directory contains Docker configuration for running SkyPortal in both production and development environments.

## Directory Structure

```
docker/
├── Dockerfile.prod      # Production Dockerfile (multi-stage build)
├── Dockerfile.dev       # Development Dockerfile (extends production)
├── docker-compose.yml   # Docker Compose configuration
├── .dockerignore        # Files to ignore when building Docker images
└── README.md            # This file
```

## Quick Start

### Production Setup (Simple Version)

```bash
# Build and start using the simple Dockerfile
cd skyportal-app/docker
docker compose build web
docker compose up -d web db

# OR build and run in one command:
docker compose up -d --build web db

# Access the application
# Web interface: http://localhost:9000
# All queue ports are exposed as specified in the compose file
```

### Development Setup

```bash
# Build and start development environment
cd skyportal-app/docker
docker compose build web-dev
docker compose up -d web-dev db

# OR build and run in one command:
docker compose up -d --build web-dev db

# Access the application
# Web interface: http://localhost:9000
# VSCode Server: http://localhost:8000 (password: skyportal123)
# Debugpy: localhost:5678 (for PyCharm/VSCode debugging)
```

## Remote Development

### VSCode Remote Development

1. Start the development container: `docker-compose up -d web-dev db`
2. Connect to VSCode server: http://localhost:8000
3. Password: `skyportal123`
4. You can now edit files directly in the browser with full VSCode functionality

### PyCharm Remote Development

1. Start the development container: `docker-compose up -d web-dev db`
2. Configure PyCharm to connect to the debugpy server on port 5678
3. Set breakpoints and debug your application remotely

## Configuration

### Environment Variables

You can customize the setup using environment variables:

- `SKYPORTAL_UID`: User ID (default: 1000)
- `SKYPORTAL_GID`: Group ID (default: 1000)
- `CODESERVER_PASSWORD`: VSCode server password (default: skyportal123)

### Ports

**Production and Development:**
- Web interface: 9000 → 5000
- Additional web port: 9001 → 5001
- Facility queue: 64510
- Notification queue: 64610
- Observation plan queue: 64710
- TNS retrieval queue: 64810
- Sharing service submission queue: 64812

**Development Only:**
- VSCode Server: 8000
- Debugpy: 5678

### Database

- PostgreSQL 14.4
- Host: `db` (internal) or `localhost:5432` (external)
- User: `skyportal`
- Password: `password`
- Database: `skyportal`

## Building Images

### Production Image

```bash
docker build -t skyportal/web:prod -f docker/Dockerfile.prod .
```

### Development Image

```bash
docker build -t skyportal/web:dev -f docker/Dockerfile.dev .
```

## Makefile Compatibility

The Docker setup maintains full compatibility with the existing Makefile workflow:

- `make run` is used as the entrypoint in production
- `make run` is used as the entrypoint in development
- All Makefile targets should work as expected within the container

## Database Initialization

The first time you start the containers, you'll need to initialize the database:

```bash
# Enter the running container
docker exec -it skyportal-web-prod bash

# Initialize the database
make db_init
```

## Volumes

The following volumes are used for persistent data:

- `dbdata`: PostgreSQL database files
- `thumbnails`: Image thumbnails
- `persistentdata`: Persistent application data
- `logs`: Application logs

## NGINX Configuration (Optional)

If you want to use NGINX as a reverse proxy:

```bash
# Start with NGINX
docker-compose up -d web db nginx

# You'll need to provide nginx.conf and sites-enabled configurations
# in the parent directory
```

## Troubleshooting

### Common Issues

**Port conflicts:**
```bash
# Check for running containers
docker ps

# Stop conflicting containers
docker stop <container_name>
```

**Database connection issues:**
```bash
# Check if database is healthy
docker-compose ps

# View database logs
docker logs skyportal-postgres
```

**Application not starting:**
```bash
# View application logs
docker logs skyportal-web-prod

# Enter container for debugging
docker exec -it skyportal-web-prod bash
```

## Cleanup

```bash
# Stop all containers
docker-compose down

# Remove volumes (WARNING: this will delete all data)
docker-compose down -v
```

## Customization

To customize the setup:

1. Modify `docker.yaml` for application configuration
2. Update environment variables in `docker-compose.yml`
3. Adjust port mappings as needed
4. Modify the Dockerfiles for additional dependencies

## Security Notes

- Change the default VSCode password in production
- Use proper secrets management for database credentials
- Consider using Docker secrets for sensitive data
- Update the debugpy password for remote debugging
