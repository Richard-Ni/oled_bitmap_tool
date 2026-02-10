# OLED Bitmap Tool - Web 部署指南

## 概述

OLED Bitmap Tool 现已支持编译为 Web 应用，可以在浏览器中直接运行。这使得工具更易于分发和使用，无需安装任何桌面应用。

## 快速开始

### 构建 Web 版本

```bash
# 使用 Makefile
make build-web

# 或直接使用 Flutter 命令
flutter build web --release
```

构建完成后，产物位于 `build/web/` 目录。

### 本地预览

#### 方法 1: 使用 Makefile（推荐）

```bash
make serve-web
```

然后在浏览器访问 `http://localhost:8000`

#### 方法 2: 使用 Flutter 开发模式

```bash
make run-web
# 或
flutter run -d chrome
```

#### 方法 3: 手动启动服务器

```bash
cd build/web
python3 -m http.server 8000
```

## Web 版本特性

### 支持的功能

✅ **完整的 RGB 色彩格式支持**

- RGB565 (16 位色)
- RGB666 (18 位色)
- RGB888 (24 位色)
- Monochrome (单色)

✅ **图像导入与编辑**

- 支持图片文件选择（通过浏览器文件选择器）
- 像素级编辑
- 绘图工具（画笔、矩形、圆形、填充）

✅ **颜色选择**

- 前景色选择器（12 种预设 + 自定义 RGB）
- 背景色选择器（8 种预设 + 自定义 RGB）

✅ **代码生成**

- C 语言数组代码导出
- 支持所有像素格式
- 一键复制到剪贴板

✅ **字库生成**

- ASCII 字符集
- 自定义字符集
- 多种字体选择

### 与桌面版的差异

- **文件操作**: Web 版使用浏览器的文件选择器，受浏览器安全限制
- **性能**: 大尺寸位图在 Web 版中可能性能稍低
- **键盘快捷键**: 某些快捷键可能与浏览器冲突

## 部署方式

### 1. GitHub Pages（免费托管）✨ 推荐

#### 方式 A: 自动部署（推荐）⚡

项目已配置好 GitHub Actions 自动部署，**无需手动操作**！

**工作流程：**

1. 推送代码到 `main` 分支
2. GitHub Actions 自动触发
3. 自动构建 Web 版本
4. 自动部署到 `gh-pages` 分支
5. 网站自动更新

**首次设置：**

1. **启用 GitHub Pages**
   - 进入仓库的 `Settings` → `Pages`
   - `Source` 选择 `Deploy from a branch`
   - `Branch` 选择 `gh-pages` 分支，目录选择 `/ (root)`
   - 点击 `Save`
   - 等待几分钟，获得访问链接（如 `https://richard-ni.github.io/oled_bitmap_tool`）

2. **推送代码触发部署**

   ```bash
   git add .
   git commit -m "Update application"
   git push origin main
   ```

3. **查看部署状态**
   - 进入仓库的 `Actions` 标签页
   - 查看 "Deploy to GitHub Pages" 工作流
   - 部署成功后访问网站

**手动触发部署：**

- 进入仓库的 `Actions` 标签页
- 选择 "Deploy to GitHub Pages" 工作流
- 点击 `Run workflow` 按钮

**配置文件位置：**
`.github/workflows/deploy-web.yml`（已包含在项目中）

**工作流功能：**

- ✅ 自动检测代码推送
- ✅ 设置 Flutter 3.24.5 环境
- ✅ 获取依赖并构建
- ✅ 代码质量分析
- ✅ 自动部署到 gh-pages
- ✅ 添加 `.nojekyll` 文件（避免 Jekyll 处理）
- ✅ 正确的 base-href 配置

#### 方式 B: 手动部署

如果需要手动部署（不推荐，除非调试）：

1. **构建 Web 版本**

   ```bash
   make build-web
   ```

2. **初始化 gh-pages 分支**

   ```bash
   git checkout --orphan gh-pages
   git reset --hard
   ```

3. **复制构建产物**

   ```bash
   cp -r build/web/* .
   git add .
   git commit -m "Deploy to GitHub Pages"
   ```

4. **推送到 GitHub**

   ```bash
   git push origin gh-pages --force
   git checkout main
   ```

### 2. Vercel 部署

1. **安装 Vercel CLI**

   ```bash
   npm i -g vercel
   ```

2. **部署**

   ```bash
   make build-web
   cd build/web
   vercel --prod
   ```

3. **配置文件**（可选，创建 `vercel.json`）

   ```json
   {
     "rewrites": [
       { "source": "/(.*)", "destination": "/index.html" }
     ]
   }
   ```

### 3. Netlify 部署

1. **安装 Netlify CLI**

   ```bash
   npm i -g netlify-cli
   ```

2. **部署**

   ```bash
   make build-web
   netlify deploy --dir=build/web --prod
   ```

