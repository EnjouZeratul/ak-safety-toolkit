# AK加速器安全控制套件

**[English](./README.en.md)** | **中文**

> **Disclaimer / 免责声明**
>
> 本项目仅供**学习和研究目的**。提供的脚本是防御性工具，用于控制用户自己系统上的软件行为。脚本不攻击、修改或损坏任何第三方软件。用户需自行遵守当地法律法规。作者不对使用本项目产生的任何后果承担责任。**请自行承担使用风险。**
>
> This project is for **educational and research purposes only**. The scripts are defensive tools to control software behavior on the user's own system. They do not attack, modify, or damage any third-party software. Users are responsible for complying with local laws. The authors are not liable for any consequences. **Use at your own risk.**

---

## 项目背景

最近配置了新电脑，需要使用AK加速器进行游戏加速，但担忧其安全风险。经技术审查发现AK存在内核驱动常驻、全网卡绑定、自签名CA证书等问题。隔离方案（如虚拟机）不够便利，因此开发本套件：不用时完全封锁AK的系统能力，使用时一键启用。

审查日期：2026-05-22/23

---

## 技术审查发现

| 问题 | 详情 | 风险等级 |
|------|------|----------|
| 内核驱动常驻 | `akdriversys.sys` + `Hgate.sys` 以 SYSTEM 权限开机自启，位于非标准目录 | 高 |
| 全网卡绑定 | Hgate.sys 作为 NDIS 轻量级过滤器（LWF）绑定所有网络适配器，可拦截全部流量 | 高 |
| 自签名CA证书 | `ca.crt` 的 Subject 是 `CN=ChangeMe`，具备 HTTPS 中间人攻击（MITM）能力 | 高 |
| 未签名DLL | `hv.dll` 无数字签名，无法验证来源 | 中 |
| 加密配置 | 配置文件加密，无法审计数据收集行为 | 中 |
| 硬件指纹 | MachineCode 唯一标识机器 | 低 |

---

## 隐私政策分析

### 公司信息

- 代码签名公司：四川光轮科技有限公司
- 隐私政策公司：四川征云网络科技有限公司
- 公司地址：中国（四川）自由贸易试验区成都高新区德华路333号1号楼16层1601号
- 联系电话：（028）61051560
- 客服QQ：1113309353
- 客服邮箱：1113309353@qq.com

代码签名公司与隐私政策公司不同。

### 隐私政策承认的行为

1. **监控流量**：隐私政策第1.2节声明"无日志"，但例外条款允许"自动化运维管理系统可能需要实时分析数据包括网站IP、原始地址等"
2. **收集已安装应用列表及进程信息**：隐私政策第1.2节明确承认收集"已安装应用列表及进程信息"
3. **集成广告SDK**：集成穿山甲(字节跳动)、广点通(腾讯)、快手广告SDK用于展示广告
4. **自启动能力**：隐私政策第53-60行承认"自启动和关联启动说明"
5. **推送促销信息**：隐私政策第1.6节承认"利用您注册时使用的手机号，为您提供有关我们当前和新服务的促销优惠"

### 第三方SDK列表（22个）

