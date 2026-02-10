# GitHub Actions 自动部署指南

## 概述

本项目已配置 GitHub Actions 自动部署工作流，每次推送代码到 `main` 分支时自动构建并部署 Web 版本到 GitHub Pages。

## ⚡ 快速开始

### 1️⃣ 首次设置（仅需一次）

1. **Fork 或克隆本仓库**

   ```bash
   git clone https://github.com/Richard-Ni/oled_bitmap_tool.git
   cd oled_bitmap_tool
   ```

2. **启用 GitHub Pages**
   - 进入 GitHub 仓库页面
   - 点击 `Settings`（设置）
   - 左侧菜单选择 `Pages`
   - 在 **Source** 下：
     - 选择 `Deploy from a branch`
     - **Branch**: 选择 `gh-pages`
     - **Folder**: 选择 `/ (root)`
   - 点击 `Save`（保存）

   ![GitHub Pages Settings](https://docs.github.com/assets/cb-47267/mw-1440/images/help/pages/source-setting.webp)

3. **等待首次部署完成**

   推送任意修改或手动触发工作流：

   ```bash
   git commit --allow-empty -m "Trigger initial deployment"
   git push origin main
   ```

   部署完成后，访问链接：

   ```
   https://你的用户名.github.io/oled_bitmap_tool
   ```

### 2️⃣ 日常使用（自动部署）

修改代码后，只需正常推送即可自动部署：

```bash
# 1. 修改代码
vim lib/main.dart

# 2. 提交更改
git add .
git commit -m "Add new feature"

# 3. 推送到 main 分支
git push origin main

# ✅ GitHub Actions 自动执行：
#    - 拉取代码
#    - 安装 Flutter 3.24.5
#    - 获取依赖
#    - 代码质量检查
#    - 构建 Web 版本
#    - 部署到 gh-pages
#    - 网站自动更新！
```

**就这么简单！** 无需任何手动构建或部署操作。

## 📊 查看部署状态

### 方法 1: Actions 标签页

1. 进入 GitHub 仓库页面
2. 点击顶部的 `Actions` 标签
3. 查看 "Deploy to GitHub Pages" 工作流
4. 点击最新的运行记录查看详情

颜色说明：

- 🟡 **黄色（运行中）**: 正在部署
- 🟢 **绿色（成功）**: 部署成功
- 🔴 **红色（失败）**: 部署失败，点击查看错误日志

### 方法 2: 提交页面徽章

在提交记录旁会显示部署状态图标：

- ✅ 绿色勾号 = 部署成功
- ❌ 红色叉号 = 部署失败
- 🟡 黄色圆点 = 正在部署

## 🔧 工作流配置详解

工作流文件位置：`.github/workflows/deploy-web.yml`

### 触发条件

```yaml
on:
  push:
    branches: [ main ]    # 推送到 main 分支时触发
  workflow_dispatch:      # 允许手动触发
```

### 构建步骤

1. **📥 Checkout code**: 拉取代码
2. **🛠️ Setup Flutter**: 安装 Flutter 3.24.5
3. **📦 Get dependencies**: 运行 `flutter pub get`
4. **🔍 Analyze code**: 代码质量检查（失败不中断）
5. **🏗️ Build web**: 构建 Web 版本，设置正确的 base-href
6. **📄 Add .nojekyll**: 添加文件防止 Jekyll 处理
7. **🚀 Deploy**: 部署到 gh-pages 分支

### 关键配置

```yaml
# 构建命令（重要！）
flutter build web --release --base-href /oled_bitmap_tool/
```

⚠️ **注意**: `--base-href` 必须与你的仓库名匹配：

- 用户仓库: `--base-href /仓库名/`
- 组织仓库: `--base-href /仓库名/`
- 个人主页: `--base-href /`（如 username.github.io）

## 🎯 手动触发部署

有时需要手动触发部署（不推送代码）：

1. 进入 `Actions` 标签页
2. 选择左侧的 "Deploy to GitHub Pages"
3. 点击右侧的 `Run workflow` 下拉菜单
4. 选择分支（默认 `main`）
5. 点击绿色的 `Run workflow` 按钮

## 🐛 故障排查

### 问题 1: 部署失败 - 权限错误

**错误信息**: `Permission denied` 或 `403 Forbidden`

**解决方案**:

1. 进入仓库 `Settings` → `Actions` → `General`
2. 滚动到 **Workflow permissions**
3. 选择 `Read and write permissions`
4. 勾选 `Allow GitHub Actions to create and approve pull requests`
5. 点击 `Save`

### 问题 2: 页面显示 404

**可能原因**:

- gh-pages 分支未创建
- GitHub Pages 未启用
- base-href 配置错误

**解决方案**:

```bash
# 1. 检查 gh-pages 分支是否存在
git branch -r | grep gh-pages

# 2. 如果不存在，手动触发一次部署
# （进入 Actions 页面手动运行工作流）

# 3. 检查 GitHub Pages 设置
# Settings → Pages → 确保选择了 gh-pages 分支
```

### 问题 3: 构建失败 - Flutter 版本问题

**错误信息**: Flutter version mismatch

**解决方案**:
编辑 `.github/workflows/deploy-web.yml`，修改 Flutter 版本：

```yaml
- uses: subosito/flutter-action@v2
  with:
    flutter-version: '3.24.5'  # 修改为需要的版本
    channel: 'stable'
```

### 问题 4: 资源加载失败（CSS/JS）

**症状**: 页面空白，浏览器控制台显示 404 错误

**原因**: base-href 配置不正确

**解决方案**:
检查 `.github/workflows/deploy-web.yml` 中的构建命令：

```yaml
# 如果是用户/组织仓库
flutter build web --release --base-href /oled_bitmap_tool/

# 如果是个人主页（username.github.io）
flutter build web --release --base-href /
```

## 📝 自定义配置

### 修改部署分支

默认部署到 `gh-pages`。如果要改为其他分支：

```yaml
- name: 🚀 Deploy to GitHub Pages
  uses: peaceiris/actions-gh-pages@v3
  with:
    github_token: ${{ secrets.GITHUB_TOKEN }}
    publish_dir: ./build/web
    publish_branch: my-custom-branch  # 添加此行
```

### 添加自定义域名

1. 在仓库根目录创建 `web/CNAME` 文件：

   ```
   example.com
   ```

2. 修改构建命令：

   ```yaml
   flutter build web --release --base-href /
   ```

3. 在域名提供商处设置 DNS：

   ```
   CNAME  →  your-username.github.io
   ```

### 仅在特定文件修改时部署

```yaml
on:
  push:
    branches: [ main ]
    paths:
      - 'lib/**'
      - 'web/**'
      - 'pubspec.yaml'
  workflow_dispatch:
```

## 🚀 进阶技巧

### 1. 添加构建缓存（加速部署）

```yaml
- name: 📦 Cache Flutter dependencies
  uses: actions/cache@v3
  with:
    path: |
      ~/.pub-cache
      build
    key: ${{ runner.os }}-flutter-${{ hashFiles('**/pubspec.lock') }}
```

### 2. 部署前运行测试

```yaml
- name: 🧪 Run tests
  run: flutter test
```

### 3. 多环境部署

```yaml
on:
  push:
    branches:
      - main        # 部署到生产环境
      - develop     # 部署到测试环境
```

### 4. 部署通知

添加 Slack/Discord 通知：

```yaml
- name: 📢 Notify deployment
  if: success()
  uses: 8398a7/action-slack@v3
  with:
    status: success
    text: 'Deployment successful! 🎉'
```

## 📊 性能优化

### 启用 Wasm（实验性）

```yaml
- name: 🏗️ Build web with Wasm
  run: flutter build web --release --wasm --base-href /oled_bitmap_tool/
```

### 使用 HTML 渲染器（减小体积）

```yaml
- name: 🏗️ Build web with HTML renderer
  run: flutter build web --release --web-renderer html --base-href /oled_bitmap_tool/
```

## 📚 相关资源

- [GitHub Actions 文档](https://docs.github.com/en/actions)
- [GitHub Pages 文档](https://docs.github.com/en/pages)
- [Flutter Web 部署指南](https://docs.flutter.dev/deployment/web)
- [peaceiris/actions-gh-pages](https://github.com/peaceiris/actions-gh-pages)

## 🤝 贡献

发现问题或有改进建议？欢迎提交 Issue 或 Pull Request！

---

**最后更新**: 2026-02-10  
**Flutter 版本**: 3.24.5  
**Actions 版本**: v1.0
