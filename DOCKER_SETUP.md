# Docker Setup for Fullstack Todo Application

## Prerequisites

- Docker and Docker Compose installed
- At least 4GB of RAM recommended for running all services

## Quick Start

1. Create a `.env` file in the root directory with the required environment variables:

```bash
BETTER_AUTH_SECRET=your-very-secure-random-string-here
```

2. Build and start the services:

```bash
docker-compose up -d
```

3. Access the applications:
   - Frontend: http://localhost:3000
   - Backend API: http://localhost:8000
   - Backend API Docs: http://localhost:8000/docs

## Services

- **PostgreSQL**: Database server on port 5432
- **Backend**: FastAPI application on port 8000
- **Frontend**: Next.js application on port 3000

## Troubleshooting

### Common Issues

1. **Backend fails to start with "BETTER_AUTH_SECRET environment variable is not set"**
   - Ensure you have created a `.env` file with the `BETTER_AUTH_SECRET` variable set

2. **Container name conflicts**
   - Run `docker-compose down` to stop existing containers, or remove conflicting containers manually

3. **Database connection errors**
   - The backend waits for the database to be healthy before starting, but if issues persist, check the database logs with `docker-compose logs postgres`

## Useful Commands

- View logs: `docker-compose logs [service-name]` (e.g., `docker-compose logs backend`)
- Stop services: `docker-compose down`
- Restart a specific service: `docker-compose restart [service-name]`
- View running containers: `docker-compose ps`