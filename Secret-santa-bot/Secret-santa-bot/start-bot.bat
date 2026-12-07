@echo off
chcp 65001 >nul
title Secret Santa Bot
cd /d "%~dp0"

if not exist index.js goto :wrong_folder

rem ===== 1. Node.js (нужна версия 18 или 20) =====
where node >nul 2>nul || goto :portable
for /f "tokens=1 delims=v." %%a in ('node -v') do set NODEMAJOR=%%a
if "%NODEMAJOR%"=="18" goto :node_ready
if "%NODEMAJOR%"=="20" goto :node_ready

:portable
set "PNODE=%~dp0node-portable"
if exist "%PNODE%\node.exe" goto :use_portable
echo Подходящий Node.js не найден. Скачиваю Node.js 20 в папку бота (около 30 МБ)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest 'https://nodejs.org/dist/v20.18.1/node-v20.18.1-win-x64.zip' -OutFile 'node.zip'; Expand-Archive -Force 'node.zip' 'node-tmp'; Move-Item 'node-tmp\node-v20.18.1-win-x64' 'node-portable'; Remove-Item 'node.zip','node-tmp' -Recurse -Force"
if not exist "%PNODE%\node.exe" goto :node_fail

:use_portable
set "PATH=%PNODE%;%PATH%"

:node_ready
echo Node.js:
node -v

rem ===== 2. Зависимости =====
if exist node_modules goto :deps_ok
echo.
echo Устанавливаю зависимости (npm install)...
call npm install
if errorlevel 1 goto :npm_fail

:deps_ok

rem ===== 3. Токен =====
if exist .env goto :run
echo.
echo Токен бота: Discord Developer Portal - ваше приложение - Bot - Reset Token
set "TOKEN="
set /p TOKEN=Вставьте токен и нажмите Enter: 
if "%TOKEN%"=="" goto :no_token
>.env echo TOKEN=%TOKEN%
>>.env echo PREFIX=!
echo Файл .env создан.

rem ===== 4. Запуск =====
:run
echo.
echo Запускаю бота. Чтобы остановить, закройте это окно.
:loop
call node index.js
echo.
echo Бот остановился. Перезапуск через 10 секунд (закройте окно, чтобы выйти)...
echo Если токен неверный, закройте окно, удалите файл .env и запустите заново.
timeout /t 10 /nobreak >nul
goto :loop

:wrong_folder
echo Положите этот файл в папку бота (рядом с index.js) и запустите снова.
pause
exit /b 1

:node_fail
echo Не удалось скачать Node.js. Проверьте интернет или установите Node.js 20 вручную:
echo https://nodejs.org/dist/v20.18.1/node-v20.18.1-x64.msi
pause
exit /b 1

:npm_fail
echo Ошибка при установке зависимостей. Удалите папку node_modules и запустите файл снова.
pause
exit /b 1

:no_token
echo Токен не введён. Запустите файл снова.
pause
exit /b 1
