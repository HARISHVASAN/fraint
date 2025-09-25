#!/bin/bash

# ACE Academy Backend Startup Script

echo "🚀 Starting ACE Academy Backend..."

# Check if MongoDB is running
if ! pgrep -x "mongod" > /dev/null; then
    echo "⚠️  MongoDB is not running. Please start MongoDB first."
    echo "   You can start it with: mongod"
    echo "   Or use Docker: docker run -d -p 27017:27017 --name mongodb mongo:7.0"
    exit 1
fi

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo "⚠️  Python 3 is not installed. Please install Python 3.8+ first."
    exit 1
fi

# Install Python dependencies if requirements.txt exists
if [ -f "requirements.txt" ]; then
    echo "📦 Installing Python dependencies..."
    pip3 install -r requirements.txt
fi

# Install Node.js dependencies
echo "📦 Installing Node.js dependencies..."
npm install

# Seed the database if it's empty
echo "🌱 Seeding database..."
npm run seed

# Start the development server
echo "🎯 Starting development server..."
npm run dev


