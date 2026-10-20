# Renders the HTML sources in this folder to 2x PNGs in ..\ using headless Microsoft Edge.
# Usage: powershell -ExecutionPolicy Bypass -File assets\src\render.ps1 [-Only hero]
# Requires network access for Google Fonts (EB Garamond, Roboto: the web typefaces used on upenn.edu).
param([string]$Only)

$src = $PSScriptRoot
$out = Split-Path $src -Parent
$edge = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { throw 'Microsoft Edge or Google Chrome is required.' }

# Each output PNG = source page (#variant optional) rendered at CSS width,height and 2x scale for high-DPI screens.
$pages = @(
    @{ Out = 'hero';            Src = 'hero.html';           Size = '1280,440' }
    @{ Out = 'hero-lab-lockup'; Src = 'hero.html#lockup';    Size = '1280,440' }
    @{ Out = 'btn-sponsor';     Src = 'button.html#sponsor'; Size = '300,56' }
    @{ Out = 'btn-kofi';        Src = 'button.html#kofi';    Size = '300,56' }
    @{ Out = 'soma-signature';  Src = 'soma-signature.html'; Size = '1280,180' }
)

$userData = Join-Path $env:TEMP "somacoder-render-$PID"
foreach ($page in $pages) {
    if ($Only -and $page.Out -ne $Only) { continue }
    $file, $hash = $page.Src -split '#', 2
    $png = Join-Path $out "$($page.Out).png"
    Remove-Item $png -ErrorAction SilentlyContinue
    $url = 'file:///' + ((Join-Path $src $file) -replace '\\', '/') + $(if ($hash) { "#$hash" })
    & $edge --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files `
        --user-data-dir="$userData" --force-device-scale-factor=2 --virtual-time-budget=10000 `
        --window-size=$($page.Size) --screenshot="$png" $url 2>$null | Out-Null
    if (-not (Test-Path $png)) { throw "Failed to render $png" }
    Write-Host "rendered $png"
}
Remove-Item $userData -Recurse -Force -ErrorAction SilentlyContinue
