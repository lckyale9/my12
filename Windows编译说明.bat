@echo off
chcp 65001 >nul
echo ============================================================
echo   MyVCam 虚拟相机插件 - Windows 编译辅助脚本
echo ============================================================
echo.
echo 由于 iOS 越狱插件必须在 macOS 上用 Theos 编译，
echo Windows 电脑需要通过以下方式之一获取 Mac 环境：
echo.
echo ============================================================
echo   方案一：GitHub Codespaces（免费，推荐）
echo ============================================================
echo.
echo 步骤：
echo 1. 注册 GitHub 账号 https://github.com/signup
echo 2. 新建一个仓库，把 MyVCam 文件夹上传上去
echo 3. 打开 https://github.com/你的用户名/仓库名
echo 4. 点击绿色 "Code" 按钮 → 选择 "Codespaces" 标签
echo 5. 点击 "New codespace" → 选择 "macOS" 机器类型
echo 6. 等待 Mac 环境启动（约 1-2 分钟）
echo 7. 在终端中依次执行以下命令：
echo.
echo ============================================================
echo   以下命令在 Codespaces 终端中执行：
echo ============================================================
echo.
echo # 安装 Theos
echo export THEOS=~/theos
echo bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"
echo.
echo # 进入项目目录
echo cd /workspaces/你的仓库名/MyVCam
echo.
echo # 编译打包
echo make package
echo.
echo # 编译成功后，.deb 文件在 ./packages/ 目录下
echo.
echo # 下载 .deb 文件到本地：
echo # 在 Codespaces 界面右键 .deb 文件 → Download
echo.
echo ============================================================
echo.
echo ============================================================
echo   方案二：本地安装 WSL + Ubuntu（免费，无需联网）
echo ============================================================
echo.
echo 步骤：
echo 1. 以管理员身份打开 PowerShell
echo 2. 执行: wsl --install
echo 3. 重启电脑
echo 4. 打开 Ubuntu 终端
echo 5. 安装交叉编译工具链（较复杂，不推荐新手）
echo.
echo 注意：WSL 方案只能交叉编译，需要手动配置 iOS SDK
echo 和工具链，非常麻烦，推荐使用方案一
echo.
echo ============================================================
echo.
echo ============================================================
echo   方案三：租用云端 Mac（最省事，约 0.5-1 元/小时）
echo ============================================================
echo.
echo 推荐：
echo   - MacStadium: https://www.macstadium.com
echo   - AWS EC2 Mac: https://aws.amazon.com/ec2/instance-types/mac/
echo   - MacinCloud: https://www.macincloud.com（有免费试用）
echo.
echo 连接后 SSH 到 Mac，执行方案一中的编译命令即可
echo.
echo ============================================================
pause
