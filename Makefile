# OLED Bitmap Tool Makefile
# Flutter Linux 应用构建脚本

.PHONY: help build debug run clean install deps outdated format analyze appimage build-web run-web serve-web clean-web deploy-web

# 默认目标
.DEFAULT_GOAL := help

# 颜色定义
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

# 项目信息
APP_NAME := oled_bitmap_tool
VERSION := 2.0.0
BUILD_DIR := build/linux/x64/release/bundle
DEBUG_BUILD_DIR := build/linux/x64/debug/bundle
INSTALL_DIR := /opt/$(APP_NAME)
DESKTOP_FILE := $(APP_NAME).desktop

help: ## 显示此帮助信息
	@echo "$(BLUE)OLED Bitmap Tool - 构建工具$(NC)"
	@echo ""
	@echo "$(GREEN)可用命令:$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(BLUE)示例:$(NC)"
	@echo "  make deps         # 首次使用，获取依赖"
	@echo "  make build        # 构建 Release 版本"
	@echo "  make run          # 运行应用"
	@echo "  make clean        # 清理构建文件"

deps: ## 获取 Flutter 依赖包
	@echo "$(BLUE)正在获取依赖...$(NC)"
	flutter pub get
	@echo "$(GREEN)✓ 依赖获取完成$(NC)"

build: ## 构建 Release 版本
	@echo "$(BLUE)正在构建 Release 版本...$(NC)"
	flutter build linux --release
	@echo "$(GREEN)✓ 构建完成: $(BUILD_DIR)/$(APP_NAME)$(NC)"

debug: ## 构建 Debug 版本
	@echo "$(BLUE)正在构建 Debug 版本...$(NC)"
	flutter build linux --debug
	@echo "$(GREEN)✓ 构建完成: $(DEBUG_BUILD_DIR)/$(APP_NAME)$(NC)"

build-web: ## 构建 Web 版本
	@echo "$(BLUE)正在构建 Web 版本...$(NC)"
	flutter build web --release
	@echo "$(GREEN)✓ Web 构建完成: build/web$(NC)"
	@echo "$(YELLOW)提示: 使用 'make run-web' 运行本地服务器预览$(NC)"

run: ## 运行应用（Debug 模式）
	@echo "$(BLUE)启动应用...$(NC)"
	flutter run -d linux

run-release: build ## 运行 Release 版本
	@echo "$(BLUE)运行 Release 版本...$(NC)"
	./$(BUILD_DIR)/$(APP_NAME)

run-web: ## 运行 Web 版本（开发模式）
	@echo "$(BLUE)启动 Web 应用（浏览器）...$(NC)"
	flutter run -d chrome

serve-web: build-web ## 启动本地 HTTP 服务器预览 Web 版本
	@echo "$(BLUE)启动本地服务器...$(NC)"
	@echo "$(YELLOW)在浏览器访问: http://localhost:8000$(NC)"
	@cd build/web && python3 -m http.server 8000

clean: ## 清理构建文件
	@echo "$(YELLOW)清理构建文件...$(NC)"
	flutter clean
	rm -rf build/
	@echo "$(GREEN)✓ 清理完成$(NC)"

clean-all: clean ## 完全清理（包括依赖）
	@echo "$(YELLOW)完全清理（包括依赖缓存）...$(NC)"
	rm -rf .dart_tool/
	rm -rf .flutter-plugins
	rm -rf .flutter-plugins-dependencies
	@echo "$(GREEN)✓ 完全清理完成$(NC)"

clean-web: ## 清理 Web 构建文件
	@echo "$(YELLOW)清理 Web 构建文件...$(NC)"
	rm -rf build/web
	@echo "$(GREEN)✓ Web 构建文件已清理$(NC)"

deploy-web: build-web ## 显示 Web 部署说明
	@echo "$(BLUE)Web 部署说明$(NC)"
	@echo "=================="
	@echo "1. 构建产物位置: build/web/"
	@echo "2. 部署方式选择："
	@echo "   $(YELLOW)• GitHub Pages:$(NC)"
	@echo "     - 将 build/web 目录内容推送到 gh-pages 分支"
	@echo "     - 在仓库设置中启用 GitHub Pages"
	@echo "   $(YELLOW)• Nginx/Apache:$(NC)"
	@echo "     - 将 build/web 目录内容复制到 Web 服务器根目录"
	@echo "     - 配置服务器支持单页应用（SPA）路由"
	@echo "   $(YELLOW)• Firebase/Vercel/Netlify:$(NC)"
	@echo "     - 使用各平台的 CLI 工具部署 build/web 目录"
	@echo "3. 测试部署："
	@echo "   - 运行 'make serve-web' 在本地测试"
	@echo ""
	@echo "$(GREEN)✓ Web 版本已构建，可以开始部署$(NC)"

format: ## 格式化 Dart 代码
	@echo "$(BLUE)格式化代码...$(NC)"
	dart format lib/ test/
	@echo "$(GREEN)✓ 格式化完成$(NC)"

