@echo off
chcp 65001 >nul 2>&1
title Q-Paw 模型管理器

:: ============================================
::  Q-Paw 模型管理器 (Windows)
::  可选下载 / 导入本地模型
::  模型不默认下载，用户按需操作
:: ============================================

set "USB_ROOT=%~dp0"
set "USB_ROOT=%USB_ROOT:~0,-1%"
set "PYTHONHOME=%USB_ROOT%\python"
set "PYTHONPATH=%USB_ROOT%\python\Lib;%USB_ROOT%\python\Lib\site-packages;%USB_ROOT%\qwenpaw-packages"
set "PATH=%USB_ROOT%\python;%USB_ROOT%\python\Scripts;%PATH%"
set "QP_MODELS_DIR=%USB_ROOT%\models"

:MENU
echo.
echo  ╔═══════════════════════════════════════════╗
echo  ║   Q-Paw 模型管理器                        ║
echo  ║   千问小爪 · 模型按需导入                   ║
echo  ╚═══════════════════════════════════════════╝
echo.
echo  当前模型目录: %QP_MODELS_DIR%
echo.

:: 显示已安装的模型
echo  [已安装模型]
set "MODEL_COUNT=0"
if exist "%QP_MODELS_DIR%\*" (
    for /f %%a in ('dir /b "%QP_MODELS_DIR%" 2^>nul ^| find /c /v ""') do set "MODEL_COUNT=%%a"
)
if "%MODEL_COUNT%"=="0" (
    echo    (空) 暂无本地模型，当前使用在线模式
) else (
    dir /b "%QP_MODELS_DIR%"
)
echo.
echo  ──────────────────────────────────────────
echo  请选择操作:
echo.
echo    1. 从网络下载模型（推荐 QwenPaw-Flash-2B）
echo    2. 从本地文件导入模型
echo    3. 删除已安装模型
echo    4. 切换在线/离线模式
echo    5. 查看磁盘空间
echo    0. 退出
echo.
set /p "CHOICE=  请输入选项: "

if "%CHOICE%"=="1" goto DOWNLOAD
if "%CHOICE%"=="2" goto IMPORT
if "%CHOICE%"=="3" goto DELETE
if "%CHOICE%"=="4" goto SWITCH_MODE
if "%CHOICE%"=="5" goto DISK_INFO
if "%CHOICE%"=="0" exit /b 0
goto MENU

:DOWNLOAD
echo.
echo  ─── 下载模型 ───
echo.
echo  可选模型:
echo.
echo    1. QwenPaw-Flash-2B  (约 4GB, 推荐离线使用)
echo    2. Qwen2.5-7B-Instruct  (约 15GB, 效果更好)
echo    3. Qwen2.5-3B-Instruct  (约 6GB, 平衡选择)
echo    4. 自定义模型（输入 HuggingFace/ModelScope 链接）
echo    0. 返回
echo.
set /p "MODEL_CHOICE=  请选择模型: "

