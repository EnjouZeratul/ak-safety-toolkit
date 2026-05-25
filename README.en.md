# Game Booster Safety Control Toolkit

**English** | **[中文](./README.md)**

> **Disclaimer**
>
> This project is for **educational and research purposes only**. The scripts provided are defensive tools to control software behavior on the user's own system. They do not attack, modify, or damage any third-party software. Users are responsible for complying with local laws and regulations. The authors are not liable for any consequences resulting from the use of this project. **Use at your own risk.**

---

## Background

After configuring a new computer, I needed to use a game booster for gaming acceleration. However, a technical review of the existing installation on my old computer revealed multiple security risks including kernel driver persistence, full network adapter binding, and self-signed CA certificates. Virtual machine isolation was deemed inconvenient, so this toolkit was developed: completely block the software's system capabilities when not in use, enable with one click when needed.

Review date: 2026-05-22/23

---

## Technical Review Findings

| Issue | Details | Risk Level |
|-------|---------|------------|
| Kernel driver persistence | `akdriversys.sys` + `Hgate.sys` run at SYSTEM privilege on boot, located in non-standard directory | High |
| Full network adapter binding | Hgate.sys acts as NDIS lightweight filter (LWF) binding all network adapters, can intercept all traffic | High |
| Self-signed CA certificate | `ca.crt` has Subject `CN=ChangeMe`, capable of HTTPS MITM attacks | High |
| Unsigned DLL | `hv.dll` has no digital signature, cannot verify source | Medium |
| Encrypted configuration | Configuration files are encrypted, cannot audit data collection behavior | Medium |
| Hardware fingerprint | MachineCode uniquely identifies the machine | Low |

---

## Privacy Policy Analysis

### Company Information

- Code signing company: Sichuan Guanglun Technology Co., Ltd.
- Privacy policy company: Sichuan Zhengyun Network Technology Co., Ltd.
- Address: Room 1601, Building 1, No. 333 Dehua Road, High-tech Zone, Chengdu, China (Sichuan) Free Trade Zone
- Phone: (028) 61051560
- Customer service QQ: 1113309353
- Customer service email: 1113309353@qq.com

**Note**: Code signing company differs from privacy policy company.

### Behaviors Admitted in Privacy Policy

1. **Traffic monitoring**: Section 1.2 claims "no logs", but exception clause allows "automated operation and maintenance management system may need real-time analysis of data including website IP, original address, etc."
2. **Collecting installed application list and process information**: Section 1.2 explicitly admits collecting "installed application list and process information"
3. **Integrated advertising SDKs**: Integrates Pangolin (ByteDance), GDT (Tencent), Kuaishou advertising SDKs for ad display
4. **Auto-start capability**: Lines 53-60 "auto-start and associated start instructions" admit auto-start capability
5. **Promotional push notifications**: Section 1.6 admits "using the mobile phone number you registered with to provide you with promotional offers for our current and new services"

### Third-party SDK List (22 total)

| # | SDK Name | Company | Function | Data Collected |
|---|----------|---------|----------|----------------|
| 1 | Chuanglan Shanyan SDK | Shanghai Jingmeng | One-click login | Device info (IMEI, IDFA, AndroidID, MAC, OAID), app info, location, phone number |
| 2 | Umeng SDK | Umeng Tongxin | Analytics | MAC, IMEI, IMSI, geolocation |
| 3 | Sensors Analytics SDK | Sensors Data | Data modeling | IMEI, AndroidID, IP, visited URLs |
| 4 | Zhichi SDK | Beijing Zhichi | Customer service | Device identifiers |
| 5 | NetEase Yidun SDK | NetEase | Data attribution | Device identifiers |
| 6 | NetEase Qiyu SDK | NetEase | Data attribution | Device identifiers |
| 7 | MSA SDK | Mobile Security Alliance | Data attribution | Device identifiers |
| 8 | Pangolin SDK | ByteDance | Ad display | Device info, location, sensors, BSSID, SSID |
| 9 | GDT SDK | Tencent | Ad display | Device info, location, sensors |
| 10 | Kuaishou Ad SDK | Kuaishou | Ad push | Device info, location, sensors |
| 11 | China Mobile SDK | China Mobile | Phone login | Phone number mask |
| 12 | China Unicom SDK | China Unicom | Phone login | Phone number mask |
| 13 | China Telecom SDK | China Telecom | Phone login | Phone number mask |
| 14 | Alipay SDK | Ant Group | Payment | Device info, network info |
| 15 | WeChat SDK | Tencent | Payment | Device info, network info |
| 16 | Xiaomi Push SDK | Xiaomi | Push notifications | OAID, device info, IP, Wi-Fi MAC/SSID |
| 17 | Huawei Push SDK | Huawei | Push notifications | Device identifiers, running processes |
| 18 | vivo Push SDK | vivo | Push notifications | MAC, Android ID, IP |
| 19 | OPPO Push SDK | OPPO | Push notifications | IMEI, OAID, IMSI, IP |
| 20 | Getui SDK | Getui | Push notifications | OAID, IMEI, MAC, IP, cell tower info |
| 21 | JPush SDK | Jiguang | Push notifications | Same as above |
| 22 | Beizi SDK | Shanghai Beizi | Commercial ads | OAID, sensors, interaction data |

