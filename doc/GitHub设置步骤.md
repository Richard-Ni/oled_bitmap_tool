# GitHub 设置指南 - 启用自动部署

## 📋 前提条件

- ✅ 代码已推送到 GitHub 仓库
- ✅ `.github/workflows/deploy-web.yml` 文件已存在
- ✅ 你对仓库有管理员权限

## 🔧 必需设置

### 1️⃣ 启用 GitHub Pages（必须）⭐ 推荐新方法

GitHub Pages 现在支持两种部署方式，**推荐使用方式 A**：

#### 🆕 方式 A: GitHub Actions（推荐）✨

这是最新、最简单的方式，无需 gh-pages 分支！

1. **打开仓库页面**

   ```
   https://github.com/Richard-Ni/oled_bitmap_tool
   ```

2. **进入 Settings（设置）**
   - 点击仓库顶部的 `Settings` 标签页

3. **找到 Pages 设置**
   - 左侧菜单点击 `Pages`

4. **配置部署源** ⭐ 重点
   - **Source（源）**: 选择 `GitHub Actions` ✅
   - 就这么简单！无需选择分支

5. **完成**
   - 页面会显示配置已保存
   - 推送代码后自动部署

**优点**：

- ✅ 无需 gh-pages 分支
- ✅ 更快的部署速度
- ✅ 更清晰的权限管理
- ✅ GitHub 官方推荐方式

**配置截图说明：**

```
┌─────────────────────────────────────────────┐
│ Pages                                       │
├─────────────────────────────────────────────┤
│                                             │
│ Build and deployment                        │
│                                             │
│ Source                                      │
│ ┌─────────────────────────────────┐        │
│ │ GitHub Actions              ✓  │  ← 选这个！
│ └─────────────────────────────────┘        │
│                                             │
│ Configure a publishing source for your      │
│ GitHub Pages site.                          │
└─────────────────────────────────────────────┘
```

#### 方式 B: Deploy from a branch（传统方式）

如果你更喜欢传统方式：

1. **配置部署源**
   - **Source（源）**: 选择 `Deploy from a branch`
   - **Branch（分支）**:
     - 分支选择: `gh-pages`
     - 文件夹选择: `/ (root)`
   - 点击 `Save`（保存）

2. **等待初始化**
   - 第一次推送代码后，Actions 会自动创建 gh-pages 分支

**配置截图说明：**

```
┌─────────────────────────────────────────────┐
│ Pages                                       │
├─────────────────────────────────────────────┤
│                                             │
│ Source                                      │
│ ┌─────────────────────────────────┐        │
│ │ Deploy from a branch        ▼ │         │
│ └─────────────────────────────────┘        │
│                                             │
│ Branch                                      │
│ ┌──────────────┬─────────┬────────┐        │
│ │ gh-pages  ▼  │ /(root)▼│  Save  │        │
│ └──────────────┴─────────┴────────┘        │
│                                             │
└─────────────────────────────────────────────┘
```

**两种方式对比：**

| 特性 | GitHub Actions | Deploy from branch |
|------|----------------|-------------------|
| 配置难度 | ⭐ 简单 | ⭐⭐ 中等 |
| 是否需要 gh-pages 分支 | ❌ 不需要 | ✅ 需要 |
| 部署速度 | 🚀 快 | 🐢 稍慢 |
| 权限配置 | 自动 | 需手动设置 |
| GitHub 推荐 | ✅ | ⚠️ 旧方式 |

**💡 推荐**: 使用 **GitHub Actions** 方式（选项 A）

### 2️⃣ 配置 Actions 权限

#### 如果使用方式 A（GitHub Actions）

✅ **无需额外配置！** 权限已自动配置。

#### 如果使用方式 B（Deploy from branch）

需要手动配置权限：

1. **进入 Actions 设置**
   - Settings → 左侧菜单 `Actions` → `General`

2. **配置工作流权限**
   - 滚动到 **Workflow permissions** 部分
   - 选择 `Read and write permissions` （读写权限）
   - 勾选 `Allow GitHub Actions to create and approve pull requests`
   - 点击 `Save`

**为什么方式 B 需要这个？**

- Actions 需要写权限来创建和推送到 gh-pages 分支
- 方式 A 不需要 gh-pages 分支，所以不需要写权限

## ✅ 验证设置

### 方法 1: 推送代码触发部署

```bash
# 1. 提交所有更改
git add .
git commit -m "Initial deployment setup"

# 2. 推送到 main 分支
git push origin main

# 3. 查看 Actions 运行
# 进入仓库页面 → Actions 标签 → 查看 "Deploy to GitHub Pages"
```

### 方法 2: 手动触发工作流

1. 进入 `Actions` 标签页
2. 左侧选择 `Deploy to GitHub Pages`
3. 右侧点击 `Run workflow` 下拉菜单
4. 选择 `main` 分支
5. 点击绿色的 `Run workflow` 按钮

### 查看部署状态

**在 Actions 页面：**

