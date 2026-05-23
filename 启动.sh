#!/bin/bash
# ============================================
#  Q-Paw 便携版启动脚本 (macOS / Linux)
#  QwenPaw Portable USB Launcher
#  模型不默认下载，用户按需导入
# ============================================

set -e

# --- 获取U盘根目录（脚本所在目录）---
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
USB_ROOT="$SCRIPT_DIR"

# --- 颜色定义 ---
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

# --- 检测操作系统 ---
OS_NAME="$(uname -s)"
ARCH="$(uname -m)"

# --- 检查便携 Python 环境 ---
PYTHON_BIN=""
if [ "$OS_NAME" = "Darwin" ]; then
    PYTHON_BIN="$USB_ROOT/python-macos/bin/python3"
elif [ "$OS_NAME" = "Linux" ]; then
    PYTHON_BIN="$USB_ROOT/python-linux/bin/python3"
else
    echo -e "${RED}不支持的操作系统: $OS_NAME${NC}"
    exit 1
fi

if [ ! -f "$PYTHON_BIN" ]; then
    echo ""
    echo -e "${RED} [错误] 未检测到便携 Python 环境！${NC}"
    echo " 请先运行 setup.sh 完成初始化安装。"
    echo ""
    exit 1
fi

# --- 设置便携环境变量 ---
export PYTHONHOME="$USB_ROOT/python-macos" 2>/dev/null || true
if [ "$OS_NAME" = "Linux" ]; then
    export PYTHONHOME="$USB_ROOT/python-linux"
fi
export PYTHONPATH="$PYTHONHOME/lib:$PYTHONHOME/lib/python3/site-packages:$USB_ROOT/qwenpaw-packages"
export PATH="$PYTHONHOME/bin:$PATH"

# --- 便携模式：所有数据和配置保存在U盘 ---
export QP_DATA_DIR="$USB_ROOT/data"
export QP_CONFIG_DIR="$USB_ROOT/config"
export QP_MODELS_DIR="$USB_ROOT/models"
export QP_LOG_DIR="$USB_ROOT/logs"
export QP_PORTABLE_MODE=1

# --- 确保目录存在 ---
mkdir -p "$QP_DATA_DIR" "$QP_LOG_DIR" "$QP_MODELS_DIR"

# --- 显示启动信息 ---
echo ""
echo -e "${CYAN} ╔═══════════════════════════════════════════╗${NC}"
echo -e "${CYAN} ║   Q-Paw 便携版  ·  QwenPaw USB Launcher  ║${NC}"
echo -e "${CYAN} ║   千问小爪，随身携带                       ║${NC}"
echo -e "${CYAN} ╚═══════════════════════════════════════════╝${NC}"
echo ""
echo -e " 运行目录:  ${GREEN}$USB_ROOT${NC}"
echo -e " Python:    ${GREEN}$PYTHON_BIN${NC}"
echo -e " 数据目录:  ${GREEN}$QP_DATA_DIR${NC}"
echo -e " 模型目录:  ${GREEN}$QP_MODELS_DIR${NC}"
echo ""

# --- 检查模型目录 ---
MODEL_COUNT=$(ls -1 "$QP_MODELS_DIR" 2>/dev/null | wc -l | tr -d ' ')
if [ "$MODEL_COUNT" = "0" ]; then
    echo -e "${YELLOW} [提示] 模型目录为空，当前将使用在线模式（需要网络）。${NC}"
    echo -e "        如需离线使用，请运行 ${GREEN}模型管理.sh${NC} 导入或下载本地模型。"
    echo ""
fi

# --- 启动 QwenPaw ---
echo -e " 正在启动 QwenPaw..."
echo ""

# 优先使用桌面版
DESKTOP_APP=""
if [ "$OS_NAME" = "Darwin" ]; then
    DESKTOP_APP="$USB_ROOT/qwenpaw-desktop/QwenPaw.app"
else
    DESKTOP_APP="$USB_ROOT/qwenpaw-desktop/QwenPaw"
fi

if [ -e "$DESKTOP_APP" ]; then
    open "$DESKTOP_APP" --args --portable --data-dir="$QP_DATA_DIR" --config-dir="$QP_CONFIG_DIR" --models-dir="$QP_MODELS_DIR" 2>/dev/null || \
    "$DESKTOP_APP" --portable --data-dir="$QP_DATA_DIR" --config-dir="$QP_CONFIG_DIR" --models-dir="$QP_MODELS_DIR" 2>/dev/null
    echo -e "${GREEN} 桌面版已启动！${NC}"
else
    # 使用命令行版
    "$PYTHON_BIN" -m qwenpaw --portable --data-dir="$QP_DATA_DIR" --config-dir="$QP_CONFIG_DIR" --models-dir="$QP_MODELS_DIR"
fi

echo ""
