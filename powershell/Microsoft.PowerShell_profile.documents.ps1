# PowerShell 7+ profile (Documents\PowerShell) — used by Windows Terminal "PowerShell"

$ErrorActionPreference = 'Continue'

# Pick up winget/user PATH changes without restarting Windows
$env:Path = [System.Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
    [System.Environment]::GetEnvironmentVariable('Path', 'User')

# -------------------------------
# Oh My Posh prompt
# -------------------------------
if (-not $env:CURSOR_AGENT -and (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
    $env:OMP_CACHE_DIR = Join-Path $HOME '.omp-cache'
    if (-not (Test-Path $env:OMP_CACHE_DIR)) {
        New-Item -ItemType Directory -Force -Path $env:OMP_CACHE_DIR | Out-Null
    }

    $ompTheme = Join-Path $HOME '.config\oh-my-posh\dracula-pro-inspired.omp.json'
    if (-not (Test-Path $ompTheme)) { $ompTheme = Join-Path $HOME '.config\oh-my-posh\stelbent.minimal.omp.json' }
    if (Test-Path $ompTheme) {
        oh-my-posh init pwsh --config $ompTheme | Invoke-Expression
    }
    else {
        oh-my-posh init pwsh | Invoke-Expression
    }
}

# -------------------------------
# PSReadLine + CompletionPredictor
# -------------------------------
if (Get-Module -ListAvailable PSReadLine) {
    Import-Module PSReadLine -ErrorAction SilentlyContinue
    Set-PSReadLineOption -EditMode Windows
    Set-PSReadLineOption -HistorySearchCursorMovesToEnd
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Chord 'Ctrl+Spacebar' -Function Complete

    if (Get-Module -ListAvailable CompletionPredictor) {
        Import-Module CompletionPredictor -ErrorAction SilentlyContinue
    }

    try {
        Set-PSReadLineOption -PredictionSource HistoryAndPlugin
        Set-PSReadLineOption -PredictionViewStyle ListView
    }
    catch {
        try { Set-PSReadLineOption -PredictionSource History } catch { }
    }
}

# -------------------------------
# Modules
# -------------------------------
foreach ($moduleName in @('posh-git', 'Terminal-Icons')) {
    if (Get-Module -ListAvailable -Name $moduleName) {
        Import-Module $moduleName -ErrorAction SilentlyContinue
    }
}

if ((Get-Command fzf -ErrorAction SilentlyContinue) -and (Get-Module -ListAvailable PSFzf)) {
    Import-Module PSFzf -ErrorAction SilentlyContinue
    if (Get-Module PSFzf) {
        Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+f' -PSReadlineChordReverseHistory 'Ctrl+r'
    }
}

# -------------------------------
# zoxide
# -------------------------------
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell) -join "`n" })
}

# -------------------------------
# Modern CLI helpers (safe wrappers — does not replace built-in ls/cat)
# -------------------------------
if (Get-Command eza -ErrorAction SilentlyContinue) {
    function ll { eza -lah --group-directories-first --icons @args }
    function la { eza -la --group-directories-first --icons @args }
    function lt { eza --tree --level=2 --icons @args }
}

if (Get-Command bat -ErrorAction SilentlyContinue) {
    function bcat { bat --style=plain --paging=never @args }
    function batp { bat --paging=always @args }
}

if (Get-Command rg -ErrorAction SilentlyContinue) {
    Set-Alias -Name grep -Value rg -Scope Global -Force
}

if (Get-Command fd -ErrorAction SilentlyContinue) {
    Set-Alias -Name findf -Value fd -Scope Global -Force
}

# -------------------------------
# GitHub CLI completion (lazy)
# -------------------------------
function Enable-GhCompletion {
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        gh completion -s powershell | Out-String | Invoke-Expression
        Write-Host 'gh completion enabled.' -ForegroundColor Green
    }
}

# Dracula Pro Inspired shared colors (PSReadLine, PSStyle)
$draculaTheme = Join-Path $HOME '.config\dracula-pro-inspired\theme.ps1'
if (Test-Path $draculaTheme) { . $draculaTheme }
