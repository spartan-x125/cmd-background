# Windows Terminal 背景图片轮播

## 中文说明

### 功能

本项目使用单个 PowerShell 脚本为 Windows Terminal 配置随机背景图片轮播。

- 从 `C:\img` 读取图片。
- 登录 Windows 后自动启动后台轮播。
- 每 `10` 分钟随机切换一次背景图。
- 将 Windows Terminal 设置为当前用户的默认终端应用。
- 对 CMD、Windows PowerShell 和其他 Windows Terminal profile 使用统一外观。

默认外观设置：

| 设置 | 值 |
| --- | --- |
| 窗口不透明度 | `100%` |
| 背景图不透明度 | `60%` |
| 文字颜色 | `#CCCCCC` |
| 图片缩放方式 | `uniformToFill` |
| 轮播时间 | `600` 秒 |

### 环境要求

- 已安装 Windows Terminal。
- 将图片放入 `C:\img`。
- 支持格式：`.jpg`、`.jpeg`、`.png`、`.bmp`、`.gif`、`.tif`、`.tiff`。

经典 `conhost.exe` 控制台不支持图片背景。本脚本会将 Windows Terminal 设置为默认终端，因此使用 `Win+R` 输入 `cmd` 或 `powershell` 时，也会通过 Windows Terminal 打开。

### 安装

在 PowerShell 中运行：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Install
```

安装操作会：

1. 清理旧版脚本留下的启动钩子和后台进程。
2. 设置 Windows Terminal 为当前用户的默认终端。
3. 立即随机选择一张背景图。
4. 创建登录自启动快捷方式。
5. 启动后台轮播进程。

安装完成后，请关闭旧的终端窗口，再重新打开 CMD 或 PowerShell。

### 使用方式

立即随机切换一次：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Once
```

启动后台轮播：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Run
```

通常无需手动启动轮播，因为登录后会自动运行。

停止后台轮播：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Stop
```

卸载：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Uninstall
```

卸载会停止轮播并删除登录自启动快捷方式，但不会删除图片或脚本文件。

### 自定义参数

脚本默认使用 `C:\img`，每 `600` 秒切换一次图片。可以通过参数修改：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 `
  -Action Run `
  -ImageDirectory "D:\Pictures\Terminal" `
  -IntervalSeconds 900
```

### 常见问题

#### 新窗口没有背景图

1. 确认 Windows Terminal 已安装。
2. 确认 `C:\img` 中至少有一张受支持的图片。
3. 重新执行安装命令。
4. 关闭旧窗口，再重新打开 CMD 或 PowerShell。

#### 卡巴斯基删除脚本

脚本会修改当前用户的 Windows Terminal 配置，并创建登录自启动快捷方式。安全软件可能将这些操作误判为可疑行为。

请将以下文件加入卡巴斯基信任列表，然后重新安装：

```text
D:\code\cmd-background\terminal-background.ps1
```

#### 为什么不是每次打开窗口都立刻换图？

为了避免 CMD 或 PowerShell 窗口自动最小化、隐藏窗口和空白标签页问题，本版本不向 shell 注入启动钩子。背景图会在登录时随机选择，并在后台每 `10` 分钟切换一次。

### 文件说明

| 文件 | 用途 |
| --- | --- |
| `terminal-background.ps1` | 安装、运行、停止和卸载轮播功能 |
| `README.md` | 使用说明 |

---

# Windows Terminal Background Carousel

## English Guide

### Features

This project uses a single PowerShell script to configure a random background image carousel for Windows Terminal.

- Reads images from `C:\img`.
- Starts the background carousel automatically after Windows login.
- Selects a random background image every `10` minutes.
- Sets Windows Terminal as the default terminal application for the current user.
- Applies the same appearance to CMD, Windows PowerShell, and other Windows Terminal profiles.

Default appearance:

| Setting | Value |
| --- | --- |
| Window opacity | `100%` |
| Background image opacity | `60%` |
| Foreground color | `#CCCCCC` |
| Image stretch mode | `uniformToFill` |
| Carousel interval | `600` seconds |

### Requirements

- Windows Terminal must be installed.
- Place images in `C:\img`.
- Supported formats: `.jpg`, `.jpeg`, `.png`, `.bmp`, `.gif`, `.tif`, `.tiff`.

Classic `conhost.exe` consoles do not support image backgrounds. This script sets Windows Terminal as the default terminal application, so entering `cmd` or `powershell` after pressing `Win+R` opens the shell through Windows Terminal.

### Installation

Run this command in PowerShell:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Install
```

The installation action will:

1. Remove startup hooks and background processes left by older versions.
2. Set Windows Terminal as the default terminal for the current user.
3. Select a random background image immediately.
4. Create a login startup shortcut.
5. Start the background carousel process.

After installation, close existing terminal windows and reopen CMD or PowerShell.

### Usage

Select a new random image immediately:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Once
```

Start the carousel:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Run
```

You normally do not need to start the carousel manually because it runs automatically after login.

Stop the carousel:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Stop
```

Uninstall:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 -Action Uninstall
```

Uninstall stops the carousel and removes the login startup shortcut. It does not delete images or the script file.

### Custom Parameters

The script uses `C:\img` and changes the image every `600` seconds by default. Override these values with parameters:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\code\cmd-background\terminal-background.ps1 `
  -Action Run `
  -ImageDirectory "D:\Pictures\Terminal" `
  -IntervalSeconds 900
```

### Troubleshooting

#### A new window has no background image

1. Confirm that Windows Terminal is installed.
2. Confirm that `C:\img` contains at least one supported image.
3. Run the installation command again.
4. Close old windows and reopen CMD or PowerShell.

#### Kaspersky deletes the script

The script updates the current user's Windows Terminal settings and creates a login startup shortcut. Security software may flag these operations.

Add the following file to Kaspersky's trusted list, then reinstall:

```text
D:\code\cmd-background\terminal-background.ps1
```

#### Why does the image not change immediately every time a window opens?

To avoid minimized CMD or PowerShell windows, hidden windows, and blank tabs, this version does not inject shell startup hooks. It selects a random image at login and changes it every `10` minutes in the background.

### Files

| File | Purpose |
| --- | --- |
| `terminal-background.ps1` | Installs, runs, stops, and uninstalls the carousel |
| `README.md` | Documentation |
