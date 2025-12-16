#!/bin/bash

# Diabetes Tracker - Complete Startup Script
# Starts both Backend and Frontend

echo "🏥 Diabetes Tracker - Starting Application"
echo "=========================================="

PROJECT_DIR="/Users/ahmedgahbiche/Desktop/studyz/eniso/sem1/projet semestriel/diabete"
BACKEND_DIR="$PROJECT_DIR/back/diabete"
FRONTEND_DIR="$PROJECT_DIR/front"
VENV_PYTHON="$PROJECT_DIR/.venv/bin/python"

# Kill any existing processes on ports
echo "🔧 Cleaning up old processes..."
lsof -ti:8002 | xargs kill -9 2>/dev/null || true
sleep 1

# Start Backend
echo "🚀 Starting Backend on http://127.0.0.1:8002..."
cd "$BACKEND_DIR" || exit 1
"$VENV_PYTHON" manage.py runserver 127.0.0.1:8002 &
BACKEND_PID=$!
echo "✅ Backend started (PID: $BACKEND_PID)"

# Wait for backend to be ready
sleep 3

# Start Frontend
echo "🚀 Starting Flutter Frontend..."
cd "$FRONTEND_DIR" || exit 1
flutter run -d macos &
FRONTEND_PID=$!
echo "✅ Frontend started (PID: $FRONTEND_PID)"

echo ""
echo "=========================================="
echo "✨ Application is running!"
echo "=========================================="
echo "Backend:  http://127.0.0.1:8002"
echo "Frontend: Check your macOS window"
echo ""
echo "Press Ctrl+C to stop all services"
echo "=========================================="

# Wait for both processes
wait $BACKEND_PID $FRONTEND_PID
