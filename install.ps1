param(
    [string]$RepoDir = $PSScriptRoot
)

$ErrorActionPreference = "Stop"

Write-Host "Gflow: instalando o agente e a pasta de saida."

$gflow = Get-Command gflow -ErrorAction SilentlyContinue
if (-not $gflow) {
    Write-Host "Erro: o CLI gflow nao esta instalado."
    Write-Host "Instale primeiro com: uv tool install gflow-cli"
    exit 1
}

$python = Get-Command python -ErrorAction SilentlyContinue
$pyLauncher = Get-Command py -ErrorAction SilentlyContinue
$usePyLauncher = $false
$pythonExe = $null
if ($pyLauncher) {
    & py -3 --version 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $usePyLauncher = $true
    }
}
if (-not $usePyLauncher -and $python) {
    & $python.Source --version 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $pythonExe = $python.Source
    }
}
if (-not $usePyLauncher -and -not $pythonExe) {
    Write-Host "Erro: o Python 3 nao esta instalado."
    Write-Host "O gflow-rotate precisa do Python 3. Instale em https://www.python.org/downloads/"
    exit 1
}

# Instala o gflow-rotate e um atalho .cmd para o Windows.
$binDir = Join-Path $HOME ".local\bin"
New-Item -ItemType Directory -Force -Path $binDir | Out-Null
$rotatePy = Join-Path $binDir "gflow-rotate.py"
Copy-Item (Join-Path $RepoDir "bin\gflow-rotate") $rotatePy -Force

$cmdFile = Join-Path $binDir "gflow-rotate.cmd"
if ($usePyLauncher) {
    $cmdLines = @(
        "@echo off",
        "py -3 `"%USERPROFILE%\.local\bin\gflow-rotate.py`" %*"
    )
} else {
    $cmdLines = @(
        "@echo off",
        "`"$pythonExe`" `"%USERPROFILE%\.local\bin\gflow-rotate.py`" %*"
    )
}
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($cmdFile, [string[]]$cmdLines, $utf8NoBom)

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$pathParts = @()
if ($userPath) {
    $pathParts = $userPath -split ';' | Where-Object { $_ }
}
if ($pathParts -notcontains $binDir) {
    $newUserPath = (@($pathParts) + $binDir) -join ';'
    [Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")
    $env:Path = "$env:Path;$binDir"
    Write-Host "Pasta adicionada ao PATH do usuario: $binDir"
}

# Pasta Downloads real do Windows, inclusive quando o OneDrive redireciona.
$downloads = $null
try {
    $shellFolders = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders"
    $raw = $shellFolders.'{374DE290-123F-4565-9164-39C4925E467B}'
    if ($raw) {
        $downloads = [Environment]::ExpandEnvironmentVariables($raw)
    }
} catch {
    $downloads = $null
}
if (-not $downloads) {
    $downloads = Join-Path $HOME "Downloads"
}

$outDir = Join-Path $downloads "Flow"
foreach ($folder in @("images", "videos", "audio", "legendas", "montagens")) {
    New-Item -ItemType Directory -Force -Path (Join-Path $outDir $folder) | Out-Null
}

$gflowHome = Join-Path $env:LOCALAPPDATA "gflow-cli"
New-Item -ItemType Directory -Force -Path $gflowHome | Out-Null
$envFile = Join-Path $gflowHome ".env"
if (-not (Test-Path $envFile)) {
    New-Item -ItemType File -Force -Path $envFile | Out-Null
}

# Barra normal evita problema de escape no .env. O Windows aceita.
$envPath = $outDir -replace '\\', '/'
$lines = @(Get-Content -Path $envFile -ErrorAction SilentlyContinue)
$found = $false
$newLines = foreach ($line in $lines) {
    if ($line -match '^GFLOW_CLI_OUTPUT_DIR=') {
        $found = $true
        "GFLOW_CLI_OUTPUT_DIR=`"$envPath`""
    } else {
        $line
    }
}
if (-not $found) {
    $newLines = @($newLines) + "GFLOW_CLI_OUTPUT_DIR=`"$envPath`""
}
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($envFile, [string[]]$newLines, $utf8NoBom)

$agentDir = Join-Path $HOME ".config\opencode\agents"
New-Item -ItemType Directory -Force -Path $agentDir | Out-Null
$agentFile = Join-Path $agentDir "gflow.md"
if (Test-Path $agentFile) {
    $stamp = Get-Date -Format "yyyyMMddHHmmss"
    $backup = "$agentFile.bak.$stamp"
    Copy-Item $agentFile $backup
    Write-Host "Agente antigo guardado em: $backup"
}
Copy-Item (Join-Path $RepoDir "opencode\agents\gflow.md") $agentFile -Force

Write-Host ""
Write-Host "Pronto."
Write-Host "Agente instalado em: $agentFile"
Write-Host "Troca de contas instalada em: $cmdFile"
Write-Host "Saida configurada em: $outDir"
Write-Host ""
if ($pathParts -notcontains $binDir) {
    Write-Host "A pasta $binDir foi adicionada ao PATH do usuario."
    Write-Host "Feche e abra o terminal para o comando aparecer."
    Write-Host ""
}
Write-Host "Agora cadastre uma ou mais contas, no terminal:"
Write-Host "  gflow-rotate --setup"
Write-Host ""
Write-Host "Depois abra o OpenCode e digite: gflow"
