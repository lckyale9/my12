#!/bin/bash
# ============================================================
# MyVCam 一键编译脚本 (在 macOS / GitHub Codespaces 中运行)
# ============================================================

set -e

echo "============================================================"
echo "  MyVCam 虚拟相机插件 - 一键编译脚本"
echo "============================================================"
echo ""

# 检测系统
if [[ "$(uname)" != "Darwin" ]]; then
    echo "❌ 错误：此脚本必须在 macOS 上运行"
    echo "   你当前在: $(uname -s)"
    exit 1
fi

echo "✅ macOS 系统检测通过"

# 检查/安装 Theos
if [ ! -d "$HOME/theos" ]; then
    echo ""
    echo "📦 安装 Theos (越狱开发工具链)..."
    export THEOS=$HOME/theos
    bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)" || {
        echo "❌ Theos 安装失败"
        exit 1
    }
    echo "✅ Theos 安装完成"
else
    echo "✅ Theos 已安装"
fi

export THEOS=$HOME/theos
export PATH=$THEOS/bin:$PATH

# 检查 Xcode Command Line Tools
if ! xcode-select -p &>/dev/null; then
    echo ""
    echo "📦 安装 Xcode Command Line Tools..."
    xcode-select --install || echo "⚠ 请手动在弹出的对话框中点击安装"
    echo "⏳ 等待安装完成（可能需要几分钟）..."
    sleep 5
fi

# 接受 Xcode 许可
if ! sudo xcodebuild -license accept 2>/dev/null; then
    echo "⚠ 无法自动接受 Xcode 许可，尝试继续..."
fi

echo ""
echo "============================================================"
echo "  开始编译 MyVCam"
echo "============================================================"
echo ""

# 找到项目目录
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ -f "$SCRIPT_DIR/Makefile" ]; then
    PROJECT_DIR="$SCRIPT_DIR"
elif [ -f "$SCRIPT_DIR/MyVCam/Makefile" ]; then
    PROJECT_DIR="$SCRIPT_DIR/MyVCam"
else
    echo "❌ 找不到 Makefile，请在 MyVCam 项目目录中运行此脚本"
    exit 1
fi

echo "📁 项目目录: $PROJECT_DIR"
cd "$PROJECT_DIR"

# 清理旧编译
echo "🧹 清理旧编译文件..."
make clean 2>/dev/null || true

# 编译
echo ""
echo "🔨 编译中..."
make package || {
    echo ""
    echo "❌ 编译失败！尝试以下修复："
    echo ""
    echo "1. 检查 Theos: ls ~/theos/bin/theos"
    echo "2. 检查 Xcode: xcode-select -p"
    echo "3. 安装 SDK: \$THEOS/bin/theos sdks install iphoneos16.5"
    echo "4. 如果 Preferences 框架报错，编辑 Makefile 删除 SUBPROJECTS 行"
    echo ""
    exit 1
}

echo ""
echo "============================================================"
echo "  ✅ 编译成功！"
echo "============================================================"
echo ""

# 显示生成的 .deb 文件
DEB_FILE=$(find ./packages -name "*.deb" -type f | head -1)

if [ -n "$DEB_FILE" ]; then
    echo "📦 deb 文件: $DEB_FILE"
    echo "📐 文件大小: $(du -h "$DEB_FILE" | cut -f1)"
    echo ""
    echo "============================================================"
    echo "  下一步：安装到 iPhone"
    echo "============================================================"
    echo ""
    echo "方法1 (SSH):"
    echo "  scp $DEB_FILE root@手机IP:/var/mobile/Documents/"
    echo "  ssh root@手机IP"
    echo "  dpkg -i /var/mobile/Documents/$(basename $DEB_FILE)"
    echo "  killall -9 SpringBoard mediaserverd"
    echo ""
    echo "方法2 (手动):"
    echo "  下载 $DEB_FILE 到电脑 → 传到 iPhone → Filza/Sileo 安装"
    echo ""
else
    echo "⚠ 未找到 .deb 文件，请检查 packages/ 目录"
fi
