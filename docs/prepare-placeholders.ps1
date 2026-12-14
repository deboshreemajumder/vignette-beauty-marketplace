# Optional source-only fixture for a clean Windows checkout. Never replaces files.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$images = Join-Path $root 'frontend\assets\images'
if (!(Test-Path -LiteralPath $images -PathType Container)) { throw 'Missing frontend image directory.' }
if (Get-ChildItem -LiteralPath $images -Force | Where-Object { $_.Name -ne '.gitkeep' }) {
    throw 'Use a fresh source-only copy. This directory already contains assets.'
}
Add-Type -AssemblyName System.Drawing
$names = 'campaign_reference.png','makeup.jpg','skincare.jpg','fragrance.jpg','tools.jpg',
         'edit.jpg','blush.jpg','milk.jpg','lipstick.jpg','tint.jpg'
$font = [Drawing.Font]::new('Georgia',28)
try {
    foreach ($name in $names) {
        $height = if ($name -like '*.png') { 960 } else { 720 }
        $image = [Drawing.Bitmap]::new(720,$height)
        $canvas = [Drawing.Graphics]::FromImage($image)
        $stream = [IO.File]::Open((Join-Path $images $name),[IO.FileMode]::CreateNew)
        try {
            $canvas.Clear([Drawing.Color]::FromArgb(250,248,252))
            $label = 'Demo / ' + [IO.Path]::GetFileNameWithoutExtension($name).Replace('_',' ')
            $width = $canvas.MeasureString($label,$font).Width
            $canvas.DrawString($label,$font,[Drawing.Brushes]::DarkSlateGray,(720-$width)/2,$height/2-25)
            $format = if ($name -like '*.png') { [Drawing.Imaging.ImageFormat]::Png } else { [Drawing.Imaging.ImageFormat]::Jpeg }
            $image.Save($stream,$format)
        } finally { $stream.Dispose(); $canvas.Dispose(); $image.Dispose() }
    }
} finally { $font.Dispose() }

foreach ($n in 1..240) {
    $svg = @"
<svg xmlns="http://www.w3.org/2000/svg" width="720" height="720" viewBox="0 0 720 720">
  <title>Demo image $n</title>
  <rect width="720" height="720" fill="#faf8fc"/>
  <text x="360" y="370" text-anchor="middle" font-family="serif" font-size="36" fill="#302239">Demo / $n</text>
</svg>
"@
    $stream = [IO.File]::Open((Join-Path $images "demo-$n.svg"),[IO.FileMode]::CreateNew)
    try {
        $bytes = [Text.Encoding]::UTF8.GetBytes($svg)
        $stream.Write($bytes,0,$bytes.Length)
    } finally { $stream.Dispose() }
}
Write-Host 'Created 10 homepage and seed assets plus 240 gallery placeholders.'