| 序号 | SDK名称 | 所属公司 | 功能 | 收集的信息 |
|------|---------|----------|------|-----------|
| 1 | 创蓝闪验SDK | 上海璟梦信息科技有限公司 | 一键登录、验证手机号码 | 设备信息（IMEI、IDFA、AndroidID、MAC、OAID）、应用信息（应用崩溃信息、通知开关状态、软件列表）、设备参数及系统信息、位置信息、网络信息、手机号码 |
| 2 | 友盟SDK | 友盟同欣（北京）科技有限公司、北京锐讯灵通科技有限公司 | 统计分析 | MAC地址、唯一设备识别码（IMEI/android ID/IDFA/OPENUDID/GUID）、SIM卡IMSI信息、地理位置 |
| 3 | 神策分析SDK | 神策网络科技（北京）有限公司 | 基础数据收集与建模 | 设备信息（IMEI、AndroidID、IDFA、IDFV、OAID、UUID、MAC地址、IMSI信息）、日志信息（IP地址、访问服务的URL、浏览器类型和使用语言）、位置信息、唯一应用程序编号 |
| 4 | 智齿SDK | 北京智齿博创科技有限公司 | 在线客服 | 设备信息（IMEI、AndroidID、IDFA、IDFV、OAID、UUID、MAC地址、IMSI信息） |
| 5 | 网易易盾SDK | 网易公司 | 数据归因 | 设备信息（IMEI、Android ID、IDFA、IDFV、OAID、UUID、MAC地址、IMSI信息） |
| 6 | 网易七鱼SDK | 网易公司 | 数据归因 | 设备信息（IMEI、Android ID、IDFA、IDFV、OAID、UUID、MAC地址、IMSI信息） |
| 7 | 移动安全联盟SDK | 移动安全联盟 | 数据归因 | 设备信息（IMEI、Android ID、IDFA、IDFV、OAID、UUID、MAC地址、IMSI信息） |
| 8 | 穿山甲SDK | 字节跳动 | 广告展示 | 设备信息、网络信息、位置信息、个人存储文件、陀螺仪传感器、加速度传感器、重力传感器、BSSID、SSID |
| 9 | 广点通SDK | 腾讯 | 广告展示 | 设备信息、网络信息、位置信息、个人存储文件、陀螺仪传感器、加速度传感器、重力传感器 |
| 10 | 快手广告SDK | 快手公司 | 广告推送 | 设备信息、网络信息、位置信息、个人存储文件、陀螺仪传感器、加速度传感器、重力传感器 |
| 11 | 中国移动SDK | 中国移动 | 手机号码快速登录 | 当前手机号码的掩码 |
| 12 | 中国联通SDK | 中国联通 | 手机号码快速登录 | 当前手机号码的掩码 |
| 13 | 中国电信SDK | 中国电信 | 手机号码快速登录 | 当前手机号码的掩码 |
| 14 | 支付宝SDK | 支付宝（蚂蚁集团） | 支付能力 | 设备信息、网络信息 |
| 15 | 微信SDK | 腾讯 | 支付能力 | 设备信息、网络信息 |
| 16 | 小米推送SDK | 小米公司 | 消息推送 | 设备标识信息（OAID/加密的Android ID/IDFV）、设备信息（设备厂商/设备型号/硬件序列号/设备内存/操作系统版本/小米推送SDK版本/设备归属地）、IP地址、SIM卡运营商名称、当前网络类型、Wi-Fi MAC、Wi-Fi SSID、存储权限 |
| 17 | 华为推送SDK | 华为公司 | 消息推送 | 应用基本信息、设备标识符（AAID和Push Token）、设备信息（设备类型/设备型号/系统基本信息/系统设置信息）、应用运行进程 |
| 18 | vivo推送SDK | vivo公司 | 消息推送 | 设备标识信息（MAC/Android ID/硬件序列号）、IP地址 |
| 19 | oppo推送SDK | OPPO公司 | 消息推送 | 设备标识信息（IMEI/OAID/Serial Number/IMSI/User ID/Android ID）、设备信息（设备型号/手机操作系统版本及语言）、IP地址 |
| 20 | 个推SDK | 个推公司 | 消息推送 | 设备平台、设备厂商、设备品牌、设备型号及系统版本、OAID、AndroidID、WIFI连接信息、运营商信息、DHCP、SSID、BSSID、IMEI、MAC、Google Advertising ID（GAID）、Serial Number、IMSI、ICCID、IP地址、基站信息 |
| 21 | 极光SDK | 极光公司 | 消息推送 | 设备平台、设备厂商、设备品牌、设备型号及系统版本、OAID、AndroidID、WIFI连接信息、运营商信息、DHCP、SSID、BSSID、IMEI、MAC、Google Advertising ID（GAID）、Serial Number、IMSI、ICCID、IP地址、基站信息 |
| 22 | 倍孜SDK | 上海倍孜网络技术有限公司 | 商业化效果广告 | 设备信息（设备品牌、设备型号、设备时区、设备语言、系统版本）、网络信息（网络类型、UserAgent信息）、系统信息（屏幕高宽、屏幕方向、屏幕DPI信息、系统更新时间、开机时间、磁盘空间、物理内存、运营商）、传感器信息（重力传感器、加速度传感器、方向传感器、陀螺仪、压力传感器、线性加速度传感器）、标识符（OAID）、应用信息（开发者应用名、应用版本号、应用包名、运行状态）、使用数据（产品交互数据、广告数据如展示/点击/转化）、诊断数据（崩溃数据、性能数据） |

---

## 安全原理

### AK加速器的三层控制机制

