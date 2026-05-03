@echo off
echo ========================================
echo  Parliament TADA System - Deploy Script
echo ========================================
echo.

echo Building production version...
flutter build web --release --no-wasm-dry-run

if %errorlevel% neq 0 (
    echo Build failed! Please check for errors.
    pause
    exit /b 1
)

echo.
echo Build successful! Ready for deployment.
echo.
echo Deployment options:
echo 1. Firebase Hosting (recommended)
echo 2. Vercel
echo 3. Netlify
echo 4. GitHub Pages
echo.
echo For Firebase deployment:
echo   npm install -g firebase-tools
echo   firebase login
echo   firebase init hosting
echo   firebase deploy
echo.
echo Build files are in: build\web
echo.

pause