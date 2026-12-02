# Dracula Pro Inspired - Extras Installer (Windows Terminal, Oh My Posh, PowerShell, fzf)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

# 1. Oh My Posh themes
$ompBase = Join-Path $HOME '.config\oh-my-posh'
$ompDracula = Join-Path $ompBase 'dracula'
New-Item -ItemType Directory -Force -Path $ompDracula | Out-Null
Copy-Item (Join-Path $root 'oh-my-posh\dracula-pro-inspired.omp.json') $ompBase -Force
Copy-Item (Join-Path $root 'oh-my-posh\dracula\*.omp.json') $ompDracula -Force
Write-Host "Installed Oh My Posh themes to $ompBase" -ForegroundColor Green

# 2. PowerShell shared colors + profiles
$psThemeDir = Join-Path $HOME '.config\dracula-pro-inspired'
New-Item -ItemType Directory -Force -Path $psThemeDir | Out-Null
Copy-Item (Join-Path $root 'powershell\theme.ps1') $psThemeDir -Force

$oneDriveProfile = Join-Path $HOME 'OneDrive\Documents\PowerShell\Microsoft.PowerShell_profile.ps1'
if (Test-Path (Split-Path $oneDriveProfile)) {
    Copy-Item (Join-Path $root 'powershell\Microsoft.PowerShell_profile.ps1') $oneDriveProfile -Force
    Write-Host "Updated profile: $oneDriveProfile" -ForegroundColor Green
}

$docsProfile = Join-Path $HOME 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1'
if (Test-Path (Split-Path $docsProfile)) {
    Copy-Item (Join-Path $root 'powershell\Microsoft.PowerShell_profile.documents.ps1') $docsProfile -Force
    Write-Host "Updated profile: $docsProfile" -ForegroundColor Green
}

# 3. Windows Terminal color scheme + tab theme
$wtPkg = Get-ChildItem "$env:LOCALAPPDATA\Packages" -Filter 'Microsoft.WindowsTerminal*' -ErrorAction SilentlyContinue | Select-Object -First 1
if ($wtPkg) {
    $wtSettings = Join-Path $wtPkg.FullName 'LocalState\settings.json'
    if (Test-Path $wtSettings) {
        $wt = Get-Content $wtSettings -Raw | ConvertFrom-Json
        $src = Get-Content (Join-Path $root 'windows-terminal\dracula-pro-inspired.json') -Raw | ConvertFrom-Json
        $wt.schemes = @($wt.schemes | Where-Object { $_.name -ne 'Dracula Pro Inspired' }) + $src.scheme
        $wt.themes = @($wt.themes | Where-Object { $_.name -ne 'Dracula Pro Inspired' }) + $src.theme
        $wt.profiles.defaults.colorScheme = 'Dracula Pro Inspired'
        $wt.theme = 'Dracula Pro Inspired'
        $wt | ConvertTo-Json -Depth 10 | Set-Content $wtSettings -Encoding UTF8
        Write-Host "Applied Windows Terminal scheme & theme: $wtSettings" -ForegroundColor Green
    }
}

# 4. fzf environment variable
$fzfOpts = (Get-Content (Join-Path $root 'fzf\fzf-opts.txt') -Raw).Trim()
setx FZF_DEFAULT_OPTS $fzfOpts | Out-Null
Write-Host "Set FZF_DEFAULT_OPTS" -ForegroundColor Green
