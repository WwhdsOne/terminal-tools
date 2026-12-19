# Terminal Tools · 一键安装 Zsh 和开发工具

用一条命令配置 **Zsh、Oh My Zsh 和 Starship**，装好命令建议、语法高亮、文件搜索和文档预览工具。支持 **macOS、Ubuntu 和 Debian**。

## 快速开始

```bash
curl -fsSL https://raw.githubusercontent.com/WwhdsOne/terminal-tools/main/install_zsh.sh | bash
```

看到安装成功提示后，运行 `exec zsh` 立即使用新配置。脚本会保留当前默认 Shell。

- **macOS** 使用 Homebrew，未安装时脚本会先安装它。
- **Ubuntu / Debian** 需要 APT 和 root 或 sudo 权限。默认源缺少 `eza` 或 `glow` 时，脚本会分别添加 Gierens 或 Charm 的签名 APT 源。
- **本地安装** 如果已经下载了仓库，在项目目录运行 `bash install_zsh.sh` 即可，无需预装 `curl`。

下载中断后可以重新运行安装命令。已有的非空 Starship 和 Yazi 配置会保留。

## 安装内容

### 1. Zsh

强大的 shell，比 Bash 提供更多功能，如自动补全、插件支持和高度自定义能力。

如需将 Zsh 设为默认 Shell，可在安装后执行 `chsh -s "$(command -v zsh)"`。

### 2. Oh My Zsh

开源的 Zsh 配置管理框架，提供丰富的插件和主题，简化配置管理。

### 3. Oh My Zsh 插件

- **zsh-autosuggestions**: 基于历史记录的命令自动补全建议
- **zsh-syntax-highlighting**: 命令语法高亮，减少输入错误

插件会自动在 `.zshrc` 中启用。

### 4. Starship

现代化、跨平台的命令行提示符，支持 Git 状态、目录信息等，高度可定制。

首次配置时使用 **Catppuccin Powerline** 主题。可在 `~/.config/starship.toml` 中修改 `palette` 切换配色。

### 5. Hack Nerd Font

macOS 上通过 Homebrew 安装。Linux 和容器用户需要在运行终端的电脑上安装字体，并在终端设置中选用。

### 6. 常用工具

- **bat**: 带语法高亮的 `cat` 替代命令
- **glow**: 命令行 Markdown 渲染器
- **poppler**: PDF 工具集
- **eza**: `ls` 的增强版
- **hexyl**: 十六进制文件查看器
- **mediainfo**: 多媒体文件信息查看
- **exiftool**: EXIF 信息查看与修改
- **chafa**: 终端图片查看器

### 7. fzf

通用的命令行模糊搜索工具，大幅提升文件查找和命令历史搜索效率。

### 8. tldr

简化的 man pages，提供常用命令的实用示例。

### 9. zoxide

更智能的 `cd` 命令，基于使用频率自动跳转到常用目录。

### 10. Yazi 配置

脚本只创建 `~/.config/yazi/yazi.toml`，设置三栏布局、文件排序和预览参数。Yazi 本体需另行安装。

## Docker 复测

在临时容器中安装两次，检查工具是否可用、插件是否加载、重装是否保留配置，并验证断网时脚本会返回错误。

```bash
bash tests/docker.sh debian:bookworm-slim
bash tests/docker.sh debian:trixie-slim
bash tests/docker.sh ubuntu:24.04
```
