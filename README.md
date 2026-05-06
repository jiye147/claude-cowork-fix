# Claude Desktop Cowork + Bash 修复指南

## 问题症状

- Claude Desktop 显示 "需要重新安装" / "Workspace still starting"
- Cowork 无法启动，bash 不可用
- 日志出现 `yukonSilver not supported (status=unsupported)`

## 根因

**三个条件缺一不可：**

1. **Hyper-V 完整安装** — Windows 家庭版默认不含 Hyper-V，需通过 DISM 手动安装
2. **用户加入 Hyper-V Administrators 组** — 否则无权限创建 VM（报 `HYPERVISOR_SERVICE_ERROR`）
3. **文件级硬链接** — MSIX 版 Claude Desktop 有两层代码读写不同路径：

| 层 | 路径 |
|---|---|
| Node.js（下载 VM 文件） | `%LOCALAPPDATA%\Claude-3p\vm_bundles\` |
| Swift（启动 Hyper-V VM） | `%LOCALAPPDATA%\Packages\Claude_xxx\...\Claude-3p\vm_bundles\` |

MSIX 容器**不跟随目录链接**（Junction），必须用**文件级硬链接**（Hardlink）连接两个路径。每 0.5 秒监控 Local 目录，新文件出现时立即在 Package 路径创建硬链接。

## 修复（2 步）

### 第 1 步：以**管理员**运行 `setup-hyperv.bat`

安装 Hyper-V 并将当前用户加入 Hyper-V 管理员组，完成后**重启电脑**。

### 第 2 步：重启后运行 `setup-monitor.ps1`

```
powershell -File setup-monitor.ps1
```

自动部署监控脚本 + 开机自启，无需任何配置。

## 文件说明

```
├── setup-hyperv.bat         # 管理员运行：安装 Hyper-V + 权限
├── setup-monitor.ps1        # 用户运行：部署监控 + 自启
├── scripts/vm-monitor.ps1   # 核心：硬链接同步脚本
└── startup/claude-vm-monitor.vbs  # 开机静默启动脚本
```

## 原理

`vm-monitor.ps1` 每 0.5 秒检查 Local 路径，新文件出现时立即在 Package 路径创建硬链接。MSIX 的 Swift 层通过硬链接读取到文件，VM 正常启动。

## 已知问题

### 启动后白屏约 30-35 秒

这是正常现象。Hyper-V VM 启动各阶段耗时：

| 阶段 | 耗时 |
|---|---|
| VM Boot | < 1 秒 |
| Guest 连接（Linux 内核启动） | ~20 秒 |
| SDK 安装 | ~7 秒 |
| **总计** | **~35 秒** |

白屏期间 VM 正在后台启动，等待即可。

## 许可证

MIT
