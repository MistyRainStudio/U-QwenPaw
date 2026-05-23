@echo off
chcp 65001 >nul 2>&1
title Q-Paw 清理工具

:: ============================================
::  Q-Paw 清理工具
::  清理缓存和日志，释放U盘空间
:: ============================================

set "USB_ROOT=%~dp0"
set "USB_ROOT=%USB_ROOT:~0,-1%"

echo.
echo  ╔═══════════════════════════════════════════╗
echo  ║   Q-Paw 清理工具                          ║
echo  ╚═══════════════════════════════════════════╝
echo.
echo  请选择清理项目:
echo.
echo    1. 清理日志文件 (logs/)
echo    2. 清理 Python 缓存 (__pycache__, *.pyc)
echo    3. 清理 pip 缓存
echo    4. 清理临时文件
echo    5. 全部清理（以上所有）
echo    0. 退出
echo.
set /p "CHOICE=  请输入选项: "

if "%CHOICE%"=="1" (
    echo  正在清理日志...
    del /Q "%USB_ROOT%\logs\*" 2>nul
    echo  ✓ 日志已清理。
)
if "%CHOICE%"=="2" (
    echo  正在清理 Python 缓存...
    for /d /r "%USB_ROOT%" %%i in (__pycache__) do (
        rd /S /Q "%%i" 2>nul
    )
    del /S /Q "%USB_ROOT%\*.pyc" 2>nul
    echo  ✓ Python 缓存已清理。
)
if "%CHOICE%"=="3" (
    echo  正在清理 pip 缓存...
    if exist "%USB_ROOT%\python\Scripts\pip.exe" (
        "%USB_ROOT%\python\Scripts\pip.exe" cache purge 2>nul
    )
    rd /S /Q "%USB_ROOT%\python\pip-cache" 2>nul
    echo  ✓ pip 缓存已清理。
)
if "%CHOICE%"=="4" (
    echo  正在清理临时文件...
    del /Q "%USB_ROOT%\*.tmp" 2>nul
    del /Q "%USB_ROOT%\*.log" 2>nul
    rd /S /Q "%USB_ROOT%\temp" 2>nul
    echo  ✓ 临时文件已清理。
)
if "%CHOICE%"=="5" (
    echo  正在执行全部清理...
    del /Q "%USB_ROOT%\logs\*" 2>nul
    for /d /r "%USB_ROOT%" %%i in (__pycache__) do rd /S /Q "%%i" 2>nul
    del /S /Q "%USB_ROOT%\*.pyc" 2>nul
    if exist "%USB_ROOT%\python\Scripts\pip.exe" (
        "%USB_ROOT%\python\Scripts\pip.exe" cache purge 2>nul
    )
    del /Q "%USB_ROOT%\*.tmp" 2>nul
    del /Q "%USB_ROOT%\*.log" 2>nul
    echo  ✓ 全部清理完成。
)
echo.
pause