3. **netlify.toml 配置**

   ```toml
   [build]
     publish = "build/web"
   
   [[redirects]]
     from = "/*"
     to = "/index.html"
     status = 200
   ```

### 4. Firebase Hosting

1. **安装 Firebase CLI**

   ```bash
   npm i -g firebase-tools
   ```

2. **初始化 Firebase**

   ```bash
   firebase init hosting
   # 选择 build/web 作为 public 目录
   # 配置为单页应用（SPA）
   ```

3. **部署**

   ```bash
   make build-web
   firebase deploy
   ```

### 5. Nginx/Apache 自托管

#### Nginx 配置示例

```nginx
server {
    listen 80;
    server_name your-domain.com;
    root /var/www/oled_bitmap_tool;
    index index.html;

    # SPA 路由支持
    location / {
        try_files $uri $uri/ /index.html;
    }

    # MIME 类型
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|wasm)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # 压缩
    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;
}
```

#### 部署步骤

```bash
# 构建
make build-web

# 复制到服务器
scp -r build/web/* user@server:/var/www/oled_bitmap_tool/

# 重启 Nginx
ssh user@server "sudo systemctl reload nginx"
```

## 性能优化

### 1. 减小包体积

```bash
# 启用 tree-shaking
flutter build web --release --tree-shake-icons

# 使用 Canvaskit 渲染器（更好的性能）
flutter build web --release --web-renderer canvaskit

# 使用 HTML 渲染器（更小的体积）
flutter build web --release --web-renderer html
```

### 2. 启用缓存

在 `web/index.html` 中添加 Service Worker 配置，实现离线缓存。

### 3. CDN 加速

将 `build/web/` 目录上传到 CDN，获得更快的全球访问速度。

## 常见问题

### Q: Web 版本无法加载图片？

**A**: 检查浏览器控制台错误。确保图片格式受支持（PNG, JPG, GIF）。Web 版使用浏览器的文件 API，某些浏览器可能有限制。

### Q: 构建时出现 WASM 警告？

**A**: 这是正常的。`file_picker` 包在 Web 上使用 `dart:html`，与 WASM 不兼容。但不影响正常使用。可以使用 `--no-wasm-dry-run` 禁用警告：

```bash
flutter build web --release --no-wasm-dry-run
```

### Q: 部署后页面空白？

**A**: 检查以下几点：

1. 确保服务器配置了 SPA 路由（所有路径返回 `index.html`）
2. 检查浏览器控制台的错误信息
3. 确认资源路径正确（相对路径）
4. 检查 MIME 类型配置

### Q: 本地预览正常，部署后样式错乱？

**A**: 可能是资源路径问题。检查 `web/index.html` 中的 `<base href="/">` 标签，对于子目录部署，需要修改为 `<base href="/subdir/">`。

## Makefile 命令参考

```bash
make build-web      # 构建 Web 版本
make run-web        # 在 Chrome 中运行（开发模式）
make serve-web      # 启动本地服务器预览
make clean-web      # 清理 Web 构建文件
make deploy-web     # 显示部署说明
```

## 安全注意事项

1. **HTTPS**: 生产环境必须使用 HTTPS
2. **CORS**: 确保 API 跨域配置正确
3. **文件上传**: Web 版的文件操作都在客户端，不会上传到服务器
4. **隐私**: 所有数据处理在本地浏览器进行，不涉及服务器传输

## 浏览器兼容性

- ✅ Chrome 90+
- ✅ Firefox 88+
- ✅ Edge 90+
- ✅ Safari 14+

建议使用最新版本的 Chrome 或 Edge 以获得最佳体验。

## 更新与维护

### 发布新版本

```bash
# 1. 更新代码
git pull origin main

# 2. 构建
make build-web

# 3. 部署（以 GitHub Pages 为例）
git checkout gh-pages
cp -r build/web/* .
git add .
git commit -m "Update to v2.0.0"
git push origin gh-pages
```

## 技术细节

### 渲染引擎选择

Flutter Web 提供两种渲染引擎：

| 特性 | CanvasKit | HTML |
|------|-----------|------|
| 包体积 | 较大 (~2MB) | 较小 (~1MB) |
| 性能 | 更好 | 一般 |
| 兼容性 | 需要 WebGL | 更广泛 |
| 文字渲染 | 精确 | 依赖浏览器 |

默认使用 CanvasKit。如需切换：

```bash
flutter build web --web-renderer html
```

### 构建优化

- **Code Splitting**: Flutter Web 自动进行代码分割
- **图标树摇**: 自动移除未使用的图标（Material/Cupertino）
- **Minification**: Release 模式自动压缩 JS/CSS

## 贡献与反馈

如在 Web 版本使用中遇到问题，请在 GitHub Issues 中反馈：

- 浏览器版本
- 错误信息截图
- 控制台日志

---

**最后更新**: 2026-02-10  
**Flutter 版本**: 3.24.5  
**文档版本**: 1.0
