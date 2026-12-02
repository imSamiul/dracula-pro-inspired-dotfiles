# Dracula Pro Inspired - shared terminal colors (PSReadLine + PSStyle)
$__dpAnsi = {
    param([string]$Hex, [switch]$Background)
    $h = $Hex.TrimStart('#')
    $r = [Convert]::ToInt32($h.Substring(0, 2), 16)
    $g = [Convert]::ToInt32($h.Substring(2, 2), 16)
    $b = [Convert]::ToInt32($h.Substring(4, 2), 16)
    $code = if ($Background) { 48 } else { 38 }
    "$([char]27)[$code;2;$r;$g;$b" + "m"
}

if (Get-Module -ListAvailable PSReadLine) {
    Import-Module PSReadLine -ErrorAction SilentlyContinue
    try {
        Set-PSReadLineOption -Colors @{
            Command            = (& $__dpAnsi '#50FA7B')
            Parameter          = (& $__dpAnsi '#FFB86C')
            String             = (& $__dpAnsi '#F1FA8C')
            Number             = (& $__dpAnsi '#BD93F9')
            Operator           = (& $__dpAnsi '#FF79C6')
            Variable           = (& $__dpAnsi '#8BE9FD')
            Member             = (& $__dpAnsi '#F8F8F2')
            Keyword            = (& $__dpAnsi '#FF79C6')
            Type               = (& $__dpAnsi '#8BE9FD')
            Comment            = (& $__dpAnsi '#8C83BD')
            Default            = (& $__dpAnsi '#F8F8F2')
            Emphasis           = (& $__dpAnsi '#FF79C6')
            Error              = (& $__dpAnsi '#FF5555')
            ContinuationPrompt = (& $__dpAnsi '#8C83BD')
            Selection          = (& $__dpAnsi '#3D3A4F' -Background)
            InlinePrediction   = (& $__dpAnsi '#8C83BD')
        }
    } catch { }
    try {
        Set-PSReadLineOption -Colors @{
            ListPrediction         = (& $__dpAnsi '#BD93F9')
            ListPredictionSelected = (& $__dpAnsi '#2A2938' -Background)
        }
    } catch { }
}

if ($PSStyle) {
    try {
        $PSStyle.Formatting.FormatAccent  = (& $__dpAnsi '#FF79C6')
        $PSStyle.Formatting.TableHeader   = (& $__dpAnsi '#BD93F9')
        $PSStyle.Formatting.ErrorAccent   = (& $__dpAnsi '#FFB86C')
        $PSStyle.Formatting.Error         = (& $__dpAnsi '#FF5555')
        $PSStyle.Formatting.Warning       = (& $__dpAnsi '#F1FA8C')
        $PSStyle.Formatting.Verbose       = (& $__dpAnsi '#8BE9FD')
        $PSStyle.Formatting.Debug         = (& $__dpAnsi '#8BE9FD')
        $PSStyle.FileInfo.Directory       = (& $__dpAnsi '#BD93F9')
        $PSStyle.FileInfo.SymbolicLink    = (& $__dpAnsi '#8BE9FD')
        $PSStyle.FileInfo.Executable      = (& $__dpAnsi '#50FA7B')
    } catch { }
}

Remove-Variable __dpAnsi -ErrorAction SilentlyContinue
