# 更新日志 (Changelog)

## [2.0.0] - 2026-02-10

### 新增功能 ✨

#### Web 平台支持

- ✅ **Web 版本编译**: 现在可以编译为在浏览器中运行的 Web 应用
- ✅ **跨平台访问**: 支持在 Windows、macOS、Linux 的任何现代浏览器中使用
- ✅ **零安装**: 无需安装任何软件，直接在浏览器访问
- ✅ **完整功能**: Web 版支持所有桌面版功能（RGB 格式、图像编辑、代码生成等）

#### Web 相关 Makefile 命令

- `make build-web`: 构建 Web Release 版本
- `make run-web`: 在 Chrome 浏览器中运行（开发模式）
- `make serve-web`: 启动本地 HTTP 服务器预览（<http://localhost:8000）>
- `make clean-web`: 清理 Web 构建文件
- `make deploy-web`: 显示详细的 Web 部署说明

#### 部署选项

- **GitHub Pages**: 免费静态网站托管
  - ⚡ **GitHub Actions 自动部署**: 推送代码自动构建和部署
  - 配置文件：`.github/workflows/deploy-web.yml`
  - 只需 `git push`，无需手动构建
- **Vercel/Netlify**: 自动化部署平台
- **Firebase Hosting**: Google 云托管
- **自托管**: Nginx/Apache 服务器部署

#### CI/CD 自动化

- ✅ **GitHub Actions 工作流**: 自动构建和部署
  - 监听 main 分支推送
  - 自动设置 Flutter 环境
  - 自动构建 Web 版本
  - 自动部署到 gh-pages 分支
  - 支持手动触发（workflow_dispatch）
- ✅ **代码质量检查**: 自动运行 `flutter analyze`
- ✅ **一键部署**: 推送代码即可更新线上版本

#### 文档更新

- 📄 **Web部署指南.md**: 详细的 Web 版本构建和部署文档
- 📄 **Makefile使用指南.md**: 更新包含所有 Web 命令说明
- 📄 **README.md**: 添加 Web 版本快速开始指南

#### RGB 色彩格式支持（先前版本）

- ✅ **RGB565**: 16 位真彩色（5-6-5 位分配）
- ✅ **RGB666**: 18 位真彩色（6-6-6 位分配）
- ✅ **RGB888**: 24 位真彩色（8-8-8 位分配）
- ✅ **Monochrome**: 单色（黑白）模式
- ✅ **颜色选择器**: 前景色和背景色选择（12 + 8 种预设，自定义 RGB 滑块）
- ✅ **彩色编辑**: 画笔、矩形、圆形、填充工具支持彩色绘制
- ✅ **代码生成**: 所有格式的 C 数组代码自动生成

#### 构建系统优化

- ✅ **Makefile**: 20+ 个便捷命令，简化开发和部署流程
- ✅ **AppImage**: 便携式 Linux 应用打包
- ✅ **自动化安装**: `make install/uninstall` 系统级安装

### 技术细节 🔧

#### Web 构建配置

- **Flutter 版本**: 3.24.5
- **渲染引擎**: CanvasKit（默认）
- **包体积**: ~3MB（主应用代码）
- **浏览器兼容性**: Chrome 90+, Firefox 88+, Edge 90+, Safari 14+

#### 构建产物

```
build/web/
├── index.html              # 主入口页面
├── main.dart.js           # 编译后的应用代码 (~3MB)
├── flutter.js             # Flutter 引擎
├── flutter_bootstrap.js   # 启动脚本
├── flutter_service_worker.js  # Service Worker（PWA 支持）
├── assets/                # 应用资源
├── canvaskit/            # CanvasKit 渲染引擎
├── icons/                # 应用图标
├── manifest.json         # PWA 清单
└── version.json          # 版本信息
```

### 使用示例 📖

#### 快速构建并预览 Web 版本

```bash
# 构建
make build-web

# 本地预览
make serve-web
# 访问 http://localhost:8000
```

#### 部署到 GitHub Pages

```bash
make build-web
git checkout --orphan gh-pages
git reset --hard
cp -r build/web/* .
git add .
git commit -m "Deploy to GitHub Pages"
git push origin gh-pages --force
```

#### 部署到 Vercel

```bash
make build-web
cd build/web
vercel --prod
```

### 性能优化 ⚡

- **Code Splitting**: 自动代码分割，减少初始加载时间
- **Tree Shaking**: 图标树摇优化
  - Material Icons: 257KB → 10KB (99.4% 减少)
  - Cupertino Icons: 257KB → 1.5KB (99.4% 减少)
- **Minification**: Release 模式自动压缩
- **Service Worker**: 离线缓存支持（PWA）

### 已知限制 ⚠️

#### Web 版本限制

1. **文件操作**: 使用浏览器文件选择器，受浏览器安全策略限制
2. **性能**: 大尺寸位图（如 512×512 RGB888）在 Web 版中可能略慢于桌面版
3. **WebAssembly**: file_picker 包使用 dart:html，与 WASM 不兼容（不影响正常使用）

#### 浏览器兼容性注意事项

- 推荐使用 Chrome 或 Edge 以获得最佳性能
- Safari 在某些情况下可能需要刷新以加载最新资源
- 移动浏览器支持有限（UI 针对桌面优化）

### 破坏性变更 ⚠️

无

### 迁移指南 📚

从 1.x 版本升级到 2.0：

1. 拉取最新代码：`git pull origin main`
2. 获取依赖：`make deps`
3. 构建应用：`make build` 或 `make build-web`
4. 运行：`make run-release` 或 `make serve-web`

### 贡献者 👥

- Richard-Ni (@Richard-Ni)

---

## [1.0.0] - 2026-02-08

### 初始版本

- ✅ 基础点阵取模功能
- ✅ 单色模式支持
- ✅ 图像导入与处理
- ✅ 字符模式
- ✅ 字库生成
- ✅ C 代码生成
- ✅ Linux 桌面应用

---

**版本命名规则**: 遵循 [语义化版本 2.0.0](https://semver.org/lang/zh-CN/)

**版本格式**: 主版本号.次版本号.修订号

- **主版本号**: 不兼容的 API 修改
- **次版本号**: 向下兼容的功能性新增
- **修订号**: 向下兼容的问题修正
