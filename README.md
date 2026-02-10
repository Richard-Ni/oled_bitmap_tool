# OLED 点阵取模工具 (OLED Bitmap Tool)

[![Deploy to GitHub Pages](https://github.com/Richard-Ni/oled_bitmap_tool/actions/workflows/deploy-web.yml/badge.svg)](https://github.com/Richard-Ni/oled_bitmap_tool/actions/workflows/deploy-web.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.24.5-02569B?logo=flutter)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE.txt)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20Web-blue)](https://github.com/Richard-Ni/oled_bitmap_tool)

这是一个基于 Flutter 开发的 OLED 点阵取模工具，专为嵌入式开发设计，支持 Linux 桌面平台和 Web 浏览器。

🌐 **在线体验**: [https://richard-ni.github.io/oled_bitmap_tool](https://richard-ni.github.io/oled_bitmap_tool)

## ✨ 功能特性

- **多种像素格式支持** 🎨:
  - 单色（黑白）：1位，适用于单色OLED屏（如SSD1306）
  - RGB565：16位真彩色（5-6-5），适用于彩色TFT屏（如ST7735、ILI9341）
  - RGB666：18位真彩色（6-6-6），中等质量彩色显示
  - RGB888：24位真彩色（8-8-8），高质量TFT LCD显示

- **图形模式 (Graphic Mode)**:
  - 支持图片导入与处理（彩色/单色）
  - 提供画笔、橡皮擦、直线、矩形、圆等绘图工具
  - 支持图像反色、镜像、旋转等操作
  - 多种图像缩放模式（保持比例、拉伸、平铺等）

- **字符模式 (Character Mode)**:
  - 支持输入文字生成点阵数据
  - 可自定义字体、字号和偏移量

- **字库生成 (Font Library Generation)**:
  - 支持批量生成字库数据

- **代码生成**:
  - 实时预览取模结果
  - 支持 C51, Arduino, STM32 等多种常见格式
  - 可自定义取模方式（横向/纵向，高位/低位在前等）
  - 自动生成不同像素格式的 C 数组代码

## 📋 系统要求

### Linux 桌面版

- **操作系统**: Ubuntu 22.04 或更高版本 (推荐)，也支持 Debian 11+, Fedora 36+, Arch Linux 等。
- **Flutter SDK**: 3.24.5 或更高版本。

### Web 版本

- **浏览器**: Chrome 90+, Firefox 88+, Edge 90+, Safari 14+
- 无需安装，直接在浏览器中运行
- 支持所有操作系统（Windows, macOS, Linux）

## 🛠️ 编译指南

### 1. 安装系统依赖

根据您的 Linux 发行版安装必要的开发库：

**Ubuntu/Debian:**

```bash
sudo apt-get update
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev
```

**Fedora:**

```bash
sudo dnf install -y clang cmake ninja-build gtk3-devel xz-devel libstdc++-devel
```

**Arch Linux:**

```bash
sudo pacman -S --needed clang cmake ninja pkgconf gtk3 xz
```

### 2. 使用 Makefile 快速构建（推荐）

**快速开始：**

```bash
# 查看所有可用命令
make help

# 获取依赖并构建
make deps
make build

# 运行应用
make run-release
```

**常用命令：**

```bash
make build         # 构建 Linux Release 版本
make debug         # 构建 Debug 版本
make run           # 开发模式运行
make clean         # 清理构建文件
make install       # 安装到系统（需要 sudo）
make uninstall     # 卸载应用（需要 sudo）
make appimage      # 构建 AppImage 包
make format        # 格式化代码
make analyze       # 代码分析

# Web 版本命令
make build-web     # 构建 Web 版本
make run-web       # 在浏览器中运行（开发模式）
make serve-web     # 启动本地服务器预览
make deploy-web    # 显示 Web 部署说明
```

### 3. 构建 Web 版本

编译为可在浏览器中运行的 Web 应用：

```bash
# 使用 Makefile
make build-web

# 本地预览
make serve-web
# 然后在浏览器访问 http://localhost:8000
```

**自动部署到 GitHub Pages：** ⚡

项目已配置 GitHub Actions 自动部署，只需推送代码到 main 分支：

```bash
git add .
git commit -m "Update"
git push origin main
# GitHub Actions 自动构建并部署！
```

**首次设置：**

1. 进入仓库 `Settings` → `Pages`
2. `Source` 选择 `gh-pages` 分支
3. 保存后访问 `https://richard-ni.github.io/oled_bitmap_tool`

**其他部署选项：**

- Vercel / Netlify（自动部署）
- 自托管（Nginx/Apache）

详细的 Web 部署指南请参阅：[Web部署指南.md](doc/Web部署指南.md)

### 4. 手动编译（可选）

如果不使用 Makefile，也可以手动编译：

```bash
# 1. 进入项目目录
cd oled_bitmap_tool

# 2. 获取 Flutter 依赖
flutter pub get

# 3. 编译 Linux Release 版本
flutter build linux --release

# 或编译 Web 版本
flutter build web --release
```

### 5. 运行程序

**Linux 桌面版：**

```bash
# 使用 Makefile
make run-release

# 或手动运行
./build/linux/x64/release/bundle/oled_bitmap_tool
```

**Web 版本：**

```bash
# 开发模式（在 Chrome 中运行）
make run-web

# 或启动本地服务器
make serve-web
# 访问 http://localhost:8000
```

## 🎨 RGB 像素格式使用指南

本工具现已支持多种像素色彩格式，适用于不同类型的显示屏：

### 格式选择

在设置面板中选择合适的像素格式：

- **单色（黑白）** - 用于单色 OLED 屏幕（SSD1306、SSD1327 等）
- **RGB565** - 用于低成本彩色 TFT 屏（ST7735、ILI9341 等）
- **RGB666** - 用于中等质量彩色显示屏
- **RGB888** - 用于高质量 TFT LCD 显示屏

### 存储空间对比

| 分辨率 | 单色 | RGB565 | RGB666 | RGB888 |
|--------|------|--------|--------|--------|
| 128×64 | 1KB  | 16KB   | 24KB   | 24KB   |
| 240×320| 9.6KB| 150KB  | 225KB  | 225KB  |

详细使用说明请参阅：[RGB格式支持说明.md](doc/RGB格式支持说明.md)

## 🚀 快速安装 Flutter (如果尚未安装)

如果您还没有安装 Flutter，可以使用以下命令快速安装：

```bash
# 下载并解压 Flutter SDK
cd ~
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.24.5-stable.tar.xz
tar -xf flutter_linux_3.24.5-stable.tar.xz

# 配置环境变量 (临时生效)
export PATH="$PATH:$HOME/flutter/bin"

# 验证安装
flutter doctor
```

## 📄 许可证

本项目采用 MIT 许可证，详情请参阅 [LICENSE](LICENSE.txt) 文件。
