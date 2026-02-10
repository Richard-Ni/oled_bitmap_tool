# Makefile 使用指南

## 快速开始

### 第一次使用

```bash
# 1. 获取依赖
make deps

# 2. 构建应用
make build

# 3. 运行应用
make run-release
```

## 常用命令

### 开发相关

```bash
make run           # 开发模式运行（热重载）
make dev           # 完整开发流程（依赖+分析+运行）
make format        # 格式化代码
make analyze       # 代码质量分析
make test          # 运行测试
```

### 构建相关

```bash
make build         # 构建 Linux Release 版本（推荐）
make debug         # 构建 Linux Debug 版本
make run-release   # 运行 Release 版本
make clean         # 清理构庻文件
make clean-all     # 完全清理（包括依赖缓存）
```

### Web 版本

```bash
make build-web     # 构建 Web 版本
make run-web       # 在 Chrome 中运行（开发模式）
make serve-web     # 启动本地服务器预览 (http://localhost:8000)
make clean-web     # 清理 Web 构庻文件
make deploy-web    # 显示 Web 部署说明
```

### 依赖管理

```bash
make deps          # 获取依赖
make outdated      # 检查过期的包
make upgrade       # 升级依赖包
```

### 系统安装

```bash
# 安装到系统（需要 root 权限）
sudo make install

# 安装后可以通过以下方式启动：
# - 命令行: oled_bitmap_tool
# - 应用菜单: OLED 点阵取模工具

# 卸载
sudo make uninstall
```

### 分发打包

```bash
make appimage      # 构建 AppImage 包（便携版）
```

### 其他工具

```bash
make help          # 显示所有可用命令
make info          # 显示项目信息
make doctor        # 检查 Flutter 环境
make ci            # CI/CD 完整流程
```

## 命令详解

### make build

构建生产版本的应用程序。生成的可执行文件位于：

```
build/linux/x64/release/bundle/oled_bitmap_tool
```

### make install

将应用安装到系统目录：

- 应用文件：`/opt/oled_bitmap_tool/`
- 可执行链接：`/usr/local/bin/oled_bitmap_tool`
- 桌面快捷方式：`/usr/share/applications/oled_bitmap_tool.desktop`

安装后可以直接在终端输入 `oled_bitmap_tool` 启动，或从应用菜单中找到"OLED 点阵取模工具"。

### make appimage

构建 AppImage 便携版本（无需安装即可运行）：

```bash
make appimage
# 生成文件类似：OLED_Bitmap_Tool-x86_64.AppImage
```

### make build-web

构建可在浏览器中运行的 Web 版本：

```bash
make build-web
# 生成产物位于: build/web/
```

构建完成后，可以：

- 使用 `make serve-web` 本地预览
- 部署到 GitHub Pages, Vercel, Netlify 等平台
- 部署到自己的 Web 服务器

### make serve-web

启动本地 HTTP 服务器，预览 Web 版本：

```bash
make serve-web
# 在浏览器访问: http://localhost:8000
```

这会自动构建 Web 版本（如果尚未构庺），然后启动一个 Python HTTP 服务器。

### make deploy-web

显示 Web 版本的部署说明，包括：

- GitHub Pages 部署方法
- Nginx/Apache 配置指导
- Firebase/Vercel/Netlify 部署指引

详细的 Web 部署指南请参阅：[Web部署指南.md](Web部署指南.md)

### make dev

适合开发者的快速启动命令，会依次执行：

1. 获取依赖 (`make deps`)
2. 代码分析 (`make analyze`)
3. 运行应用 (`make run`)

### make ci

适合 CI/CD 环境，会执行完整的检查和构建流程：

1. 获取依赖
2. 代码分析
3. 运行测试
4. 构建 Release 版本

## 工作流程示例

### 日常开发

```bash
# 修改代码后
make format        # 格式化代码
make analyze       # 检查问题
make run           # 测试运行
```

### 发布新版本

```bash
# 1. 更新版本号（Makefile 和 pubspec.yaml）
# 2. 完整测试
make clean-all
make deps
make ci

# 3. 构建分发包
make build         # Linux 桌面版
make appimage      # Linux 便携版
make build-web     # Web 版本

# 4. 测试安装
sudo make install
oled_bitmap_tool   # 测试运行

# 5. 测试 Web 版本
make serve-web     # 本地预览

# 6. 如需卸载
sudo make uninstall
```

### Web 版本部署工作流

#### 自动部署（推荐）⚡

项目已配置 GitHub Actions 自动部署，**只需推送代码**：

```bash
# 1. 修改代码并提交
git add .
git commit -m "Update application"

# 2. 推送到 main 分支
git push origin main

# 3. GitHub Actions 自动执行：
#    - 构建 Web 版本
#    - 部署到 gh-pages 分支
#    - 更新网站（https://richard-ni.github.io/oled_bitmap_tool）
```

**首次设置 GitHub Pages：**

1. 进入仓库 `Settings` → `Pages`
2. `Source` 选择 `Deploy from a branch`
3. `Branch` 选择 `gh-pages`，目录选择 `/ (root)`
4. 保存

**查看部署状态：**

- 进入仓库的 `Actions` 标签页
- 查看 "Deploy to GitHub Pages" 工作流

#### 手动部署（可选）

如果需要手动部署或本地测试：

```bash
# 1. 构建
make build-web

# 2. 本地测试
make serve-web
# 在浏览器访问 http://localhost:8000 测试

# 3. 手动部署到 GitHub Pages（不推荐，建议用自动部署）
git checkout --orphan gh-pages
git reset --hard
cp -r build/web/* .
git add .
git commit -m "Deploy to GitHub Pages"
git push origin gh-pages --force
git checkout main

# 或部署到 Vercel
cd build/web
vercel --prod
```

### 首次贡献者

```bash
# 克隆仓库后
git clone https://github.com/Richard-Ni/oled_bitmap_tool.git
cd oled_bitmap_tool

# 设置环境
make doctor        # 检查 Flutter 环境
make deps          # 获取依赖

# 开发
make dev           # 启动开发模式
```

## 故障排查

### 依赖问题

```bash
make clean-all     # 清理所有缓存
make deps          # 重新获取依赖
```

### 构建失败

```bash
make doctor        # 检查 Flutter 环境
flutter clean      # 手动清理
make build         # 重新构建
```

### 权限问题

```bash
# install/uninstall 需要 root 权限
sudo make install
```

## 提示与技巧

1. **Tab 补全**：大多数 shell 支持 `make` 命令的 Tab 补全
2. **多任务执行**：Make 支持并行构建（虽然此项目未配置）
3. **自定义变量**：可以通过环境变量覆盖 Makefile 中的默认值
4. **集成 IDE**：可在 VS Code、IntelliJ 等 IDE 中配置 Make tasks

## 与直接使用 Flutter 命令的对比

| Makefile 命令 | Flutter 等效命令 | 优势 |
|--------------|-----------------|-----|
| `make build` | `flutter build linux --release` | 更简短 |
| `make build-web` | `flutter build web --release` | 一键构建 |
| `make run` | `flutter run -d linux` | 易记 |
| `make serve-web` | `cd build/web && python3 -m http.server` | 自动化 |
| `make clean` | `flutter clean && rm -rf build/` | 更彻底 |
| `make install` | 手动复制文件和创建快捷方式 | 自动化 |
| `make dev` | 多个命令组合 | 一步到位 |

## 总结

Makefile 为项目提供了统一、简洁的命令接口，无论是日常开发、测试还是部署，都能通过简单的 `make <command>` 完成。建议将常用命令加入你的开发习惯中！
