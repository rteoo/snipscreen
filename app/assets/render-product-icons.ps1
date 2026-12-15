param(
    [Parameter(Mandatory)]
    [string]$DesignSystem,
    [string]$Browser
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$renderer = Join-Path $DesignSystem 'scripts/product_icon.py'
$sizes = 16, 20, 24, 32, 40, 48, 64, 128, 256
$assets = 'snipscreen-icon.svg', 'snipscreen-icon.png', 'snipscreen-icon-256.png', 'snipscreen-icon-toast-dark.png', 'snipscreen-icon-toast-light.png', 'snipscreen.ico'
# On the 24-unit grid; the app icon's 1.25 gets the toast icon inverted (see below).
$toastStroke = 1.9
$edge = if ($Browser) { $Browser } else { 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' }
$scratch = New-Item -ItemType Directory -Path ([IO.Path]::Combine([IO.Path]::GetTempPath(), [guid]::NewGuid().ToString('N')))

function Resize-Icon($source, [int]$size, [string]$path) {
    $bitmap = [Drawing.Bitmap]::new($size, $size, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try {
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        try {
            $graphics.CompositingMode = [Drawing.Drawing2D.CompositingMode]::SourceCopy
            $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::Half
            $graphics.DrawImage($source, 0, 0, $size, $size)
        } finally {
            $graphics.Dispose()
        }
        $bitmap.Save($path, [Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $bitmap.Dispose()
    }
}

# Renders an SVG to a 1024 px PNG with a transparent background, as the design system's renderer does.
function Render-Svg([string]$svg, [string]$png) {
    $shot = Start-Process -FilePath $edge -Wait -PassThru -WindowStyle Hidden -ArgumentList @(
        '--headless=new', '--disable-gpu', '--hide-scrollbars', '--default-background-color=00000000',
        '--window-size=1024,1024', "--screenshot=`"$png`"", ([Uri]$svg).AbsoluteUri)
    if ($shot.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $png)) { throw "$edge did not render $svg." }
}

try {
    $browserOption = if ($Browser) { @('--browser', $Browser) }
    python -I $renderer (Join-Path $PSScriptRoot 'product-icons.json') --out $scratch.FullName --png @browserOption
    if ($LASTEXITCODE -ne 0) { throw 'The Teo product icon renderer failed.' }

    # Windows inverts a notification's app icon that it reads as a single-hue glyph with too little
    # light in it: the ink tile at the usual stroke comes out as a negative with a blue dot, whatever
    # its shade, tint or gradient. A heavier stroke gets past that, so the toast icons use one, on
    # the ink tile for the dark theme and on the paper tile (ink and paper swapped) for the light one.
    $svg = [IO.File]::ReadAllText((Join-Path $scratch.FullName 'snipscreen-icon.svg')).Replace('stroke-width="1.25"', "stroke-width=`"$toastStroke`"")
    $toastSvgs = @{ dark = $svg; light = $svg.Replace('#0A0A0A', '#INK').Replace('#F5F5F5', '#0A0A0A').Replace('#INK', '#F5F5F5') }
    foreach ($theme in $toastSvgs.Keys) {
        $toastSvg = Join-Path $scratch.FullName "snipscreen-icon-toast-$theme.svg"
        [IO.File]::WriteAllText($toastSvg, $toastSvgs[$theme])
        $toastFull = Join-Path $scratch.FullName "snipscreen-icon-toast-$theme-1024.png"
        Render-Svg $toastSvg $toastFull
        $toast = [Drawing.Bitmap]::new($toastFull)
        try { Resize-Icon $toast 256 (Join-Path $scratch.FullName "snipscreen-icon-toast-$theme.png") } finally { $toast.Dispose() }
    }

    # The 16-24 px icon is drawn by hand (snipscreen-icon-small.svg), as SnipType's is: the
    # generated one's tile vanished on a dark taskbar and its corners read smaller than SnipType's.
    Render-Svg (Join-Path $PSScriptRoot 'snipscreen-icon-small.svg') (Join-Path $scratch.FullName 'snipscreen-icon-small.png')

    $full = [Drawing.Bitmap]::new((Join-Path $scratch.FullName 'snipscreen-icon.png'))
    try {
        $small = [Drawing.Bitmap]::new((Join-Path $scratch.FullName 'snipscreen-icon-small.png'))
        try {
            $frames = foreach ($size in $sizes) {
                $source = if ($size -le 24) { $small } else { $full }
                $path = Join-Path $scratch.FullName "snipscreen-icon-$size.png"
                Resize-Icon $source $size $path
                @{ Size = $size; Png = [IO.File]::ReadAllBytes($path) }
            }
        } finally {
            $small.Dispose()
        }
    } finally {
        $full.Dispose()
    }

    $ico = [IO.BinaryWriter]::new([IO.File]::Create((Join-Path $scratch.FullName 'snipscreen.ico')))
    try {
        $ico.Write([uint16]0)
        $ico.Write([uint16]1)
        $ico.Write([uint16]$frames.Count)
        $offset = 6 + 16 * $frames.Count
        foreach ($frame in $frames) {
            $dimension = [byte]($frame.Size % 256) # ICO uses zero for 256 px.
            $ico.Write($dimension)
            $ico.Write($dimension)
            $ico.Write([uint16]0)
            $ico.Write([uint16]1)
            $ico.Write([uint16]32)
            $ico.Write([uint32]$frame.Png.Length)
            $ico.Write([uint32]$offset)
            $offset += $frame.Png.Length
        }
        foreach ($frame in $frames) { $ico.Write($frame.Png) }
    } finally {
        $ico.Dispose()
    }

    foreach ($file in $assets) {
        Copy-Item -LiteralPath (Join-Path $scratch.FullName $file) -Destination $PSScriptRoot
    }
} finally {
    # Only remove the files created by this run and its newly created directory.
    $ownedFiles = $assets + 'snipscreen-icon-small.png' + ('dark', 'light' | ForEach-Object { "snipscreen-icon-toast-$_.svg", "snipscreen-icon-toast-$_-1024.png" }) + ($sizes | ForEach-Object { "snipscreen-icon-$_.png" })
    foreach ($file in $ownedFiles) {
        $path = Join-Path $scratch.FullName $file
        if (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path }
    }
    if (-not (Get-ChildItem -LiteralPath $scratch.FullName -Force)) { Remove-Item -LiteralPath $scratch.FullName }
}
