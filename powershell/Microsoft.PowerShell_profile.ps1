# Keybinding: fzf history search (Ctrl + R)
Set-PSReadLineKeyHandler -Key "Ctrl+r" -ScriptBlock {
    $histFile = (Get-PSReadLineOption).HistorySavePath
    $command = Get-Content $histFile | Select-Object -Unique |
        fzf --tac --height 40% --reverse
    if ($command) {
        [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
        [Microsoft.PowerShell.PSConsoleReadLine]::Insert($command)
    }
}

# Your curated list of themes
$selectedThemes = @(
    "agnoster.minimal", "agnoster", "agnosterplus", "amro", "atomicBit",
    "bubbles", "bubblesline", "catppuccin_mocha", "catppuccin",
    "cloud-context", "di4am0nd", "emodipt-extend", "emodipt", "honukai",
    "hul10", "huvix", "jandedobbeleer", "json", 
    "marcduiker", "material", "multiverse-neon", "neko", "nordtron",
    "onehalf.minimal", "paradox", "pararussel", "patriksvensson", "peru",
    "probua.minimal", "pure", "robbyrussell", "sim-web", "space",
    "spaceship", "star", "the-unnamed", 
    "tokyonight_storm", "tonybaloney", "wopian", "zash"
)
$draculaDir = Join-Path $HOME '.config\oh-my-posh\dracula'
$draculaThemes = @()
if (Test-Path $draculaDir) { $draculaThemes = @(Get-ChildItem $draculaDir -Filter '*.omp.json') }
if ($draculaThemes.Count -gt 0) {
    $pick = $draculaThemes | Get-Random
    $ompConfig = $pick.FullName
    $ompName = $pick.Name -replace '\.omp\.json$', ''
} else {
    $ompName = $selectedThemes | Get-Random
    $ompConfig = "$env:POSH_THEMES_PATH\$ompName.omp.json"
}

# 1. Oh My Posh FIRST
oh-my-posh init pwsh --config $ompConfig | Invoke-Expression
# Display the active theme name
Write-Host "Current Oh My Posh Theme: $ompName" -ForegroundColor Magenta

# 2. Zoxide LAST so its prompt hook isn't overwritten
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& zoxide init powershell | Out-String)
}

# Dracula Pro Inspired shared colors (PSReadLine, PSStyle)
$draculaTheme = Join-Path $HOME '.config\dracula-pro-inspired\theme.ps1'
if (Test-Path $draculaTheme) { . $draculaTheme }
