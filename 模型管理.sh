#!/bin/bash
# ============================================
#  Q-Paw 模型管理器 (macOS / Linux)
#  可选下载 / 导入本地模型
#  模型不默认下载，用户按需操作
# ============================================

USB_ROOT="$(cd "$(dirname "$0")" && pwd)"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

OS_NAME="$(uname -s)"
if [ "$OS_NAME" = "Darwin" ]; then
    PYTHON_BIN="$USB_ROOT/python-macos/bin/python3"
else
    PYTHON_BIN="$USB_ROOT/python-linux/bin/python3"
fi

QP_MODELS_DIR="$USB_ROOT/models"

while true; do
    echo ""
    echo -e "${CYAN} ╔═══════════════════════════════════════════╗${NC}"
    echo -e "${CYAN} ║   Q-Paw 模型管理器                        ║${NC}"
    echo -e "${CYAN} ║   千问小爪 · 模型按需导入                   ║${NC}"
    echo -e "${CYAN} ╚═══════════════════════════════════════════╝${NC}"
    echo ""
    echo -e " 当前模型目录: ${GREEN}$QP_MODELS_DIR${NC}"
    echo ""

    # 显示已安装的模型
    echo " [已安装模型]"
    MODEL_COUNT=$(ls -1 "$QP_MODELS_DIR" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$MODEL_COUNT" = "0" ]; then
        echo "    (空) 暂无本地模型，当前使用在线模式"
    else
        ls -1 "$QP_MODELS_DIR"
    fi
    echo ""
    echo " ──────────────────────────────────────────"
    echo " 请选择操作:"
    echo ""
    echo "   1. 从网络下载模型（推荐 QwenPaw-Flash-2B）"
    echo "   2. 从本地文件导入模型"
    echo "   3. 删除已安装模型"
    echo "   4. 切换在线/离线模式"
    echo "   5. 查看磁盘空间"
    echo "   0. 退出"
    echo ""
    read -p "  请输入选项: " CHOICE

    case $CHOICE in
        1)
            echo ""
            echo " ─── 下载模型 ───"
            echo ""
            echo " 可选模型:"
            echo ""
            echo "   1. QwenPaw-Flash-2B  (约 4GB, 推荐离线使用)"
            echo "   2. Qwen2.5-7B-Instruct  (约 15GB, 效果更好)"
            echo "   3. Qwen2.5-3B-Instruct  (约 6GB, 平衡选择)"
            echo "   4. 自定义模型（输入 ModelScope 链接）"
            echo "   0. 返回"
            echo ""
            read -p "  请选择模型: " MODEL_CHOICE

            case $MODEL_CHOICE in
                1)
                    echo ""
                    echo " 正在从 ModelScope 下载 QwenPaw-Flash-2B..."
                    echo " 文件较大，请耐心等待。"
                    echo ""
                    "$PYTHON_BIN" -m modelscope download \
                        --model AgentScope/QwenPaw-Flash-2B \
                        --local_dir "$QP_MODELS_DIR/QwenPaw-Flash-2B" 2>/dev/null || \
                    "$PYTHON_BIN" -c "from modelscope import snapshot_download; snapshot_download('AgentScope/QwenPaw-Flash-2B', cache_dir='$QP_MODELS_DIR/QwenPaw-Flash-2B')"
                    ;;
                2)
                    echo ""
                    echo " 正在下载 Qwen2.5-7B-Instruct..."
                    "$PYTHON_BIN" -m modelscope download \
                        --model Qwen/Qwen2.5-7B-Instruct \
                        --local_dir "$QP_MODELS_DIR/Qwen2.5-7B-Instruct"
                    ;;
                3)
                    echo ""
                    echo " 正在下载 Qwen2.5-3B-Instruct..."
                    "$PYTHON_BIN" -m modelscope download \
                        --model Qwen/Qwen2.5-3B-Instruct \
                        --local_dir "$QP_MODELS_DIR/Qwen2.5-3B-Instruct"
                    ;;
                4)
                    read -p "  请输入模型链接: " CUSTOM_URL
                    read -p "  请输入模型名称: " CUSTOM_NAME
                    echo " 正在下载 $CUSTOM_NAME..."
                    "$PYTHON_BIN" -m modelscope download \
                        --model "$CUSTOM_URL" \
                        --local_dir "$QP_MODELS_DIR/$CUSTOM_NAME"
                    ;;
                *)
                    continue
                    ;;
            esac
            echo ""
            echo -e " ${GREEN}✓ 下载完成！${NC}"
            echo ""
            read -p " 按回车继续..."
            ;;
        2)
            echo ""
            echo " ─── 导入本地模型 ───"
            echo ""
            read -p "  模型目录路径: " IMPORT_PATH
            if [ ! -d "$IMPORT_PATH" ]; then
                echo -e "${RED} [错误] 路径不存在: $IMPORT_PATH${NC}"
                read -p " 按回车继续..."
                continue
            fi
            read -p "  模型名称(用于显示): " IMPORT_NAME
            echo " 正在复制模型文件..."
            cp -r "$IMPORT_PATH" "$QP_MODELS_DIR/$IMPORT_NAME"
            echo ""
            echo -e " ${GREEN}✓ 导入完成！${NC}"
            echo ""
            read -p " 按回车继续..."
            ;;
        3)
            echo ""
            echo " ─── 删除模型 ───"
            echo ""
            echo " 已安装模型:"
            ls -1 "$QP_MODELS_DIR" 2>/dev/null
            echo ""
            read -p "  请输入要删除的模型名称: " DEL_NAME
            if [ -d "$QP_MODELS_DIR/$DEL_NAME" ]; then
                rm -rf "$QP_MODELS_DIR/$DEL_NAME"
                echo -e " ${GREEN}✓ 已删除 $DEL_NAME${NC}"
            else
                echo -e "${RED} [错误] 模型不存在: $DEL_NAME${NC}"
            fi
            echo ""
            read -p " 按回车继续..."
            ;;
        4)
            echo ""
            echo " ─── 切换运行模式 ───"
            echo ""
            CURRENT_MODE=$(grep "QP_MODEL_MODE" "$USB_ROOT/config/portable.env" 2>/dev/null | cut -d= -f2)
            if [ "$CURRENT_MODE" = "online" ]; then
                echo " 当前: 在线模式（需要网络）"
                echo ""
                read -p "  切换到离线模式？(y/n): " SWITCH
                if [ "$SWITCH" = "y" ]; then
                    sed -i '' 's/QP_MODEL_MODE=online/QP_MODEL_MODE=local/' "$USB_ROOT/config/portable.env" 2>/dev/null || \
                    sed -i 's/QP_MODEL_MODE=online/QP_MODEL_MODE=local/' "$USB_ROOT/config/portable.env"
                    echo -e " ${GREEN}✓ 已切换到离线模式${NC}"
                fi
            else
                echo " 当前: 离线模式（使用本地模型）"
                echo ""
                read -p "  切换到在线模式？(y/n): " SWITCH
                if [ "$SWITCH" = "y" ]; then
                    sed -i '' 's/QP_MODEL_MODE=local/QP_MODEL_MODE=online/' "$USB_ROOT/config/portable.env" 2>/dev/null || \
                    sed -i 's/QP_MODEL_MODE=local/QP_MODEL_MODE=online/' "$USB_ROOT/config/portable.env"
                    echo -e " ${GREEN}✓ 已切换到在线模式${NC}"
                fi
            fi
            echo ""
            read -p " 按回车继续..."
            ;;
        5)
            echo ""
            echo " ─── 磁盘空间 ───"
            echo ""
            echo " U盘可用空间:"
            df -h "$QP_MODELS_DIR" | tail -1
            echo ""
            echo " 模型目录占用:"
            du -sh "$QP_MODELS_DIR" 2>/dev/null || echo " (空)"
            echo ""
            read -p " 按回车继续..."
            ;;
        0)
            exit 0
            ;;
        *)
            continue
            ;;
    esac
done