```
第1层：内核驱动（akdriversys.sys + Hgate.sys）
  → 以 SYSTEM 权限运行，开机自启
  → 控制所有网络流量的出入口
  → akdriversys.sys 位于 C:\WINDOWS\（非标准位置）
  → Hgate.sys 位于 C:\WINDOWS\system32\DRIVERS\（标准位置）

第2层：网卡绑定（ComponentID: ms_hgate）
  → Hgate.sys 注册为 NDIS 轻量级过滤器（LWF）
  → 挂载到每个网络适配器
  → 即使驱动在运行，解绑后也无法拦截流量

第3层：CA证书（C:\ProgramData\AKPlatform\ca.crt）
  → Subject: CN=ChangeMe
  → 用于解密 HTTPS 流量
  → 文件存在即能力存在，即使未安装到系统信任区
```

### 本套件的三层封锁

```
封锁第1层：reg add HKLM\SYSTEM\CurrentControlSet\Services\akdriversys /v Start /d 4
         → 驱动启动类型改为 Disabled，开机不加载
封锁第2层：Disable-NetAdapterBinding -ComponentID ms_hgate
         → 从所有网卡解绑，无法拦截流量
封锁第3层：ren ca.crt ca.crt.bak
         → 重命名证书文件，AK找不到证书，MITM能力阻断
```

效果：即使AK被某种方式唤醒，三层封锁也让其无法接触任何数据。

---

## 使用方法

```
右键"以管理员身份运行" AK.bat → 启动AK
再次运行 → 禁用AK + 清理广告缓存 + 清除用户日志
```

脚本通过检测注册表 `HKLM\SYSTEM\CurrentControlSet\Services\Hgate` 的 `Start` 值判断当前状态：
- Start=4 (Disabled) → 执行启用流程
- Start≠4 → 执行禁用流程

---

## 文件清单

| 文件 | 路径 | 用途 |
|------|------|------|
| `AK.bat` | `D:\TA\AKSTARTDOWN\AK.bat` | 主脚本，启停切换+自动清理 |
| `pre-install-check.bat` | `D:\TA\AKSTARTDOWN\pre-install-check.bat` | 安装前系统检查 |
| `watch-install.bat` | `D:\TA\AKSTARTDOWN\watch-install.bat` | 安装过程监控（记录注册表和文件变更） |
| `post-install-verify.bat` | `D:\TA\AKSTARTDOWN\post-install-verify.bat` | 安装后验证 |
| `cleanup.bat` | `D:\TA\AKSTARTDOWN\cleanup.bat` | 单独清理广告缓存（可选） |
| `check-status.bat` | `D:\TA\AKSTARTDOWN\check-status.bat` | 状态检查 |
| `AGENT-CONTEXT.md` | `D:\TA\AKSTARTDOWN\AGENT-CONTEXT.md` | 新电脑AI Agent上下文 |
| `UNINSTALL-CHECKLIST.md` | `D:\TA\AKSTARTDOWN\UNINSTALL-CHECKLIST.md` | 完整卸载清单 |
| `README.md` | `D:\TA\AKSTARTDOWN\README.md` | 本文件 |

---

## AK.bat 工作流程

### 启用流程 (ENABLE)

当检测到 Hgate Start=4 时执行：

1. 将驱动启动类型改为 Demand（按需启动）：
   - `reg add HKLM\SYSTEM\CurrentControlSet\Services\akdriversys /v Start /t REG_DWORD /d 3 /f`
   - `reg add HKLM\SYSTEM\CurrentControlSet\Services\Hgate /v Start /t REG_DWORD /d 3 /f`
2. 启动驱动服务：
   - `sc start akdriversys`
   - `sc start Hgate`
3. 绑定所有网卡：
   - `powershell -Command "Get-NetAdapter | Enable-NetAdapterBinding -ComponentID ms_hgate -Confirm:$false"`
4. 恢复证书文件：
   - `ren C:\ProgramData\AKPlatform\ca.crt.bak ca.crt`
   - `ren C:\ProgramData\AKPlatform\ca.cer.bak ca.cer`
   - `ren C:\ProgramData\AKPlatform\client.p12.bak client.p12`
5. 清除代理设置：
   - `reg add "HKCU\SOFTWARE\Microsoft\Internet Explorer\Main" /v ProxyEnable /t REG_DWORD /d 0 /f`
   - `reg delete "HKCU\SOFTWARE\Microsoft\Internet Explorer\Main" /v ProxyServer /f`
   - `netsh winhttp reset proxy`
