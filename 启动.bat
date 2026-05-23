@echo off
chcp 65001 >nul 2>&1
title Q-Paw 便携版 - QwenPaw USB 启动器

:: ============================================
::  Q-Paw 便携版启动脚本 (Windows)
::  QwenPaw Portable USB Launcher
::  模型不默认下载，用户按需导入
:: ============================================

:: --- 获取U盘根目录（脚本所在目录） ---
set "USB_ROOT=%~dp0"
set "USB_ROOT=%USB_ROOT:~0,-1%"

:: --- 检查是否在U盘环境 ---
if not exist "%USB_ROOT%\python\python.exe" (
    echo.
    echo  [错误] 未检测到便携 Python 环境！
    echo  请先运行 setup.bat 完成初始化安装。
    echo.
    pause
    exit /b 1
)

:: --- 设置便携环境变量 ---
set "PYTHONHOME=%USB_ROOT%\python"
set "PYTHONPATH=%USB_ROOT%\python\Lib;%USB_ROOT%\python\Lib\site-packages;%USB_ROOT%\qwenpaw-packages"
set "PATH=%USB_ROOT%\python;%USB_ROOT%\python\Scripts;%PATH%"

:: --- 便携模式：所有数据和配置保存在U盘 ---
set "QP_DATA_DIR=%USB_ROOT%\data"
set "QP_CONFIG_DIR=%USB_ROOT%\config"
set "QP_MODELS_DIR=%USB_ROOT%\models"
set "QP_LOG_DIR=%USB_ROOT%\logs"
set "QP_PORTABLE_MODE=1"

:: --- 确保目录存在 ---
if not exist "%QP_DATA_DIR%" mkdir "%QP_DATA_DIR%"
if not exist "%QP_LOG_DIR%" mkdir "%QP_LOG_DIR%"
if not exist "%QP_MODELS_DIR%" mkdir "%QP_MODELS_DIR%"

:: --- 显示启动信息 ---
echo.
echo  ╔═══════════════════════════════════════════╗
echo  ║   Q-Paw 便携版  ·  QwenPaw USB Launcher  ║
echo  ║   千问小爪，随身携带                       ║
echo  ╚═══════════════════════════════════════════╝
echo.
echo  运行目录:  %USB_ROOT%
echo  Python:    %PYTHONHOME%\python.exe
echo  数据目录:  %QP_DATA_DIR%
echo  模型目录:  %QP_MODELS_DIR%
echo.

:: --- 检查模型目录 ---
set "HAS_MODEL=0"
if exist "%QP_MODELS_DIR%\*" (
    for /f %%a in ('dir /b "%QP_MODELS_DIR%" 2^>nul ^| find /c /v ""') do set "HAS_MODEL=%%a"
)
if "%HAS_MODEL%"=="0" (
    echo  [提示] 模型目录为空，当前将使用在线模式（需要网络）。
    echo         如需离线使用，请运行 "模型管理.bat" 导入或下载本地模型。
    echo.
)

:: --- 启动 QwenPaw ---
echo  正在启动 QwenPaw...
echo.

:: 优先使用桌面版
if exist "%USB_ROOT%\qwenpaw-desktop\QwenPaw.exe" (
    start "" "%USB_ROOT%\qwenpaw-desktop\QwenPaw.exe" --portable --data-dir="%QP_DATA_DIR%" --config-dir="%QP_CONFIG_DIR%" --models-dir="%QP_MODELS_DIR%"
    echo  桌面版已启动！
) else (
    :: 使用命令行版
    "%PYTHONHOME%\python.exe" -m qwenpaw --portable --data-dir="%QP_DATA_DIR%" --config-dir="%QP_CONFIG_DIR%" --models-dir="%QP_MODELS_DIR%"
)

echo.
pause
