# Generates PNG app icons from the brand mark (no dependency on the SVG rasteriser).
# Output: assets/img/icon-512.png, icon-192.png, apple-touch-icon.png
#   powershell -ExecutionPolicy Bypass -File tools/make-icons.ps1

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$root = Split-Path $PSScriptRoot -Parent
$outDir = Join-Path $root "assets\img"
[System.IO.Directory]::CreateDirectory($outDir) | Out-Null

function New-Icon([int]$size, [string]$name) {
  $bmp = New-Object System.Drawing.Bitmap($size, $size)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

  $navy = [System.Drawing.ColorTranslator]::FromHtml("#123B63")
  $teal = [System.Drawing.ColorTranslator]::FromHtml("#18A7B5")
  $white = [System.Drawing.Color]::White

  $g.Clear($navy)

  $s = $size / 48.0
  function P([double]$x, [double]$y) { return [System.Drawing.PointF]::new([single]($x * $s), [single]($y * $s)) }

  # Droplet outline
  $drop = New-Object System.Drawing.Drawing2D.GraphicsPath
  $drop.AddBezier((P 24 10.5), (P 29.4 16.7), (P 33.2 21.5), (P 33.2 25.9))
  $drop.AddArc([single](14.8 * $s), [single](16.7 * $s), [single](18.4 * $s), [single](18.4 * $s), 0, 180)
  $drop.AddBezier((P 14.8 25.9), (P 14.8 21.5), (P 18.6 16.7), (P 24 10.5))
  $drop.CloseFigure()

  $wash = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(56, $teal))
  $g.FillPath($wash, $drop)
  $wash.Dispose()

  $pen = New-Object System.Drawing.Pen($white, [single](2 * $s))
  $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $g.DrawPath($pen, $drop)
  $pen.Dispose()
  $drop.Dispose()

  # Pulse trace
  $pulsePen = New-Object System.Drawing.Pen($teal, [single](2 * $s))
  $pulsePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pulsePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pulsePen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $pts = [System.Drawing.PointF[]]@(
    (P 16.2 26.4), (P 20.8 26.4), (P 23.2 22.0),
    (P 26.2 29.8), (P 28.6 26.4), (P 32 26.4)
  )
  $g.DrawLines($pulsePen, $pts)
  $pulsePen.Dispose()

  $path = Join-Path $outDir $name
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose()
  $bmp.Dispose()
  Write-Host ("Wrote {0} ({1}px)" -f $path, $size)
}

New-Icon 512 "icon-512.png"
New-Icon 192 "icon-192.png"
New-Icon 180 "apple-touch-icon.png"
