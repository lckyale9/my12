# MyVCam - 虚拟相机越狱插件 编译教程

## 项目文件说明

```
MyVCam/
├── Makefile                          # 主编译配置 (Theos)
├── control                           # deb包信息 (包名、版本、依赖)
├── MyVCam.plist                      # 注入目标配置 (mediaserverd, SpringBoard)
├── MyVCam/
│   └── Tweak.xm                      # 核心代码 (~1100行)
│                                      # - 视频引擎 (AVAssetReader读取帧)
│                                      # - 摄像头帧替换 (hook AVCaptureVideoDataOutput)
│                                      # - 悬浮窗控制面板 (SpringBoard上)
│                                      # - 10层越狱隐藏 (文件/进程/环境/URL等)
├── MyVCamPrefs/
│   ├── Makefile                      # 设置面板编译配置
│   └── MyVCamPrefsListController.mm  # 设置界面控制器 (PHPicker选视频)
├── entry/
│   └── MyVCamPrefs.plist             # 设置App入口注册
└── layout/
    └── Library/PreferenceLoader/Preferences/
        └── MyVCam.plist              # PreferenceLoader 入口
```

## 第一步：准备编译环境 (Mac电脑)

你需要一台 Mac 电脑（Intel 或 Apple Silicon 芯片均可）。

### 1.1 安装 Xcode

从 Mac App Store 安装 Xcode（免费），或者安装 Xcode Command Line Tools：

```bash
xcode-select --install
```

如果安装了完整 Xcode，切换到它：

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

接受许可协议：

```bash
sudo xcodebuild -license accept
```

### 1.2 安装 Theos (越狱开发工具链)

Theos 是 iOS 越狱插件的标准编译工具链。

```bash
# 1. 安装 Theos 到 ~/theos
export THEOS=~/theos
bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"

# 2. 添加到你的 shell 配置 (~/.zshrc 或 ~/.bash_profile)
echo 'export THEOS=~/theos' >> ~/.zshrc
source ~/.zshrc

# 3. 验证安装
ls ~/theos/bin/theos
# 应该显示: /Users/你的用户名/theos/bin/theos
```

### 1.3 安装 iOS SDK (Theos需要的)

Theos 需要一个 iOS SDK 来编译。最新版 Theos 通常自带，如果没有：

```bash
# Theos 会自动下载，或手动指定
$THEOS/bin/theos sdks
# 列出可用的SDK
```

## 第二步：编译插件

### 2.1 把项目复制到 Mac

把整个 `MyVCam` 文件夹复制到你的 Mac 上，比如放到桌面或 Documents。

### 2.2 编译打包

打开 Mac 的终端 (Terminal.app)：

```bash
# 1. 进入项目目录
cd ~/Desktop/MyVCam

# 2. 清理之前的编译 (如果有)
make clean

# 3. 编译并打包为 .deb
make package

# 如果编译成功，你会看到类似输出：
# > Making all for architecture arm64
# > Preprocessing Tweak.xm
# > Compiling Tweak.xm (arm64)
# > Linking tweak MyVCam (arm64)
# > Signing MyVCam
# > Packaging MyVCam
# > dpkg-deb: building package `com.myvcam.tweak' ...
# > ** Package Built Successfully **
```

编译成功后，.deb 文件在：

```
./packages/com.myvcam.tweak_1.0.0_iphoneos-arm64.deb
```

### 2.3 如果编译出错

常见问题和解决方法：

```bash
# 错误: "Theos not found"
# 解决: 确认环境变量
echo $THEOS
# 应该输出: /Users/你的用户名/theos

# 错误: "SDK not found"
# 解决: 手动下载SDK
$THEOS/bin/theos sdks install iphoneos16.5

# 错误: "Cannot find UIKit framework"
# 解决: 检查Xcode路径
xcode-select -p
# 应该输出: /Applications/Xcode.app/Contents/Developer

# 错误: "Privacy manifest missing" (iOS 17+ Xcode)
# 解决: 不影响编译，忽略即可

