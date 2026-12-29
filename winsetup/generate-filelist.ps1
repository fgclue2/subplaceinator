param([string]$Root, [string]$Out)

$Root = (Resolve-Path $Root).Path.TrimEnd('\')
New-Item -ItemType Directory -Force -Path (Split-Path $Out) | Out-Null

function Esc([string]$s) { $s.Replace('$', '$$') }

$lines = @()

$lines += Get-ChildItem -Path $Root -Recurse -File | ForEach-Object {
    $rel = Esc $_.FullName.Substring($Root.Length + 1)
    "Delete `"`$INSTDIR\$rel`""
}

$lines += Get-ChildItem -Path $Root -Recurse -Directory |
    Sort-Object { $_.FullName.Length } -Descending |
    ForEach-Object {
        $rel = Esc $_.FullName.Substring($Root.Length + 1)
        "RMDir `"`$INSTDIR\$rel`""
    }

Set-Content -Path $Out -Value $lines -Encoding UTF8