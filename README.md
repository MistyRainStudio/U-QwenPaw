# Q-Paw 便携版 — QwenPaw USB 启动器

> 把 QwenPaw（千问个人智能体工作台）装进U盘，即插即用，随拔即走。

## 什么是 Q-Paw？

**Q-Paw** 参照 [U-Claw（虾盘）](https://github.com/dongsheng123132/u-claw) 的思路，将 [QwenPaw](https://github.com/agentscope-ai/QwenPaw) 打包成U盘便携版。

- **即插即用**：插入U盘，双击 `启动.bat` / `启动.sh` 即可使用
- **随拔即走**：所有配置和数据保存在U盘，不留痕迹
- **模型不默认下载**：默认在线模式，按需通过 `模型管理` 脚本下载/导入本地模型
- **免翻墙**：依赖从国内镜像源下载
- **跨平台**：支持 Windows / macOS / Linux

## 目录结构

```
Q-Paw/                          ← U盘根目录
├── 启动.bat                    # Windows 一键启动
├── 启动.sh                     # macOS/Linux 一键启动
├── setup.bat                   # Windows 初始化安装
├── setup.sh                    # macOS/Linux 初始化安装
├── 模型管理.bat                 # Windows 模型管理（下载/导入/删除）
├── 模型管理.sh                  # macOS/Linux 模型管理
├── python/                     # Windows 便携 Python (Embedded)
├── python-macos/               # macOS 便携 Python (Miniconda)
├── python-linux/               # Linux 便携 Python (Miniconda)
├── qwenpaw-packages/           # QwenPaw 及 pip 依赖
├── qwenpaw-desktop/            # QwenPaw 桌面版（可选）
├── models/                     # 本地模型目录（按需下载）
├── config/                     # 配置文件
│   ├── portable.env            # 便携模式环境变量
│   ├── portable.env.example    # 环境变量示例
│   ├── qwenpaw-config.example.yaml  # QwenPaw 配置示例
│   └── channels/               # 渠道配置
├── data/                       # 用户数据
├── logs/                       # 日志文件
├── scripts/                    # 辅助脚本
└── README.md                   # 本文件
```

## 快速开始

### 第一步：初始化安装

将整个 `Q-Paw` 目录拷贝到U盘，然后运行初始化脚本：

**Windows：**
```
双击 setup.bat
```

**macOS / Linux：**
```bash
chmod +x setup.sh
./setup.sh
```

初始化脚本会自动：
1. 下载便携 Python 环境（Windows Embedded / macOS & Linux Miniconda）
2. 安装 QwenPaw 及所有 pip 依赖
3. 创建便携目录结构（data / config / models / logs）
4. 生成便携模式配置文件

> 安装过程需要联网，使用阿里云 PyPI 镜像源，无需翻墙。

### 第二步：启动 QwenPaw

**Windows：**
```
双击 启动.bat
```

**macOS / Linux：**
```bash
./启动.sh
```

默认以**在线模式**启动（需要网络连接），使用云端 API。

### 第三步（可选）：下载本地模型

如需离线使用，运行模型管理器：

**Windows：**
```
双击 模型管理.bat
```

**macOS / Linux：**
```bash
./模型管理.sh
```

可选择：
- **从网络下载**：推荐 QwenPaw-Flash-2B（约4GB），专为 QwenPaw Agent 场景优化
- **从本地导入**：已有模型文件可直接拷贝到U盘
- **切换在线/离线模式**

> ⚠️ 模型不默认下载！用户按需自行操作。

## 两种运行模式

| 模式 | 需要网络 | 需要本地模型 | 说明 |
|------|---------|-------------|------|
| **在线模式**（默认） | ✅ | ❌ | 调用云端 API（DashScope / OpenAI 等） |
| **离线模式** | ❌ | ✅ | 使用本地模型推理，完全离线 |

通过 `模型管理` 脚本或修改 `config/portable.env` 中的 `QP_MODEL_MODE` 切换。

## 推荐U盘规格

| 项目 | 最低要求 | 推荐配置 |
|------|---------|---------|
| 容量 | 8GB（不含模型） | 32GB+（含本地模型） |
| 接口 | USB 2.0 | USB 3.0+ |
| 格式 | FAT32 / exFAT | exFAT（支持大文件） |

## 支持的聊天渠道

QwenPaw 支持接入多种聊天平台：
- 钉钉（DingTalk）
- 飞书（Feishu / Lark）
- QQ
- Discord
- iMessage
- 微信（通过第三方桥接）

渠道配置方法请参考 `config/qwenpaw-config.example.yaml`。

## 安全特性

Q-Paw 继承 QwenPaw 的三层安全防护：
1. **工具守卫**：拦截危险命令执行（如 `rm -rf`）
2. **文件防护**：限制文件访问范围到U盘数据目录
3. **技能扫描器**：安装技能前自动安全检查

可在 `config/portable.env` 中开启/关闭各项安全功能。

## 常见问题

### Q：插上U盘就能直接用吗？
A：需要先运行一次 `setup` 脚本完成初始化（安装 Python 和依赖）。之后每次插入U盘双击 `启动` 即可。

### Q：不用本地模型可以吗？
A：可以！默认就是在线模式，通过云端 API 使用 AI，不需要下载模型。只需要网络连接和 API Key。

### Q：如何获取 API Key？
A：访问 [阿里云 DashScope](https://dashscope.console.aliyun.com/) 注册并获取 API Key，编辑 `config/portable.env` 填入。

### Q：U盘拔出后数据会丢吗？
A：不会。便携模式下所有数据都保存在U盘上，随U盘移动。建议定期备份 `data/` 目录。

### Q：可以在多台电脑上使用吗？
A：可以。Windows 便携版在任意 Windows 电脑上即插即用。macOS/Linux 版需对应系统。

### Q：如何更新 QwenPaw？
A：重新运行 `setup` 脚本，或在 `模型管理` 中选择更新。也可手动执行：
```bash
python -m pip install --upgrade qwenpaw --target ./qwenpaw-packages
```

## 致谢

- [QwenPaw](https://github.com/agentscope-ai/QwenPaw) — AgentScope 团队的开源 AI 助手框架
- [U-Claw（虾盘）](https://github.com/dongsheng123132/u-claw) — 便携U盘方案灵感来源
- [OpenClaw](https://github.com/open-claw/open-claw) — 开源 AI 助手框架
