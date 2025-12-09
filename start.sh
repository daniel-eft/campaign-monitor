#!/bin/bash

# Campaign Monitor - Quick Start Script

set -e

echo "🚀 Campaign Monitor - Quick Start"
echo "=================================="
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

echo "✅ Docker and Docker Compose are installed"
echo ""

# Navigate to project directory
cd "$(dirname "$0")"

echo "📦 Starting services with Docker Compose..."
echo ""

# Start services
docker-compose up -d

echo ""
echo "⏳ Waiting for services to be ready..."
sleep 5

echo ""
echo "✅ Campaign Monitor is running!"
echo ""
echo "🌐 Application: http://localhost:4000"
echo "🗄️  Database: localhost:5432"
echo ""
echo "📝 Useful commands:"
echo "  - View logs: docker-compose logs -f app"
echo "  - Stop services: docker-compose down"
echo "  - Restart: docker-compose restart"
echo "  - Run tests: docker-compose run app mix test"
echo ""
echo "Happy monitoring! 🎉"
