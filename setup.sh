#!/bin/bash
# ============================================
#  Q-Paw 初始化安装脚本 (macOS / Linux)
#  自动下载便携 Python + 安装 QwenPaw 依赖
#  模型不默认下载
# ============================================

set -e

USB_ROOT="$(cd "$(dirname "$0")" && pwd)"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

OS_NAME="$(uname -s)"
ARCH="$(uname -m)"

echo ""
echo -e "${CYAN} ╔═══════════════════════════════════════════╗${NC}"
echo -e "${CYAN} ║   Q-Paw 初始化安装                        ║${NC}"
echo -e "${CYAN} ║   正在准备便携运行环境...                   ║${NC}"
echo -e "${CYAN} ╚═══════════════════════════════════════════╝${NC}"
echo ""

# --- 第一步：检查 / 安装 Miniconda 便携版 ---
echo -e " [1/4] 检查便携 Python 环境..."

PYTHON_DIR=""
if [ "$OS_NAME" = "Darwin" ]; then
    PYTHON_DIR="$USB_ROOT/python-macos"
else
    PYTHON_DIR="$USB_ROOT/python-linux"
fi

PYTHON_BIN="$PYTHON_DIR/bin/python3"

if [ -f "$PYTHON_BIN" ]; then
    echo -e " ${GREEN}✓ 便携 Python 已存在，跳过下载。${NC}"
else
    echo " 正在下载 Miniconda 便携版..."

    mkdir -p "$PYTHON_DIR"

    if [ "$OS_NAME" = "Darwin" ]; then
        if [ "$ARCH" = "arm64" ]; then
            CONDA_URL="https://repo.anaconda.com/miniconda/Miniconda3-latest-MacOSX-arm64.sh"
        else
            CONDA_URL="https://repo.anaconda.com/miniconda/Miniconda3-latest-MacOSX-x86_64.sh"
        fi
    else
        CONDA_URL="https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh"
    fi

    curl -L -o /tmp/miniconda.sh "$CONDA_URL"
    bash /tmp/miniconda.sh -b -p "$PYTHON_DIR" -s
    rm -f /tmp/miniconda.sh

    # 精简：删除不需要的文件以减小体积
    rm -rf "$PYTHON_DIR/pkgs" "$PYTHON_DIR/doc" "$PYTHON_DIR/info"

    echo -e " ${GREEN}✓ 便携 Python 安装完成。${NC}"
fi
echo ""

# --- 第二步：安装 QwenPaw 及依赖 ---
echo -e " [2/4] 安装 QwenPaw 及依赖..."
if "$PYTHON_BIN" -c "import qwenpaw" 2>/dev/null; then
    echo -e " ${GREEN}✓ QwenPaw 已安装，跳过。${NC}"
else
    "$PYTHON_DIR/bin/pip" install qwenpaw -i https://mirrors.aliyun.com/pypi/simple/ 2>/dev/null || \
    "$PYTHON_DIR/bin/pip" install qwenpaw

    if [ $? -ne 0 ]; then
        echo -e "${RED} [错误] QwenPaw 安装失败！请检查网络连接。${NC}"
        exit 1
    fi
    echo -e " ${GREEN}✓ QwenPaw 安装完成。${NC}"
fi
echo ""

# --- 第三步：创建目录结构 ---
echo -e " [3/4] 创建便携目录结构..."
mkdir -p "$USB_ROOT/data"
mkdir -p "$USB_ROOT/config"
mkdir -p "$USB_ROOT/models"
mkdir -p "$USB_ROOT/logs"
mkdir -p "$USB_ROOT/scripts"
echo -e " ${GREEN}✓ 目录创建完成。${NC}"
echo ""

# --- 第四步：初始化配置 ---
echo -e " [4/4] 生成便携配置文件..."
if [ ! -f "$USB_ROOT/config/portable.env" ]; then
    cat > "$USB_ROOT/config/portable.env" << EOF
# Q-Paw 便携模式配置
QP_PORTABLE_MODE=1
QP_DATA_DIR=$USB_ROOT/data
QP_CONFIG_DIR=$USB_ROOT/config
QP_MODELS_DIR=$USB_ROOT/models
QP_LOG_DIR=$USB_ROOT/logs
# 模型设置：online=在线模式, local=本地模式
QP_MODEL_MODE=online
EOF
    echo -e " ${GREEN}✓ 配置文件已生成。${NC}"
else
    echo -e " ${GREEN}✓ 配置文件已存在，跳过。${NC}"
fi
echo ""

# --- 设置脚本执行权限 ---
chmod +x "$USB_ROOT/启动.sh" "$USB_ROOT/模型管理.sh" "$USB_ROOT/setup.sh" 2>/dev/null || true

# --- 完成 ---
echo -e "${CYAN} ╔═══════════════════════════════════════════╗${NC}"
echo -e "${CYAN} ║   安装完成！                               ║${NC}"
echo -e "${CYAN} ║   运行 启动.sh 即可使用 QwenPaw            ║${NC}"
echo -e "${CYAN} ║   运行 模型管理.sh 可下载/导入本地模型       ║${NC}"
echo -e "${CYAN} ╚═══════════════════════════════════════════╝${NC}"
echo ""
echo -e " ${YELLOW}[提示] 当前为在线模式（需要网络连接使用AI）。${NC}"
echo -e "        如需离线使用，请运行 ${GREEN}模型管理.sh${NC} 下载本地模型。"
echo ""
