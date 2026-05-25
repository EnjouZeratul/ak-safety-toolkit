# AK安装监控脚本
# 用法: 在安装AK前运行此脚本，它会监控安装过程中创建的注册表项和文件

param(
    [int]$Duration = 60  # 监控时长（秒），默认60秒
)

$ErrorActionPreference = 'SilentlyContinue'

Write-Host '========================================' -ForegroundColor Cyan
Write-Host '  AK安装监控 - 注册表和文件变更记录' -ForegroundColor Cyan
Write-Host '========================================' -ForegroundColor Cyan
Write-Host ''
Write-Host "监控时长: $Duration 秒" -ForegroundColor Yellow
Write-Host '请在监控期间完成AK安装' -ForegroundColor Yellow
Write-Host ''

# 记录初始状态
$regPaths = @(
    'HKLM:\SOFTWARE\AKPlatform',
    'HKLM:\SOFTWARE\WOW6432Node\AKPlatform',
    'HKLM:\SYSTEM\CurrentControlSet\Services\akdriversys',
    'HKLM:\SYSTEM\CurrentControlSet\Services\Hgate',
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'
)

$filePaths = @(
    'C:\ProgramData\AKPlatform',
    'C:\Program Files\AKPlatform',
    'C:\Program Files (x86)\AKPlatform',
    'C:\WINDOWS\akdriversys.sys',
    'C:\WINDOWS\system32\DRIVERS\Hgate.sys'
)

$driverFiles = @(
    'C:\WINDOWS\*.sys',
    'C:\WINDOWS\system32\DRIVERS\*.sys'
)

Write-Host '[初始化] 记录安装前状态...' -ForegroundColor Green

$regBefore = @{}
foreach ($path in $regPaths) {
    $regBefore[$path] = Test-Path $path
}

$fileBefore = @{}
foreach ($path in $filePaths) {
    $fileBefore[$path] = Test-Path $path
}

$driversBefore = @{}
Get-ChildItem 'C:\WINDOWS\*.sys' -EA SilentlyContinue | ForEach-Object {
    $driversBefore[$_.FullName] = $_.LastWriteTime
}
Get-ChildItem 'C:\WINDOWS\system32\DRIVERS\*.sys' -EA SilentlyContinue | ForEach-Object {
    $driversBefore[$_.FullName] = $_.LastWriteTime
}

Write-Host '[监控中] 开始监控...' -ForegroundColor Green
Write-Host ''

# 倒计时
$endTime = (Get-Date).AddSeconds($Duration)
while ((Get-Date) -lt $endTime) {
    $remaining = [int]($endTime - (Get-Date)).TotalSeconds
    Write-Host "`r剩余: $remaining 秒...  " -NoNewline -ForegroundColor Gray
    Start-Sleep -Milliseconds 500
}
Write-Host "`r监控完成！          " -ForegroundColor Green

# 记录结束状态
Write-Host ''
Write-Host '[分析] 对比安装前后状态...' -ForegroundColor Green

$changes = @()

# 检查注册表变化
foreach ($path in $regPaths) {
    $after = Test-Path $path
    $before = $regBefore[$path]
    if ($after -and !$before) {
        $changes += "[REG+] $path (新建)"
    } elseif (!$after -and $before) {
        $changes += "[REG-] $path (删除)"
    }
}

# 检查文件变化
foreach ($path in $filePaths) {
    $after = Test-Path $path
    $before = $fileBefore[$path]
    if ($after -and !$before) {
        $changes += "[FILE+] $path (新建)"
        if (Test-Path $path -PathType Container) {
            Get-ChildItem $path -Recurse -EA SilentlyContinue | ForEach-Object {
                $changes += "        $($_.FullName)"
            }
        }
    }
}

# 检查驱动文件变化
Get-ChildItem 'C:\WINDOWS\*.sys' -EA SilentlyContinue | Where-Object {
    $driversBefore[$_.FullName] -eq $null -or $driversBefore[$_.FullName] -lt $_.LastWriteTime
} | ForEach-Object {
    if ($driversBefore[$_.FullName] -eq $null) {
        $changes += "[DRV+] $($_.FullName) (新建驱动)"
    } else {
        $changes += "[DRV*] $($_.FullName) (修改驱动)"
    }
}

Get-ChildItem 'C:\WINDOWS\system32\DRIVERS\*.sys' -EA SilentlyContinue | Where-Object {
    $driversBefore[$_.FullName] -eq $null -or $driversBefore[$_.FullName] -lt $_.LastWriteTime
} | ForEach-Object {
    if ($driversBefore[$_.FullName] -eq $null) {
        $changes += "[DRV+] $($_.FullName) (新建驱动)"
    } else {
        $changes += "[DRV*] $($_.FullName) (修改驱动)"
    }
}

# 搜索AK相关注册表（深度扫描）
Write-Host '[扫描] 深度搜索AK相关注册表...' -ForegroundColor Green
$akRegKeys = Get-ChildItem 'HKLM:\' -Recurse -Depth 3 -EA SilentlyContinue | Where-Object {
    $_.Name -match 'ak|AK|加速|光轮|征云'
} | ForEach-Object {
    $_.PSPath
}
foreach ($key in $akRegKeys) {
    if ($regBefore[$key] -eq $false -or $regBefore[$key] -eq $null) {
        $changes += "[REG+] $key (深度扫描发现)"
    }
}

# 输出结果
Write-Host ''
Write-Host '========================================' -ForegroundColor Cyan
Write-Host '  监控结果' -ForegroundColor Cyan
Write-Host '========================================' -ForegroundColor Cyan

if ($changes.Count -eq 0) {
    Write-Host '未检测到变更' -ForegroundColor Yellow
} else {
    Write-Host "检测到 $($changes.Count) 项变更:" -ForegroundColor Yellow
    Write-Host ''
    $changes | ForEach-Object { Write-Host $_ }
}

# 保存结果
$logFile = 'D:\TA\AKSTARTDOWN\install-watch-log.txt'
$changes | Out-File $logFile -Encoding UTF8
Write-Host ''
Write-Host "结果已保存到: $logFile" -ForegroundColor Green

Write-Host ''
Write-Host '按任意键退出...'
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
