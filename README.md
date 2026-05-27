# 一键安装 Zsh 和开发工具

安装并配置 **Zsh**、**Oh My Zsh**、**Starship** 等工具，提升命令行使用体验和开发效率。

## 快速开始

```bash
curl https://raw.githubusercontent.com/WwhdsOne/terminal-tools/main/install_zsh.sh | bash && source ~/.zshrc && exec zsh
```

目前支持 **macOS** 和 **Ubuntu/Debian**。

## 安装内容

### 1. Zsh

强大的 shell，比 Bash 提供更多功能，如自动补全、插件支持和高度自定义能力。

安装后将 Zsh 设为默认 shell。

### 2. Oh My Zsh

开源的 Zsh 配置管理框架，提供丰富的插件和主题，简化配置管理。

### 3. Oh My Zsh 插件

- **zsh-autosuggestions**: 基于历史记录的命令自动补全建议
- **zsh-syntax-highlighting**: 命令语法高亮，减少输入错误

插件会自动在 `.zshrc` 中启用。

### 4. Starship

现代化、跨平台的命令行提示符，支持 Git 状态、目录信息等，高度可定制。

安装后自动配置 **Catppuccin Powerline** 主题，可通过 `~/.config/starship.toml` 切换调色板（catppuccin_mocha、frappe、macchiato、latte）。

### 5. Hack Nerd Font

专为开发者设计的字体，支持 Powerline 和 Unicode 字符，提升终端美观度和可读性。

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

### 10. yazi 配置

创建 `~/.config/yazi/yazi.toml` 配置文件，设置窗口布局、文件排序和预览参数。

## 使配置生效

```bash
source ~/.zshrc
```
