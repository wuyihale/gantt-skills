$ErrorActionPreference = "Stop"

$SkillsDir = "$env:USERPROFILE\.cursor\skills"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceDir = Join-Path $ScriptDir "skills"

Write-Host "=== Gantt Skills Installer ===" -ForegroundColor Cyan
Write-Host ""

# 1. Check Node.js
try {
    $nodeVersion = node -v 2>$null
    Write-Host "[OK] Node.js $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Node.js is not installed. Please install Node.js first: https://nodejs.org/" -ForegroundColor Red
    exit 1
}

# 2. Check npm
try {
    $npmVersion = npm -v 2>$null
    Write-Host "[OK] npm $npmVersion" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] npm is not found. Please install npm first." -ForegroundColor Red
    exit 1
}

# 3. Install lark-cli
$larkCli = Get-Command lark-cli -ErrorAction SilentlyContinue
if ($larkCli) {
    $larkVersion = lark-cli --version 2>$null
    Write-Host "[OK] lark-cli already installed ($larkVersion)" -ForegroundColor Green
} else {
    Write-Host "[INSTALL] Installing lark-cli..." -ForegroundColor Yellow
    npm install -g @larksuite/cli
    Write-Host "[OK] lark-cli installed" -ForegroundColor Green
}

# 4. Copy skills
Write-Host ""
Write-Host "Installing skills to $SkillsDir ..."

$skills = @("gantt-creator", "gantt-updater", "gantt-summary")
foreach ($skill in $skills) {
    $target = Join-Path $SkillsDir $skill
    if (Test-Path $target) {
        $answer = Read-Host "  $skill already exists. Overwrite? [y/N]"
        if ($answer -match "^[Yy]$") {
            Remove-Item -Recurse -Force $target
        } else {
            Write-Host "  Skipped $skill"
            continue
        }
    }
    Copy-Item -Recurse (Join-Path $SourceDir $skill) $target
    Write-Host "  [OK] $skill installed" -ForegroundColor Green
}

Write-Host ""
Write-Host "=== Installation complete ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Run: lark-cli config init --new"
Write-Host "  2. Run: lark-cli auth login --domain base"
Write-Host "  3. Open Cursor and tell the agent:"
Write-Host "     '帮我创建一个人员资源汇总看板'"
Write-Host ""
