# AK加速器完整卸载清单

生成日期: 2026-05-23

---

## 1. 主程序目录

**路径**: `C:\ProgramData\AKPlatform\` (整个目录)

**核心文件**:
| 文件 | 大小 | 说明 |
|------|------|------|
| AK.exe | 2.4MB | 主程序 |
| AKCore.dll | 1.2MB | 核心模块 |
| AKKernel.dll | 1.7MB | 内核模块 |
| AkDriverDll.dll | 3.4MB | 驱动模块 |
| AKVpn.dll | 363KB | VPN模块 |
| HttpProxy.exe | 3.6MB | HTTP代理 |
| WintunSocks.exe | 1MB | VPN隧道 |
| dropsprocess.exe | 492KB | 进程终止工具 |
| Update.exe | 268KB | 更新程序 |
| Uninstall.exe | 401KB | 卸载程序 |

**证书文件** (已重命名为.bak):
| 文件 | 说明 |
|------|------|
| ca.crt.bak | MITM根证书 |
| ca.cer.bak | 同上 |
| client.p12.bak | 客户端证书 |

**LSP模块**:
| 文件 | 说明 |
|------|------|
| aklsp.dll | 32位LSP |
| aklsp64.dll | 64位LSP |

**配置目录**:
- `C:\ProgramData\AKPlatform\config\` - 配置文件
- `C:\ProgramData\AKPlatform\log\` - 日志文件
- `C:\ProgramData\AKPlatform\cache\` - 缓存
- `C:\ProgramData\AKPlatform\driver\` - 驱动备份
- `C:\ProgramData\AKPlatform\hostcap\` - Hgate驱动备份
- `C:\ProgramData\AKPlatform\console\` - 主机加速模块
- `C:\ProgramData\AKPlatform\toolbox\` - 工具箱
- `C:\ProgramData\AKPlatform\mbcef73\` - Chromium浏览器模块
- `C:\ProgramData\AKPlatform\bin\` - 皮肤资源
- `C:\ProgramData\AKPlatform\bin4\` - 皮肤资源
- `C:\ProgramData\AKPlatform\temp\` - 临时文件
- `C:\ProgramData\AKPlatform\speed\` - 加速数据
- `C:\ProgramData\AKPlatform\license\` - 许可证

**删除命令**:
```batch
rd /s /q "C:\ProgramData\AKPlatform"
```

---

## 2. 系统驱动文件

| 文件 | 路径 | 大小 |
|------|------|------|
| akdriversys.sys | `C:\WINDOWS\` | 120KB |
| Hgate.sys | `C:\WINDOWS\system32\DRIVERS\` | 60KB |

**注意**: akdriversys.sys 在非标准位置（`C:\WINDOWS\`而非`system32\drivers\`）

**删除命令**:
```batch
del "C:\WINDOWS\akdriversys.sys"
del "C:\WINDOWS\system32\DRIVERS\Hgate.sys"
```

---

## 3. 注册表服务项

| 路径 | 说明 |
|------|------|
| `HKLM\SYSTEM\CurrentControlSet\Services\akdriversys` | akdriversys驱动服务 |
| `HKLM\SYSTEM\CurrentControlSet\Services\Hgate` | Hgate驱动服务 |

**详细配置**:
```
akdriversys:
  Type=1 (KERNEL_DRIVER)
  Start=4 (Disabled)
  ImagePath=\??\C:\WINDOWS\akdriversys.sys
  Group=PNP_TDI

Hgate:
  Type=1 (KERNEL_DRIVER)
  Start=4 (Disabled)
  ImagePath=\SystemRoot\system32\DRIVERS\Hgate.sys
  Group=NDIS
