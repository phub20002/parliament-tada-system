cd C:\Users\user\parliament_tada_system
$file = "C:\Users\user\parliament_tada_system\build\windows\x64\cmake_install.cmake"
(Get-Content $file) -replace 'set\(CMAKE_INSTALL_PREFIX "C:/Program Files[^"]*"\)', 'set(CMAKE_INSTALL_PREFIX "C:/Users/user/parliament_tada_system/build/install")' | Set-Content $file
flutter build windows
Copy-Item "C:\Users\user\parliament_tada_system\build\windows\x64\runner\Release\parliament_tada_system.exe" "C:\Users\user\parliament_tada_system\build\windows\x64\install\parliament_tada_system.exe" -Force
Start-Process "C:\Users\user\parliament_tada_system\build\windows\x64\install\parliament_tada_system.exe"
