# Builds assets/img/og-image.png (1200x630) for social sharing previews.
# Brand artwork only - no photographs, no fake credentials. Windows PowerShell.
#   powershell -ExecutionPolicy Bypass -File tools/make-og-image.ps1

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$root = Split-Path $PSScriptRoot -Parent
$outPath = Join-Path $root "assets\img\og-image.png"

$w = 1200
$h = 630
$bmp = New-Object System.Drawing.Bitmap($w, $h)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

function C([string]$hex) { return [System.Drawing.ColorTranslator]::FromHtml($hex) }
function Brush([System.Drawing.Color]$color) { return New-Object System.Drawing.SolidBrush($color) }

# Background -----------------------------------------------------------------
$rect = New-Object System.Drawing.Rectangle(0, 0, $w, $h)
$bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, (C "#0A2844"), (C "#143F63"), 22)
$g.FillRectangle($bg, $rect)

# Soft teal glow, bottom right
$glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$glowPath.AddEllipse(760, 250, 560, 560)
$glow = New-Object System.Drawing.Drawing2D.PathGradientBrush($glowPath)
$glow.CenterColor = [System.Drawing.Color]::FromArgb(46, (C "#18A7B5"))
$glow.SurroundColors = @([System.Drawing.Color]::FromArgb(0, (C "#18A7B5")))
$g.FillPath($glow, $glowPath)
$glow.Dispose()
$glowPath.Dispose()

# Faint grid dots
$dotBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(26, 255, 255, 255))
for ($x = 60; $x -lt 1160; $x += 40) {
  for ($y = 60; $y -lt 600; $y += 40) {
    $g.FillEllipse($dotBrush, $x, $y, 2, 2)
  }
}
$dotBrush.Dispose()

# Thin rings
$ring = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(30, 255, 255, 255), 1.4)
$g.DrawEllipse($ring, 880, 330, 320, 320)
$g.DrawEllipse($ring, 950, 400, 180, 180)
$ring.Dispose()

# Emblem: rounded teal tile with a white droplet
$tile = New-Object System.Drawing.Drawing2D.GraphicsPath
$r = 22
$x0 = 80; $y0 = 76; $s = 96
$tile.AddArc($x0, $y0, $r * 2, $r * 2, 180, 90)
$tile.AddArc($x0 + $s - $r * 2, $y0, $r * 2, $r * 2, 270, 90)
$tile.AddArc($x0 + $s - $r * 2, $y0 + $s - $r * 2, $r * 2, $r * 2, 0, 90)
$tile.AddArc($x0, $y0 + $s - $r * 2, $r * 2, $r * 2, 90, 90)
$tile.CloseFigure()
$tileBrush = Brush (C "#18A7B5")
$g.FillPath($tileBrush, $tile)
$tileBrush.Dispose()
$tile.Dispose()

$white = Brush ([System.Drawing.Color]::White)
$cx = $x0 + $s / 2
$drop = New-Object System.Drawing.Drawing2D.GraphicsPath
$drop.AddBezier($cx, $y0 + 19, $cx + 8, $y0 + 33, $cx + 19, $y0 + 44, $cx + 19, $y0 + 57)
$drop.AddArc($cx - 19, $y0 + 38, 38, 38, 0, 180)
$drop.AddBezier($cx - 19, $y0 + 57, $cx - 19, $y0 + 44, $cx - 8, $y0 + 33, $cx, $y0 + 19)
$drop.CloseFigure()
$g.FillPath($white, $drop)
$drop.Dispose()

# Wordmark
$fontBrand = New-Object System.Drawing.Font("Segoe UI", 62, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$g.DrawString("MSB", $fontBrand, $white, 200, 76)

$fontSub = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$subBrush = Brush (C "#8FDCE4")
$subText = "MEDICAL DIAGNOSTICS"
$subX = 203
foreach ($ch in $subText.ToCharArray()) {
  $g.DrawString([string]$ch, $fontSub, $subBrush, $subX, 152)
  if ($ch -eq ' ') { $subX += 11 }
  else { $subX += $g.MeasureString([string]$ch, $fontSub).Width - 3.2 }
}

# Divider
$linePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(40, 255, 255, 255), 1.2)
$g.DrawLine($linePen, 80, 222, 760, 222)
$linePen.Dispose()

# Headline
$fontHead = New-Object System.Drawing.Font("Segoe UI", 62, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$accentBrush = Brush (C "#8FE7EC")
$g.DrawString("Accurate Results.", $fontHead, $white, 78, 250)
$g.DrawString("Trusted Care.", $fontHead, $white, 78, 328)
$g.DrawString("Better Health.", $fontHead, $accentBrush, 78, 406)

# Details
$fontDetail = New-Object System.Drawing.Font("Segoe UI", 21, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$detailBrush = Brush (C "#A9C6D6")
$g.DrawString("17, Seed Mall Plaza, Radio Estate, Ozuoba, Rivers State", $fontDetail, $detailBrush, 80, 528)
$g.DrawString("Medical laboratory  |  WhatsApp +234 705 681 2499", $fontDetail, $detailBrush, 80, 562)

# Save -----------------------------------------------------------------------
$pngCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/png" }
$encParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
$encParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, 92)
[System.IO.Directory]::CreateDirectory((Split-Path $outPath -Parent)) | Out-Null
$bmp.Save($outPath, $pngCodec, $encParams)

$white.Dispose()
$accentBrush.Dispose()
$detailBrush.Dispose()
$subBrush.Dispose()
$bg.Dispose()
$fontBrand.Dispose()
$fontSub.Dispose()
$fontHead.Dispose()
$fontDetail.Dispose()
$g.Dispose()
$bmp.Dispose()

Write-Host ("Wrote {0} ({1:N0} bytes)" -f $outPath, (Get-Item $outPath).Length)
