# Hospital Project — Docker & CI/CD

This repository contains a Spring Boot backend (`hospital_backend`) and a Vite React frontend (`hospital_frontend`).

What I added:
- `hospital_frontend/Dockerfile` — multi-stage build, served with nginx
- `hospital_backend/.dockerignore` and `hospital_frontend/.dockerignore`
- `docker-compose.yml` — brings up backend, frontend and a MySQL instance for local testing
- `.github/workflows/ci-cd.yml` — builds backend and frontend, builds Docker images and pushes to GHCR and optionally Docker Hub

Quick local steps

1. Build and run with docker-compose (requires Docker):

```powershell
docker compose up --build
```

2. Backend will be available on http://localhost:8081 and frontend on http://localhost:5173

Note: docker-compose maps the container MySQL port 3306 to host port **3307** to avoid conflicts with a local MySQL server. The compose file uses `MYSQL_ROOT_PASSWORD=6384` to match the backend environment variable. Change these values in `docker-compose.yml` and the backend env if you prefer different settings.

If you want to free host port 3306 instead and map container 3306 to host 3306, find and stop the process using port 3306 (PowerShell):

```powershell
# Find the owning process for port 3306
Get-Process -Id (Get-NetTCPConnection -LocalPort 3306).OwningProcess

# Or list listening processes and filter
netstat -aon | findstr :3306
# Then stop the process (replace <PID> with the actual PID)
Stop-Process -Id <PID> -Force
```


Cloning original upstream repos

If you want to work from the upstream repositories referenced in the deployment task, clone them:

```powershell
git clone https://github.com/santhoshredy6384/InsemBackend.git hospital_backend
git clone https://github.com/santhoshredy6384/InsemFrontend.git hospital_frontend
```

Local dev notes

- To run the frontend locally (not in Docker) and talk to backend at http://localhost:8081:

```powershell
cd hospital_frontend
npm ci
npm run dev -- --port 5173
```

Docker notes for frontend

- Frontend image uses the `serve` npm package (Node-based static server) to avoid nginx/apache. It exposes port `5173` inside the container and docker-compose maps it to host `5173`.

Compose now builds directly from the upstream GitHub repositories you provided. The `docker-compose.yml` build contexts point at:

- Backend: `https://github.com/santhoshredy6384/InsemBackend.git#main`
- Frontend: `https://github.com/santhoshredy6384/InsemFrontend.git#main`

This allows the compose command to fetch the latest source from those repos and build images locally.

Commands to build and run (from repository root):

```powershell
docker compose pull --ignore-pull-failures
docker compose up --build
```

CI notes

- The workflow uses `GITHUB_TOKEN` (available by default) to push images to GitHub Container Registry under `ghcr.io/${{ github.repository_owner }}`. No additional secrets required for GHCR pushes.
- To push to Docker Hub as well, set repository secrets `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`.

If you'd like, I can also:
- Add healthchecks and wait-for scripts to ensure services start in order
- Add a small Makefile to simplify local dev commands
- Configure the backend to read DB connection from environment variables (if not already)
