@echo off
setlocal
cd /d "%~dp0"
title PlatformOps launcher

echo === PlatformOps: starting the full stack with Docker Compose ===
echo.

where docker >nul 2>&1
if errorlevel 1 (
  echo [X] Docker is not installed or not on PATH.
  echo     Install Docker Desktop from https://www.docker.com/products/docker-desktop/ and run this file again.
  goto :end
)

docker info >nul 2>&1
if errorlevel 1 (
  echo [X] Docker is installed but not running.
  echo     Start Docker Desktop, wait until it says "Engine running", then run this file again.
  goto :end
)

if not exist ".env" (
  copy ".env.example" ".env" >nul
  echo [i] Created .env from .env.example
)

echo [i] Building and starting postgres, backend and frontend. The first run takes several minutes...
docker compose up -d --build
if errorlevel 1 (
  echo.
  echo [X] docker compose failed. Scroll up for the error, or run: docker compose logs
  goto :end
)

echo.
docker compose ps
echo.
echo [OK] PlatformOps is up.
echo      App:      http://localhost
echo      Swagger:  http://localhost:8081/swagger-ui.html
echo      Login:    admin@platformops.dev / Admin@12345
echo      To stop:  docker compose stop
start "" http://localhost

:end
echo.
pause