- 🟡 黄色圆圈 = 正在运行
- ✅ 绿色勾号 = 部署成功
- ❌ 红色叉号 = 部署失败

**部署成功后：**

1. 回到 Settings → Pages
2. 会看到绿色提示框：

   ```
   ✓ Your site is published at https://richard-ni.github.io/oled_bitmap_tool/
   ```

3. 点击链接访问网站

## 🐛 常见问题

### ❌ 问题 1: 使用 GitHub Actions 方式时部署失败

**错误信息**: `Error: No deployment token found`

**解决方案**:
→ 确保在 Settings → Pages 中选择了 `GitHub Actions` 作为 Source
→ 重新推送代码触发部署

### ❌ 问题 2: 使用 Deploy from branch 方式时部署失败

**错误信息**: `Resource not accessible by integration` 或 `403`

**解决方案**:
→ 检查 Actions 权限（步骤 2️⃣）
→ 确保选择了 "Read and write permissions"

### ❌ 问题 3: Pages 显示 404

**症状**: 访问网站显示 404 Not Found

**可能原因**:

1. 首次部署还未完成
2. base-href 路径不正确
3. Pages 设置未正确配置

**解决方案**:

```bash
# 1. 检查 Actions 是否成功
# 进入 Actions 页面，确保看到绿色勾号

# 2. 检查 base-href 是否正确
# 应该是 /oled_bitmap_tool/ （仓库名）

# 3. 等待几分钟
# GitHub Pages 首次部署可能需要 5-10 分钟生效
```

### ❌ 问题 4: 看不到 Settings 标签

**原因**: 你不是仓库管理员

**解决方案**:

- Fork 仓库到你自己的账号
- 或联系仓库所有者授予权限

### ❌ 问题 5: 找不到 GitHub Actions 选项

**原因**: 仓库可能是私有的且未开通 Pages

**解决方案**:

- 公开仓库：Settings → 底部 Danger Zone → Change visibility → Make public
- 或升级到 GitHub Pro/Team（私有仓库也可用 Pages）

## 📊 完整设置步骤（检查清单）

### 🆕 使用 GitHub Actions 方式（推荐）

按顺序完成以下步骤：

- [ ] 1. 代码已推送到 GitHub
- [ ] 2. Settings → Pages → Source 选择 `GitHub Actions`
- [ ] 3. 推送代码或手动触发 Actions
- [ ] 4. Actions → 等待绿色勾号（约 2-3 分钟）
- [ ] 5. Settings → Pages → 查看网站链接
- [ ] 6. 访问网站测试

**就这么简单！只需 6 步！**

### 📜 使用 Deploy from branch 方式（传统）

按顺序完成以下步骤：

- [ ] 1. 代码已推送到 GitHub
- [ ] 2. Settings → Pages → Deploy from a branch
- [ ] 3. 选择 gh-pages 分支，/ (root) 目录
- [ ] 4. 点击 Save
- [ ] 5. Settings → Actions → General → Read and write permissions
- [ ] 6. 点击 Save
- [ ] 7. 推送代码或手动触发 Actions
- [ ] 8. Actions → 等待绿色勾号（约 2-3 分钟）
- [ ] 9. Settings → Pages → 复制网站链接
- [ ] 10. 访问网站测试

## 🎯 预期结果

全部配置完成后：

```bash
# 每次推送 main 分支
git push origin main

# ↓↓↓ 自动触发 ↓↓↓

1. GitHub Actions 开始运行
2. 安装 Flutter 环境
3. 构建 Web 版本
4. 部署到 gh-pages 分支
5. 网站自动更新（约 2-3 分钟）

# ↓↓↓ 访问网站 ↓↓↓

https://richard-ni.github.io/oled_bitmap_tool/
```

## 📸 设置截图位置

**Settings → Pages 页面应该显示：**

```
┌────────────────────────────────────────────────┐
│ GitHub Pages                                   │
├────────────────────────────────────────────────┤
│                                                │
│ ✓ Your site is live at                        │
│   https://richard-ni.github.io/oled_bitmap_t...│
│                                                │
│ Visit site [按钮]                             │
│                                                │
│ Your site is published from the gh-pages       │
│ branch in the / (root) folder.                │
└────────────────────────────────────────────────┘
```

## 🔗 快速链接

完成设置后，保存这些链接：

- **网站地址**: `https://richard-ni.github.io/oled_bitmap_tool/`
- **Actions 页面**: `https://github.com/Richard-Ni/oled_bitmap_tool/actions`
- **Pages 设置**: `https://github.com/Richard-Ni/oled_bitmap_tool/settings/pages`

## 💡 小提示

1. **第一次部署最慢**（3-4 分钟），后续更快（2-3 分钟）
2. **部署状态**可以在 README 顶部的徽章看到
3. **每次推送**都会自动部署，无需手动操作
4. **自定义域名**需要在 Pages 设置中配置（可选）

---

**需要帮助？** 查看 [GitHub-Actions部署指南.md](GitHub-Actions部署指南.md) 的详细故障排查部分。