6. 启动 AK.exe：
   - `start "" "C:\ProgramData\AKPlatform\AK.exe"`

### 禁用流程 (DISABLE)

当检测到 Hgate Start≠4 时执行：

1. 强制关闭以下进程：
   - AK.exe
   - HttpProxy.exe
   - WintunSocks.exe
   - ConsoleProxy.exe
   - dropsprocess.exe
   - FindGameTool.exe
   - checktoolservice.exe
   - Update.exe
   - CrashSender1403.exe
2. 停止驱动服务：
   - `sc stop akdriversys`
   - `sc stop Hgate`
3. 将驱动启动类型改为 Disabled：
   - `reg add HKLM\SYSTEM\CurrentControlSet\Services\akdriversys /v Start /t REG_DWORD /d 4 /f`
   - `reg add HKLM\SYSTEM\CurrentControlSet\Services\Hgate /v Start /t REG_DWORD /d 4 /f`
4. 解绑所有网卡：
   - `powershell -Command "Get-NetAdapterBinding -ComponentID ms_hgate | Disable-NetAdapterBinding -Confirm:$false"`
5. 重命名证书文件（阻止MITM）：
   - `ren C:\ProgramData\AKPlatform\ca.crt ca.crt.bak`
   - `ren C:\ProgramData\AKPlatform\ca.cer ca.cer.bak`
   - `ren C:\ProgramData\AKPlatform\client.p12 client.p12.bak`