# 错误: "ld: framework not found Preferences"
# 解决: Preferences是私有框架，Theos通常自带
# 如果确实找不到，可以去掉 MyVCamPrefs 子项目
# 编辑主 Makefile，删除 SUBPROJECTS = MyVCamPrefs 这行
```

## 第三步：安装到 iPhone

### 方法 A: 通过 AirDrop / 微信 / 邮件 传输

1. 把 `.deb` 文件传到 iPhone
2. 在 iPhone 上用 **Filza** 打开 .deb 文件 → 点击"安装"
3. 或者用 **Sileo** → 搜索本地包 → 安装

### 方法 B: 通过 SSH 安装 (推荐)

```bash
# 1. 在 iPhone 上安装 OpenSSH
#    打开 Sileo → 搜索 "OpenSSH" → 安装

# 2. 在 iPhone 上开启 SSH
#    设置 → 开发者 → (如果没有就用 NewTerm 或终端)
#    或者直接用终端: 默认已开启

# 3. 查看 iPhone 的 IP 地址
#    设置 → Wi-Fi → 点击已连接的网络名 → 查看 IP地址
#    例如: 192.168.1.105

# 4. 在 Mac 终端上操作:
# 4.1 传输 .deb 到手机
scp ~/Desktop/MyVCam/packages/com.myvcam.tweak_*.deb root@192.168.1.105:/var/mobile/Documents/

#    (首次连接会问 yes/no，输入 yes)
#    (默认密码是: alpine)

# 4.2 SSH 登录手机
ssh root@192.168.1.105
#    输入密码: alpine

# 4.3 安装 deb 包
dpkg -i /var/mobile/Documents/com.myvcam.tweak_*.deb

# 4.4 重启 SpringBoard 和 mediaserverd
killall -9 SpringBoard
killall -9 mediaserverd

# 4.5 退出 SSH
exit
```

### 方法 C: 通过巨魔商店 (TrollStore) 安装

如果你的 iPhone 装了 TrollStore：
1. 把 .deb 文件传到手机
2. 用 Filza 或其他工具解压 .deb
3. 把 .app 提取出来
4. 用 TrollStore 安装 .app

**注意：** 此方法不一定适用于所有 tweak，推荐用方法 B。

## 第四步：使用插件

安装成功后：

### 4.1 悬浮窗控制
- 桌面左上角会出现一个 **相机图标悬浮按钮**
- 点击展开控制面板：
  - **播放/暂停** — 控制视频播放
  - **反转** — 水平镜像翻转
  - **槽位 1/2/3** — 灰色=空，绿色=有视频，黄色=当前使用
  - **开始/停止替换** — 全局开关

### 4.2 设置面板
- 打开 **设置 → MyVCam**
- 启用虚拟相机开关
- 点击槽位选择视频（从相册选取）
- 开启/关闭水平反转、悬浮窗、越狱隐藏

### 4.3 查看日志 (调试用)

如果安装后没有效果，SSH 到手机查看日志：

```bash
# 方法1: 实时日志
log stream --predicate 'subsystem == "MyVCam"' --level debug

# 方法2: 过滤输出
log stream --predicate 'eventMessage contains "MyVCam"' --level debug

# 常见问题:
# "Video file not found" → 视频路径不对，重新在设置中选择
# "Reader failed" → 视频格式不兼容，换成 .mp4
# "Proxy installed" → 正常，说明注入成功
```

## 常见编译问题排查

| 问题 | 原因 | 解决 |
|------|------|------|
| `make: theos: No such file` | THEOS 环境变量未设置 | `export THEOS=~/theos` |
| `SDK not found` | 缺少 iOS SDK | `$THEOS/bin/theos sdks install iphoneos16.5` |
| `Cannot find 'Preferences/PrefsBaseController.h'` | 缺少 Preferences 私有头文件 | 删除 SUBPROJECTS 行，只用 tweak 不用设置面板 |
| `Undefined symbol for architecture arm64` | 链接错误 | 检查 Makefile 中的 FRAMEWORKS |
| `Multiple %hookf for same function` | 有重复的 hook | 检查是否有重复的 %hookf 定义 |

## 卸载插件

```bash
# SSH 到手机后执行:
dpkg -r com.myvcam.tweak
killall -9 SpringBoard mediaserverd
```
