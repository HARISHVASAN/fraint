@echo off
echo 🚀 Starting ACE Academy Backend...

REM Check if MongoDB is running
tasklist /FI "IMAGENAME eq mongod.exe" 2>NUL | find /I /N "mongod.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo ✅ MongoDB is running
) else (
    echo ⚠️  MongoDB is not running. Please start MongoDB first.
    echo    You can start it with: mongod
    echo    Or use Docker: docker run -d -p 27017:27017 --name mongodb mongo:7.0
    pause
    exit /b 1
)

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  Python is not installed. Please install Python 3.8+ first.
    pause
    exit /b 1
)

REM Install Python dependencies if requirements.txt exists
if exist "requirements.txt" (
    echo 📦 Installing Python dependencies...
    pip install -r requirements.txt
)

REM Install Node.js dependencies
echo 📦 Installing Node.js dependencies...
npm install

REM Seed the database if it's empty
echo 🌱 Seeding database...
npm run seed

REM Start the development server
echo 🎯 Starting development server...
npm run dev