---

## Security Principles

### Three-layer Control Mechanism

```
Layer 1: Kernel drivers (akdriversys.sys + Hgate.sys)
  → Run at SYSTEM privilege, auto-start on boot
  → Control all network traffic entry/exit points
  → akdriversys.sys at C:\WINDOWS\ (non-standard location)
  → Hgate.sys at C:\WINDOWS\system32\DRIVERS\ (standard location)

Layer 2: Network adapter binding (ComponentID: ms_hgate)
  → Hgate.sys registered as NDIS lightweight filter (LWF)
  → Attached to every network adapter
  → Even if driver is running, unbinding prevents traffic interception

Layer 3: CA certificate (C:\ProgramData\AKPlatform\ca.crt)
  → Subject: CN=ChangeMe
  → Used to decrypt HTTPS traffic
  → File existence = capability, even if not installed in trust store
```

### Three-layer Blockade

```
Blockade Layer 1: reg add HKLM\SYSTEM\CurrentControlSet\Services\akdriversys /v Start /d 4
                 → Driver startup type set to Disabled, won't load on boot
Blockade Layer 2: Disable-NetAdapterBinding -ComponentID ms_hgate
                 → Unbind from all adapters, cannot intercept traffic
Blockade Layer 3: ren ca.crt ca.crt.bak
                 → Rename certificate file, MITM capability blocked
```

**Result**: Even if the software is somehow awakened, the three-layer blockade prevents it from accessing any data.

---

## Usage

```
Right-click "Run as administrator" AK.bat → Enable software
Run again → Disable + clean ad cache + clear user logs
```

The script detects current state via registry `HKLM\SYSTEM\CurrentControlSet\Services\Hgate` `Start` value:
- Start=4 (Disabled) → Execute enable flow
- Start≠4 → Execute disable flow

---

## File List

| File | Purpose |
|------|---------|
| `AK.bat` | Main script, enable/disable toggle + auto cleanup |
| `pre-install-check.bat` | Pre-install system check |
| `watch-install.bat` | Installation monitoring (records registry and file changes) |
| `post-install-verify.bat` | Post-install verification |
| `cleanup.bat` | Standalone ad cache cleanup (optional) |
| `check-status.bat` | Status check |
| `AGENT-CONTEXT.md` | AI Agent context for new computer |
| `UNINSTALL-CHECKLIST.md` | Complete uninstall checklist |
| `README.md` | This file (Chinese) |
| `README.en.md` | English version |

---

## AK.bat Workflow

### Enable Flow

When Hgate Start=4 is detected:

1. Change driver startup type to Demand (on-demand):
   - `reg add HKLM\SYSTEM\CurrentControlSet\Services\akdriversys /v Start /t REG_DWORD /d 3 /f`
   - `reg add HKLM\SYSTEM\CurrentControlSet\Services\Hgate /v Start /t REG_DWORD /d 3 /f`
2. Start driver services:
   - `sc start akdriversys`
   - `sc start Hgate`
3. Bind all network adapters:
   - `powershell -Command "Get-NetAdapter | Enable-NetAdapterBinding -ComponentID ms_hgate -Confirm:$false"`