```

**删除命令**:
```batch
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\akdriversys" /f
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\Hgate" /f
```

---

## 4. Uninstall 注册表

| 路径 | GUID |
|------|------|
| `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{1893B7E0-A69B-4F1B-A376-11F039CE07C2}` | 主卸载项 |
| `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{EE883F28-D7AF-48E5-87B6-1F59D856362F}` | 可能关联 |

**删除命令**:
```batch
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{1893B7E0-A69B-4F1B-A376-11F039CE07C2}" /f
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{EE883F28-D7AF-48E5-87B6-1F59D856362F}" /f
```

---

## 5. 网卡绑定组件

**ComponentID**: `ms_hgate`

绑定到以下适配器（已全部Disabled）:
- Radmin VPN
- WLAN
- 以太网 2
- VirtualBox Host-Only Network
- 以太网 8
- 以太网 7
- 以太网
- 以太网 3

**清理命令**:
```powershell
# 删除绑定组件（需要管理员）
Get-NetAdapterBinding -ComponentID ms_hgate -EA SilentlyContinue | Remove-NetAdapterBinding -Confirm:$false
```

---

## 6. 快捷方式

| 文件 | 路径 |
|------|------|
| AK加速器.lnk | `C:\Users\Public\Desktop\` |
| AK加速器.lnk | `C:\ProgramData\Microsoft\Windows\Start Menu\Programs\AK加速器\` |
| AK加速器文件夹 | `C:\ProgramData\Microsoft\Windows\Start Menu\Programs\AK加速器` |

**删除命令**:
```batch
del "C:\Users\Public\Desktop\AK加速器.lnk"
rd /s /q "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\AK加速器"
```

---

## 7. 证书存储

**状态**: 未安装到系统信任区（安全）

**检查命令**:
```powershell
Get-ChildItem Cert:\LocalMachine\Root | Where-Object { $_.Subject -like '*ChangeMe*' }
```

**如有安装，删除命令**:
```powershell
$cert = Get-ChildItem Cert:\LocalMachine\Root | Where-Object { $_.Subject -like '*ChangeMe*' }
Remove-Item "Cert:\LocalMachine\Root\$($cert.Thumbprint)"
```

---

## 8. 其他可能残留

### 8.1 防火墙规则
```powershell
Get-NetFirewallRule | Where-Object { $_.DisplayName -like '*AK*' }
```

### 8.2 计划任务
```powershell
Get-ScheduledTask | Where-Object { $_.TaskPath -like '*AK*' }
```

### 8.3 驱动 INF 文件
位置: `C:\WINDOWS\INF\oem205.inf` (Hgate)
```powershell
Get-ChildItem C:\WINDOWS\INF\oem*.inf | Where-Object { $_.Name -like '*Hgate*' }
```

---

## 完整卸载脚本

```batch
@echo off
title AK Complete Uninstall

:: 1. Stop and delete services
sc stop akdriversys
sc stop Hgate
sc delete akdriversys
sc delete Hgate

:: 2. Delete registry
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\akdriversys" /f
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\Hgate" /f
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{1893B7E0-A69B-4F1B-A376-11F039CE07C2}" /f
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{EE883F28-D7AF-48E5-87B6-1F59D856362F}" /f

:: 3. Unbind network
powershell -Command "Get-NetAdapterBinding -ComponentID ms_hgate -EA SilentlyContinue | Remove-NetAdapterBinding -Confirm:$false"

:: 4. Delete driver files
del "C:\WINDOWS\akdriversys.sys" /f
del "C:\WINDOWS\system32\DRIVERS\Hgate.sys" /f

:: 5. Delete main directory
rd /s /q "C:\ProgramData\AKPlatform"

:: 6. Delete shortcuts
del "C:\Users\Public\Desktop\AK加速器.lnk" /f
rd /s /q "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\AK加速器"

echo Uninstall complete. Restart recommended.
pause
```

---

## 卸载后验证

```powershell
# 检查是否完全清除
Test-Path 'C:\ProgramData\AKPlatform'
Test-Path 'C:\WINDOWS\akdriversys.sys'
Test-Path 'C:\WINDOWS\system32\DRIVERS\Hgate.sys'
Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\akdriversys' -EA SilentlyContinue
Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\Hgate' -EA SilentlyContinue
Get-NetAdapterBinding -ComponentID ms_hgate -EA SilentlyContinue

# 期望结果: 全部返回空/不存在
```

---

## 备注

- **厂商**: 四川光轮科技有限公司 / 四川征云网络科技有限公司
- **统一社会信用代码**: 91510100MAACMR9234
- **签名证书**: GlobalSign EV Code Signing

**安全风险**:
- 内核驱动 + 全网卡绑定 + 自签名CA证书
- 集成穿山甲、广点通、快手广告SDK
- 隐私政策承认可监控流量

建议卸载后重启电脑以确保驱动完全从内存清除。