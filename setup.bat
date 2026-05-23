@echo off
chcp 65001 >nul 2>&1
title Q-Paw 初始化安装

:: ============================================
::  Q-Paw 初始化安装脚本 (Windows)
::  自动下载便携 Python + 安装 QwenPaw 依赖
::  模型不默认下载
:: ============================================

set "USB_ROOT=%~dp0"
set "USB_ROOT=%USB_ROOT:~0,-1%"

echo.
echo  ╔═══════════════════════════════════════════╗
echo  ║   Q-Paw 初始化安装                        ║
echo  ║   正在准备便携运行环境...                   ║
echo  ╚═══════════════════════════════════════════╝
echo.

:: --- 第一步：检查 Python Embedded ---
echo  [1/4] 检查便携 Python 环境...
if exist "%USB_ROOT%\python\python.exe" (
    echo  ✓ 便携 Python 已存在，跳过下载。
) else (
    echo  正在下载 Python Embedded...
    mkdir "%USB_ROOT%\python" 2>nul

    :: 下载 Python 3.11 Embedded (轻量版)
    curl -L -o "%USB_ROOT%\python-3.11.9-embed-amd64.zip" "https://www.python.org/ftp/python/3.11.9/python311.zip" 2>nul
    if errorlevel 1 (
        echo  [提示] 自动下载失败，请手动操作：
        echo  1. 访问 https://www.python.org/downloads/windows/
        echo  2. 下载 "Windows embeddable package (64-bit)" Python 3.11
        echo  3. 解压到 %USB_ROOT%\python\ 目录
        echo.
        pause
        exit /b 1
    )

    echo  正在解压 Python...
    powershell -Command "Expand-Archive -Path '%USB_ROOT%\python-3.11.9-embed-amd64.zip' -DestinationPath '%USB_ROOT%\python' -Force"
    del "%USB_ROOT%\python-3.11.9-embed-amd64.zip"

    :: 启用 pip (修改 python311._pth 文件)
    echo  正在配置 pip 支持...
    (
        echo python311.zip
        echo .
        echo Lib
        echo Lib\site-packages
        echo import site
    ) > "%USB_ROOT%\python\python311._pth"

    :: 安装 pip
    echo  正在安装 pip...
    curl -L -o "%USB_ROOT%\python\get-pip.py" "https://bootstrap.pypa.io/get-pip.py"
    "%USB_ROOT%\python\python.exe" "%USB_ROOT%\python\get-pip.py"
    del "%USB_ROOT%\python\get-pip.py"

    echo  ✓ 便携 Python 安装完成。
)
echo.

:: --- 第二步：安装 QwenPaw 及依赖 ---
echo  [2/4] 安装 QwenPaw 及依赖...
if exist "%USB_ROOT%\python\Scripts\qwenpaw.exe" (
    echo  ✓ QwenPaw 已安装，跳过。
) else (
    "%USB_ROOT%\python\python.exe" -m pip install qwenpaw --target "%USB_ROOT%\qwenpaw-packages" -i https://mirrors.aliyun.com/pypi/simple/
    if errorlevel 1 (
        echo  [错误] QwenPaw 安装失败！请检查网络连接。
        pause
        exit /b 1
    )
    echo  ✓ QwenPaw 安装完成。
)
echo.

:: --- 第三步：创建目录结构 ---
echo  [3/4] 创建便携目录结构...
mkdir "%USB_ROOT%\data" 2>nul
mkdir "%USB_ROOT%\config" 2>nul
mkdir "%USB_ROOT%\models" 2>nul
mkdir "%USB_ROOT%\logs" 2>nul
mkdir "%USB_ROOT%\scripts" 2>nul
echo  ✓ 目录创建完成。
echo.

:: --- 第四步：初始化配置 ---
echo  [4/4] 生成便携配置文件...
if not exist "%USB_ROOT%\config\portable.env" (
    (
        echo # Q-Paw 便携模式配置
        echo QP_PORTABLE_MODE=1
        echo QP_DATA_DIR=%USB_ROOT%\data
        echo QP_CONFIG_DIR=%USB_ROOT%\config
        echo QP_MODELS_DIR=%USB_ROOT%\models
        echo QP_LOG_DIR=%USB_ROOT%\logs
        echo # 模型设置：online=在线模式, local=本地模式
        echo QP_MODEL_MODE=online
    ) > "%USB_ROOT%\config\portable.env"
    echo  ✓ 配置文件已生成。
) else (
    echo  ✓ 配置文件已存在，跳过。
)
echo.

:: --- 完成 ---
echo  ╔═══════════════════════════════════════════╗
echo  ║   安装完成！                               ║
echo  ║   双击 "启动.bat" 即可使用 QwenPaw         ║
echo  ║   运行 "模型管理.bat" 可下载/导入本地模型    ║
echo  ╚═══════════════════════════════════════════╝
echo.
echo  [提示] 当前为在线模式（需要网络连接使用AI）。
echo         如需离线使用，请运行 "模型管理.bat" 下载本地模型。
echo.
pause
