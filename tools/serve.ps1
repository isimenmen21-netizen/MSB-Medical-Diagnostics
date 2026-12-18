# MSB Medical Diagnostics — tiny zero-dependency preview server (Windows PowerShell)
# Usage:  powershell -ExecutionPolicy Bypass -File tools/serve.ps1
# Then open http://localhost:8080
# This file is a developer convenience only; it is not part of the published site.

param(
  [int]$Port = 8080,
  [string]$Root = (Split-Path $PSScriptRoot -Parent)
)

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
try {
  $listener.Start()
} catch {
  Write-Host "Could not start the server on port $Port. Try another port:"
  Write-Host "  powershell -ExecutionPolicy Bypass -File tools/serve.ps1 -Port 8090"
  exit 1
}

$types = @{
  '.html'        = 'text/html; charset=utf-8'
  '.css'         = 'text/css; charset=utf-8'
  '.js'          = 'application/javascript; charset=utf-8'
  '.svg'         = 'image/svg+xml'
  '.png'         = 'image/png'
  '.jpg'         = 'image/jpeg'
  '.jpeg'        = 'image/jpeg'
  '.webp'        = 'image/webp'
  '.ico'         = 'image/x-icon'
  '.json'        = 'application/json; charset=utf-8'
  '.webmanifest' = 'application/manifest+json'
  '.xml'         = 'application/xml; charset=utf-8'
  '.txt'         = 'text/plain; charset=utf-8'
  '.woff2'       = 'font/woff2'
}

Write-Host "MSB Medical Diagnostics preview: http://localhost:$Port"
Write-Host "Serving $Root"
Write-Host "Press Ctrl+C to stop."

while ($listener.IsListening) {
  try {
    $ctx = $listener.GetContext()
    $relative = [System.Uri]::UnescapeDataString($ctx.Request.Url.LocalPath).TrimStart('/')
    if ([string]::IsNullOrWhiteSpace($relative)) { $relative = 'index.html' }
    $relative = $relative -replace '/', [System.IO.Path]::DirectorySeparatorChar
    $file = [System.IO.Path]::GetFullPath((Join-Path $Root $relative))

    if ((-not $file.StartsWith([System.IO.Path]::GetFullPath($Root))) -or (-not (Test-Path -LiteralPath $file -PathType Leaf))) {
      $ctx.Response.StatusCode = 404
      $ctx.Response.ContentType = 'text/html; charset=utf-8'
      $notFound = Join-Path $Root '404.html'
      if (Test-Path -LiteralPath $notFound) {
        $markup = [System.IO.File]::ReadAllText($notFound)
        $markup = $markup -replace '<head>', '<head><base href="/">'
        $bytes = [Text.Encoding]::UTF8.GetBytes($markup)
      } else {
        $bytes = [Text.Encoding]::UTF8.GetBytes('<h1>404 - Not found</h1><p><a href="/">Back to the site</a></p>')
      }
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $ext = [System.IO.Path]::GetExtension($file).ToLowerInvariant()
      $type = $types[$ext]
      if (-not $type) { $type = 'application/octet-stream' }
      $ctx.Response.ContentType = $type
      $ctx.Response.Headers.Add('Cache-Control', 'no-cache')
      $bytes = [System.IO.File]::ReadAllBytes($file)
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    }
    $ctx.Response.Close()
  } catch {
    if ($listener.IsListening) { Write-Host "Request error: $($_.Exception.Message)" }
  }
}