6. 清理广告缓存和日志：
   - 删除 `C:\ProgramData\AKPlatform\cache\bannerpic\`
   - 删除 `C:\ProgramData\AKPlatform\cache\actpic\`
   - 删除 `C:\ProgramData\AKPlatform\cache\boxpic\`
   - 删除 `C:\ProgramData\AKPlatform\cache\platpic\`
   - 删除 `C:\ProgramData\AKPlatform\cache\boxscript\`
   - 删除 `C:\ProgramData\AKPlatform\mbcef73\cef_cache\`
   - 删除 `C:\ProgramData\AKPlatform\temp\`
   - 删除 `C:\ProgramData\AKPlatform\log\*.log`
   - 删除 `C:\ProgramData\AKPlatform\speed\*.*`
7. 重置代理和DNS：
   - `reg add "HKCU\SOFTWARE\Microsoft\Internet Explorer\Main" /v ProxyEnable /t REG_DWORD /d 0 /f`
   - `reg delete "HKCU\SOFTWARE\Microsoft\Internet Explorer\Main" /v ProxyServer /f`
   - `netsh winhttp reset proxy`
   - `ipconfig /flushdns`

---

## 清理功能详情

每次禁用时自动执行，释放约250MB空间：

| 目录 | 完整路径 | 大小 | 内容 |
|------|----------|------|------|
| `cache\bannerpic\` | `C:\ProgramData\AKPlatform\cache\bannerpic\` | 32 MB | 广告横幅图片 |
| `cache\actpic\` | `C:\ProgramData\AKPlatform\cache\actpic\` | 0.32 MB | 促销活动图片 |
| `cache\boxpic\` | `C:\ProgramData\AKPlatform\cache\boxpic\` | 0.1 MB | 广告框图片 |
| `cache\platpic\` | `C:\ProgramData\AKPlatform\cache\platpic\` | ~0 | 平台推广图片 |
| `cache\boxscript\` | `C:\ProgramData\AKPlatform\cache\boxscript\` | ~0 | 广告脚本文件 |
| `mbcef73\cef_cache\` | `C:\ProgramData\AKPlatform\mbcef73\cef_cache\` | 215 MB | Chromium嵌入式浏览器缓存（用于展示广告） |
| `log\*.log` | `C:\ProgramData\AKPlatform\log\*.log` | ~130 KB | 日志文件（包含用户IP地址、账号信息、游戏历史记录） |
| `temp\` | `C:\ProgramData\AKPlatform\temp\` | 6 MB | 临时文件 |
| `speed\` | `C:\ProgramData\AKPlatform\speed\` | ~0 | 测速数据 |

日志文件包含用户IP地址、账号信息、游戏历史记录等敏感信息，每次禁用时清除。

---

## 状态验证命令

```powershell
# 检查驱动启动类型（期望值: 4，表示 Disabled）
(Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\akdriversys').Start
(Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\Hgate').Start

# 检查驱动运行状态（期望值: 1 STOPPED）
sc.exe query akdriversys
sc.exe query Hgate

# 检查网卡绑定状态（期望: 无输出，表示全部解绑）
Get-NetAdapterBinding -ComponentID ms_hgate -EA SilentlyContinue | Where-Object { $_.Enabled -eq $true }

# 检查证书文件状态（期望: 存在 .bak 文件）
Get-ChildItem 'C:\ProgramData\AKPlatform\*.bak' -EA SilentlyContinue

# 检查 AK 进程是否运行（期望: 无输出）
Get-Process -Name AK -EA SilentlyContinue

# 检查广告缓存是否清除（期望: 无输出或刚重新生成）
Get-ChildItem 'C:\ProgramData\AKPlatform\cache\bannerpic' -EA SilentlyContinue
Get-ChildItem 'C:\ProgramData\AKPlatform\mbcef73\cef_cache' -EA SilentlyContinue
```

---

## 不重启是否安全

安全。禁用后：

- 驱动状态：STATE: 1 STOPPED → 已从内存卸载
- 启动类型：Start=4 → 下次开机不会加载
- 网卡绑定：Enabled=False → 即使驱动残留也无法拦截流量
- 证书文件：已重命名为 .bak → MITM能力阻断
- 用户数据：广告缓存和日志已清除 → 无追踪数据

重启仅用于确保驱动完全从内存清除，已停止状态下影响极小。

---

## 新电脑迁移步骤

### 安装前（可选）

1. 运行 `pre-install-check.bat` 检查系统是否满足条件

### 安装监控（可选，推荐）

如果想了解AK安装时做了什么：
1. 右键管理员运行 `watch-install.bat`
2. 按 Enter 开始监控
3. 在监控期间安装AK
4. 安装完成后按任意键结束监控
5. 查看生成的 `install-watch-log.txt`

### 安装后

1. 在新电脑安装 AK 加速器（安装路径：`C:\ProgramData\AKPlatform\`）
2. 复制 `D:\TA\AKSTARTDOWN\` 文件夹到新电脑
3. 运行 `post-install-verify.bat` 验证安装
4. 右键"以管理员身份运行" `AK.bat`（执行禁用初始化）
5. 之后按需使用：运行启用，用完再运行禁用

---

## 完全卸载

参考 `UNINSTALL-CHECKLIST.md`，包含以下内容：

- 主程序目录：`C:\ProgramData\AKPlatform\`
- 驱动文件：
  - `C:\WINDOWS\akdriversys.sys`
  - `C:\WINDOWS\system32\DRIVERS\Hgate.sys`
- 注册表服务项：
  - `HKLM\SYSTEM\CurrentControlSet\Services\akdriversys`
  - `HKLM\SYSTEM\CurrentControlSet\Services\Hgate`
- Uninstall 注册表：
  - `{1893B7E0-A69B-4F1B-A376-11F039CE07C2}`
  - `{EE883F28-D7AF-48E5-87B6-1F59D856362F}`
- 网卡绑定组件：`ms_hgate`
- 快捷方式：
  - `C:\Users\Public\Desktop\AK加速器.lnk`
  - `C:\ProgramData\Microsoft\Windows\Start Menu\Programs\AK加速器.lnk`

---

## 已知限制

1. 需要管理员权限运行
2. 重启后更安全（已停止的驱动理论上可能残留内存）
3. AK可能自行恢复驱动启动类型，建议禁用AK的开机自启项

---

## 风险总结

### AK加速器存在的问题

- 内核驱动常驻（SYSTEM权限，位于非标准目录）
- 全网卡绑定（NDIS LWF，可拦截所有流量）
- 自签名CA证书（具备MITM能力）
- 集成穿山甲(字节跳动)、广点通(腾讯)、快手广告SDK（共22个第三方SDK）
- 日志记录（用户IP地址、账号信息、游戏历史记录）
- 收集已安装应用列表及进程信息
- 隐私政策承认可监控流量、自启动、推送促销信息

### 使用本套件后的效果

- 平时驱动不加载（启动类型 Disabled）
- 网卡解绑（无法拦截流量）
- 证书重命名（MITM能力阻断）
- 缓存清理（无追踪数据）

**加速期间仍有风险，请勿进行敏感操作（网银、登录、私人通信）。**
