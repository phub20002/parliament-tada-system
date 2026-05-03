@echo off
setlocal enabledelayedexpansion

echo ========================================
echo  Parliament TADA - Auto Deploy Watcher
echo ========================================
echo.
echo This will watch your project files and auto-deploy when they change.
echo Press Ctrl+C to stop.
echo.

:watch
echo [%date% %time%] Watching for changes...

REM Check if files have changed
if not exist ".last_deploy" (
    echo .last_deploy file not found, creating...
    (
        echo.
    ) > .last_deploy
)

REM Monitor lib folder for changes
for /r "lib" %%f in (*) do (
    for /f %%a in ('powershell -NoProfile -Command "get-item '%%f' | select -ExpandProperty LastWriteTime"') do (
        for /f %%b in ('powershell -NoProfile -Command "get-item '.last_deploy' | select -ExpandProperty LastWriteTime"') do (
            if %%a gtr %%b (
                echo.
                echo [%date% %time%] Changes detected! Building and deploying...
                flutter build web --release
                firebase deploy
                echo [%date% %time%] Deployment complete!
                powershell -Command "get-date > '.last_deploy'"
            )
        )
    )
)

timeout /t 5
goto watch