4. Restore certificate files:
   - `ren C:\ProgramData\AKPlatform\ca.crt.bak ca.crt`
   - `ren C:\ProgramData\AKPlatform\ca.cer.bak ca.cer`
   - `ren C:\ProgramData\AKPlatform\client.p12.bak client.p12`
5. Clear proxy settings:
   - `reg add "HKCU\SOFTWARE\Microsoft\Internet Explorer\Main" /v ProxyEnable /t REG_DWORD /d 0 /f`
6. Launch AK.exe:
   - `start "" "C:\ProgramData\AKPlatform\AK.exe"`

### Disable Flow

When Hgate Start≠4 is detected:

1. Force kill processes: AK.exe, HttpProxy.exe, WintunSocks.exe, etc.
2. Stop driver services
3. Change driver startup type to Disabled
4. Unbind all network adapters
5. Rename certificate files (block MITM)
6. Clean ad cache and logs (~250MB)
7. Reset proxy and DNS

---

## Cleanup Details

Automatically executed on each disable, freeing ~250MB:

| Directory | Size | Content |
|-----------|------|---------|
| `cache\bannerpic\` | 32 MB | Ad banner images |
| `mbcef73\cef_cache\` | 215 MB | Chromium browser cache (for ad display) |
| `log\*.log` | ~130 KB | User logs (IP, account, game history) |
| `temp\` | 6 MB | Temporary files |

Log files contain sensitive information, cleared on each disable.

---

## Status Verification Commands

```powershell
# Driver startup type (expected: 4 = Disabled)
(Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\akdriversys').Start

# Driver status (expected: STOPPED)
sc.exe query akdriversys

# Network binding (expected: empty = all unbound)
Get-NetAdapterBinding -ComponentID ms_hgate -EA SilentlyContinue

# Certificate files (expected: .bak files exist)
Get-ChildItem 'C:\ProgramData\AKPlatform\*.bak' -EA SilentlyContinue

# Process status (expected: empty)
Get-Process -Name AK -EA SilentlyContinue
```

---

## Is It Safe Without Reboot?

Yes. After disable:

- Driver state: STOPPED → Unloaded from memory
- Startup type: Disabled → Won't load on next boot
- Network binding: Unbound → Cannot intercept traffic even if driver remains
- Certificate files: Renamed to .bak → MITM capability blocked
- User data: Cache and logs cleared → No tracking data

Reboot only ensures driver is completely cleared from memory, minimal impact in stopped state.

---

## Migration Steps

### Pre-install (Optional)

1. Run `pre-install-check.bat` to check system requirements

### Installation Monitoring (Optional, Recommended)

1. Right-click run `watch-install.bat` as administrator
2. Press Enter to start monitoring
3. Install the software during monitoring
4. Press any key when installation completes
5. View generated `install-watch-log.txt`

### Post-install

1. Install the game booster (path: `C:\ProgramData\AKPlatform\`)
2. Copy this folder to new computer
3. Run `post-install-verify.bat` to verify installation
4. Right-click "Run as administrator" `AK.bat` (execute disable initialization)
5. Use as needed: run to enable, run again to disable when done

---

## Complete Uninstall

See `UNINSTALL-CHECKLIST.md` for:
- Main program directory: `C:\ProgramData\AKPlatform\`
- Driver files: `C:\WINDOWS\akdriversys.sys`, `C:\WINDOWS\system32\DRIVERS\Hgate.sys`
- Registry services: `HKLM\SYSTEM\CurrentControlSet\Services\akdriversys`, `Hgate`
- Network binding component: `ms_hgate`

---

## Known Limitations

1. Requires administrator privileges
2. Safer after reboot (stopped driver may theoretically remain in memory)
3. Software may restore driver startup type, recommend disabling its auto-start

---

## Risk Summary

### Software Issues

- Kernel driver persistence (SYSTEM privilege, non-standard directory)
- Full network adapter binding (NDIS LWF, can intercept all traffic)
- Self-signed CA certificate (MITM capability)
- 22 third-party advertising SDKs
- Log recording (user IP, account, game history)
- Collects installed app list and process info

### After Using This Toolkit

- Driver doesn't load (startup type Disabled)
- Network unbound (cannot intercept traffic)
- Certificate renamed (MITM blocked)
- Cache cleared (no tracking data)

**Risks remain during acceleration. Do not perform sensitive operations (banking, login, private communications).**