if "%MODEL_CHOICE%"=="1" (
    echo.
    echo  正在从 ModelScope 下载 QwenPaw-Flash-2B...
    echo  文件较大，请耐心等待。
    echo.
    "%PYTHONHOME%\python.exe" -m qwenpaw models download --name QwenPaw-Flash-2B --output "%QP_MODELS_DIR%\QwenPaw-Flash-2B" 2>nul
    if errorlevel 1 (
        echo  [备选] 尝试使用 modelscope CLI 下载...
        "%PYTHONHOME%\python.exe" -m modelscope download --model AgentScope/QwenPaw-Flash-2B --local_dir "%QP_MODELS_DIR%\QwenPaw-Flash-2B"
    )
) else if "%MODEL_CHOICE%"=="2" (
    echo.
    echo  正在下载 Qwen2.5-7B-Instruct...
    "%PYTHONHOME%\python.exe" -m modelscope download --model Qwen/Qwen2.5-7B-Instruct --local_dir "%QP_MODELS_DIR%\Qwen2.5-7B-Instruct"
) else if "%MODEL_CHOICE%"=="3" (
    echo.
    echo  正在下载 Qwen2.5-3B-Instruct...
    "%PYTHONHOME%\python.exe" -m modelscope download --model Qwen/Qwen2.5-3B-Instruct --local_dir "%QP_MODELS_DIR%\Qwen2.5-3B-Instruct"
) else if "%MODEL_CHOICE%"=="4" (
    set /p "CUSTOM_URL=  请输入模型链接: "
    set /p "CUSTOM_NAME=  请输入模型名称: "
    echo  正在下载 %CUSTOM_NAME%...
    "%PYTHONHOME%\python.exe" -m modelscope download --model %CUSTOM_URL% --local_dir "%QP_MODELS_DIR%\%CUSTOM_NAME%"
) else (
    goto MENU
)

echo.
echo  ✓ 下载完成！
echo.
pause
goto MENU

:IMPORT
echo.
echo  ─── 导入本地模型 ───
echo.
echo  请选择模型文件所在位置:
echo.
set /p "IMPORT_PATH=  模型目录路径: "

if not exist "%IMPORT_PATH%" (
    echo  [错误] 路径不存在: %IMPORT_PATH%
    pause
    goto MENU
)

set /p "IMPORT_NAME=  模型名称(用于显示): "

echo  正在复制模型文件...
xcopy /E /I /Q "%IMPORT_PATH%" "%QP_MODELS_DIR%\%IMPORT_NAME%"

echo.
echo  ✓ 导入完成！
echo.
pause
goto MENU

:DELETE
echo.
echo  ─── 删除模型 ───
echo.
echo  已安装模型:
dir /b "%QP_MODELS_DIR%"
echo.
set /p "DEL_NAME=  请输入要删除的模型名称: "

if exist "%QP_MODELS_DIR%\%DEL_NAME%" (
    rmdir /S /Q "%QP_MODELS_DIR%\%DEL_NAME%"
    echo  ✓ 已删除 %DEL_NAME%
) else (
    echo  [错误] 模型不存在: %DEL_NAME%
)
echo.
pause
goto MENU

:SWITCH_MODE
echo.
echo  ─── 切换运行模式 ───
echo.
:: 读取当前模式
findstr /C:"QP_MODEL_MODE=online" "%USB_ROOT%\config\portable.env" >nul
if not errorlevel 1 (
    echo  当前: 在线模式（需要网络）
    echo.
    set /p "SWITCH=  切换到离线模式？(y/n): "
    if /i "!SWITCH!"=="y" (
        powershell -Command "(Get-Content '%USB_ROOT%\config\portable.env') -replace 'QP_MODEL_MODE=online','QP_MODEL_MODE=local' | Set-Content '%USB_ROOT%\config\portable.env'"
        echo  ✓ 已切换到离线模式
    )
) else (
    echo  当前: 离线模式（使用本地模型）
    echo.
    set /p "SWITCH=  切换到在线模式？(y/n): "
    if /i "!SWITCH!"=="y" (
        powershell -Command "(Get-Content '%USB_ROOT%\config\portable.env') -replace 'QP_MODEL_MODE=local','QP_MODEL_MODE=online' | Set-Content '%USB_ROOT%\config\portable.env'"
        echo  ✓ 已切换到在线模式
    )
)
echo.
pause
goto MENU

:DISK_INFO
echo.
echo  ─── 磁盘空间 ───
echo.
for %%d in ("%QP_MODELS_DIR%") do (
    echo  U盘可用空间:
    fsutil volume diskfree %%~dd 2>nul | findstr /C:"可用字节数"
)
echo  模型目录占用:
dir /s "%QP_MODELS_DIR%" 2>nul | findstr "个文件"
echo.
pause
goto MENU