analyze: ## 分析代码质量
	@echo "$(BLUE)分析代码...$(NC)"
	flutter analyze || echo "$(YELLOW)⚠ 发现一些代码质量问题，请查看上方输出$(NC)"
	@echo "$(GREEN)✓ 分析完成$(NC)"

test: ## 运行测试
	@echo "$(BLUE)运行测试...$(NC)"
	flutter test
	@echo "$(GREEN)✓ 测试完成$(NC)"

outdated: ## 检查过期的依赖包
	@echo "$(BLUE)检查过期的依赖包...$(NC)"
	flutter pub outdated

upgrade: ## 升级依赖包
	@echo "$(BLUE)升级依赖包...$(NC)"
	flutter pub upgrade
	@echo "$(GREEN)✓ 升级完成$(NC)"

appimage: build ## 构建 AppImage（需要先运行构建脚本）
	@echo "$(BLUE)构建 AppImage...$(NC)"
	@if [ -f scripts/build_appimage.sh ]; then \
		bash scripts/build_appimage.sh; \
		echo "$(GREEN)✓ AppImage 构建完成$(NC)"; \
	else \
		echo "$(RED)✗ 未找到 AppImage 构建脚本$(NC)"; \
		exit 1; \
	fi

install: build ## 安装应用到系统（需要 sudo）
	@echo "$(BLUE)安装应用到系统...$(NC)"
	@if [ "$$(id -u)" -ne 0 ]; then \
		echo "$(RED)✗ 需要 root 权限，请使用: sudo make install$(NC)"; \
		exit 1; \
	fi
	@echo "创建安装目录..."
	mkdir -p $(INSTALL_DIR)
	@echo "复制应用文件..."
	cp -r $(BUILD_DIR)/* $(INSTALL_DIR)/
	@echo "创建桌面快捷方式..."
	@echo "[Desktop Entry]" > /usr/share/applications/$(DESKTOP_FILE)
	@echo "Name=OLED Bitmap Tool" >> /usr/share/applications/$(DESKTOP_FILE)
	@echo "Name[zh_CN]=OLED 点阵取模工具" >> /usr/share/applications/$(DESKTOP_FILE)
	@echo "Comment=OLED bitmap converter and font generator" >> /usr/share/applications/$(DESKTOP_FILE)
	@echo "Comment[zh_CN]=OLED 点阵取模与字库生成工具" >> /usr/share/applications/$(DESKTOP_FILE)
	@echo "Exec=$(INSTALL_DIR)/$(APP_NAME)" >> /usr/share/applications/$(DESKTOP_FILE)
	@echo "Icon=$(INSTALL_DIR)/data/flutter_assets/assets/icon.png" >> /usr/share/applications/$(DESKTOP_FILE)
	@echo "Terminal=false" >> /usr/share/applications/$(DESKTOP_FILE)
	@echo "Type=Application" >> /usr/share/applications/$(DESKTOP_FILE)
	@echo "Categories=Development;Graphics;" >> /usr/share/applications/$(DESKTOP_FILE)
	@echo "创建符号链接..."
	ln -sf $(INSTALL_DIR)/$(APP_NAME) /usr/local/bin/$(APP_NAME)
	@echo "$(GREEN)✓ 安装完成！可以通过命令 '$(APP_NAME)' 或应用菜单启动$(NC)"

uninstall: ## 卸载应用（需要 sudo）
	@echo "$(YELLOW)卸载应用...$(NC)"
	@if [ "$$(id -u)" -ne 0 ]; then \
		echo "$(RED)✗ 需要 root 权限，请使用: sudo make uninstall$(NC)"; \
		exit 1; \
	fi
	rm -rf $(INSTALL_DIR)
	rm -f /usr/share/applications/$(DESKTOP_FILE)
	rm -f /usr/local/bin/$(APP_NAME)
	@echo "$(GREEN)✓ 卸载完成$(NC)"

doctor: ## 检查 Flutter 环境
	@echo "$(BLUE)检查 Flutter 环境...$(NC)"
	flutter doctor -v

info: ## 显示项目信息
	@echo "$(BLUE)项目信息$(NC)"
	@echo "=================="
	@echo "应用名称: $(APP_NAME)"
	@echo "版本: $(VERSION)"
	@echo "构建目录: $(BUILD_DIR)"
	@echo "安装目录: $(INSTALL_DIR)"
	@echo ""
	@if [ -f $(BUILD_DIR)/$(APP_NAME) ]; then \
		echo "$(GREEN)✓ Release 版本已构建$(NC)"; \
		ls -lh $(BUILD_DIR)/$(APP_NAME); \
	else \
		echo "$(YELLOW)⚠ Release 版本未构建$(NC)"; \
	fi

# 快速开发循环
dev: ## 开发模式（获取依赖、分析、运行）
	@echo "$(BLUE)开发模式启动...$(NC)"
	@make deps
	@make analyze
	@make run

# CI/CD 使用
ci: ## CI/CD 流程（依赖、分析、测试、构建）
	@echo "$(BLUE)执行 CI/CD 流程...$(NC)"
	@make deps
	@make analyze
	@make test
	@make build
	@echo "$(GREEN)✓ CI/CD 流程完成$(NC)"
