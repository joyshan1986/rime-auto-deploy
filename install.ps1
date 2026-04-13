# 雾凇拼音一键部署脚本 (Windows / PowerShell)
# 作用: 清除 %APPDATA%\Rime -> 重新 clone rime-ice -> 覆盖 custom/*.yaml -> 触发部署
# 使用: 在仓库根目录执行 powershell -ExecutionPolicy Bypass -File .\install.ps1
#       或双击同目录下的 install.bat

$ErrorActionPreference = 'Stop'

$ScriptDir   = Split-Path -Parent $MyInvocation.MyCommand.Path
$RimeDir     = Join-Path $env:APPDATA 'Rime'
$CustomDir   = Join-Path $ScriptDir 'custom'
$RimeIceRepo = 'https://github.com/iDvel/rime-ice.git'

function Write-Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Write-OK($msg)   { Write-Host "    $msg" -ForegroundColor Green }
function Write-Warn($msg) { Write-Host "    $msg" -ForegroundColor Yellow }
function Write-Err($msg)  { Write-Host "    $msg" -ForegroundColor Red }

Write-Host "===== 雾凇拼音一键部署 =====" -ForegroundColor Green

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Err "未检测到 git, 请先安装 Git for Windows: https://git-scm.com/downloads"
    exit 1
}
if (-not (Test-Path $CustomDir)) {
    Write-Err "找不到 custom 目录 ($CustomDir), 请从仓库根目录运行本脚本"
    exit 1
}

Write-Step "[1/5] 结束 Weasel 相关进程"
$procs = Get-Process -Name Weasel* -ErrorAction SilentlyContinue
if ($procs) {
    $procs | ForEach-Object {
        Write-OK "停止 $($_.ProcessName) (PID $($_.Id))"
        Stop-Process -Id $_.Id -Force
    }
    Start-Sleep -Milliseconds 500
} else {
    Write-OK "无需结束 (未运行)"
}

Write-Step "[2/5] 清除旧配置 $RimeDir"
if (Test-Path $RimeDir) {
    Remove-Item -Path $RimeDir -Recurse -Force
    Write-OK "已删除"
} else {
    Write-OK "不存在, 跳过"
}

Write-Step "[3/5] Clone 雾凇拼音到 $RimeDir"
git clone --depth=1 $RimeIceRepo $RimeDir
if ($LASTEXITCODE -ne 0) {
    Write-Err "git clone 失败 — 检查网络 / 代理设置"
    Write-Warn "如果是 GFW 问题, 先设置代理: \$env:HTTPS_PROXY='http://127.0.0.1:7890'"
    exit 1
}

Write-Step "[4/5] 复制自定义配置"
$yamls = Get-ChildItem $CustomDir -Filter *.yaml
if (-not $yamls) {
    Write-Warn "custom/ 下无 yaml 文件, 跳过"
} else {
    $yamls | ForEach-Object {
        Copy-Item $_.FullName -Destination $RimeDir -Force
        Write-OK "复制 $($_.Name)"
    }
}

Write-Step "[5/5] 触发小狼毫重新部署"
$paths = @(
    "${env:ProgramFiles}\Rime\weasel-*\WeaselDeployer.exe",
    "${env:ProgramFiles(x86)}\Rime\weasel-*\WeaselDeployer.exe"
)
$deployer = $paths | ForEach-Object { Get-Item $_ -ErrorAction SilentlyContinue } | Select-Object -First 1
if ($deployer) {
    & $deployer.FullName /deploy
    Write-OK "已触发部署: $($deployer.FullName)"
} else {
    Write-Warn "未找到 WeaselDeployer.exe, 请手动: 右键托盘小狼毫图标 -> 重新部署"
}

Write-Host "`n===== 完成 =====" -ForegroundColor Green
Write-Host "配置路径: $RimeDir"
Write-Host "测试: 在任何窗口打字, 默认应为英文; 按 Shift 切到中文."
