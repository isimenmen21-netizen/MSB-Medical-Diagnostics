# MSB Medical Diagnostics - page assembler (Windows PowerShell)
# ---------------------------------------------------------------------------
# The site is plain static HTML. This helper builds the interior pages from
# index.html (which carries the shared <head>, icon sprite, topbar, header and
# footer) plus a body fragment stored in tools/fragments/*.html.
#
# It is a development convenience only: the generated .html files are the
# deliverable and can be edited directly. Re-run it only when the shared shell
# changes and you want the interior pages to pick that change up.
#
#   powershell -ExecutionPolicy Bypass -File tools/build-pages.ps1

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$indexPath = Join-Path $root "index.html"
$fragmentDir = Join-Path $PSScriptRoot "fragments"

$index = [System.IO.File]::ReadAllText($indexPath, [System.Text.Encoding]::UTF8)

$bodyMarker = '<body data-page="home">'
$bodyAt = $index.IndexOf($bodyMarker)
$mainAt = $index.IndexOf('<main id="main">')
$mainClose = $index.IndexOf('</main>') + '</main>'.Length
if ($bodyAt -lt 0 -or $mainAt -lt 0 -or $mainClose -lt 7) {
  throw "index.html no longer has the expected <body data-page> / <main id=`"main`"> markers."
}

$head = $index.Substring(0, $bodyAt)
$top = $index.Substring($bodyAt, $mainAt - $bodyAt)
$bottom = $index.Substring($mainClose)

$siteUrl = "https://msbmedicaldiagnostics.com"

function Esc([string]$s) {
  return $s.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;").Replace('"', "&quot;")
}

function Build-Head {
  param(
    [string]$Title,
    [string]$Description,
    [string]$Path,
    [string]$WebPageName,
    [string]$Robots
  )
  $h = $head
  $h = [regex]::Replace($h, '(?s)<title>.*?</title>', '<title>' + (Esc $Title) + '</title>')
  $h = [regex]::Replace($h, '<meta name="description" content="[^"]*">', '<meta name="description" content="' + (Esc $Description) + '">')
  $h = [regex]::Replace($h, '<meta property="og:title" content="[^"]*">', '<meta property="og:title" content="' + (Esc $Title) + '">')
  $h = [regex]::Replace($h, '<meta property="og:description" content="[^"]*">', '<meta property="og:description" content="' + (Esc $Description) + '">')
  $h = [regex]::Replace($h, '<meta property="og:url" content="[^"]*">', '<meta property="og:url" content="' + $siteUrl + '/' + $Path + '">')
  $h = [regex]::Replace($h, '<meta name="twitter:title" content="[^"]*">', '<meta name="twitter:title" content="' + (Esc $Title) + '">')
  $h = [regex]::Replace($h, '<meta name="twitter:description" content="[^"]*">', '<meta name="twitter:description" content="' + (Esc $Description) + '">')

  if ([string]::IsNullOrWhiteSpace($Robots)) {
    $canonical = "https://msbmedicaldiagnostics.com/" + $(if ($Path -eq "") { "" } else { $Path })
    $h = [regex]::Replace($h, '<link rel="canonical" href="[^"]*">', '<link rel="canonical" href="' + $canonical + '">')
    $metaRobots = ""
  } else {
    $h = [regex]::Replace($h, '<link rel="canonical" href="[^"]*">', '<meta name="robots" content="' + $Robots + '">')
    $metaRobots = ""
  }

  $schema = @"
  {
    "@context": "https://schema.org",
    "@type": "WebPage",
    "name": "$(Esc $WebPageName)",
    "description": "$(Esc $Description)",
    "url": "$siteUrl/$Path",
    "inLanguage": "en-NG",
    "isPartOf": {
      "@type": "WebSite",
      "name": "MSB Medical Diagnostics",
      "url": "$siteUrl/"
    },
    "publisher": {
      "@type": "MedicalBusiness",
      "name": "MSB Medical Diagnostics",
      "telephone": "+2347056812499",
      "address": {
        "@type": "PostalAddress",
        "streetAddress": "17, Seed Mall Plaza, Radio Estate",
        "addressLocality": "Ozuoba",
        "addressRegion": "Rivers State",
        "addressCountry": "NG"
      }
    }
  }
"@
  $h = [regex]::Replace($h, '(?s)<script type="application/ld\+json">.*?</script>', '<script type="application/ld+json">' + $schema + '</script>')
  return $h
}

$pages = @(
  @{ File = "about.html";           Page = "about";      Title = "About MSB Medical Diagnostics | Laboratory in Ozuoba"; Description = "Learn about MSB Medical Diagnostics, a medical laboratory at 17, Seed Mall Plaza, Radio Estate, Ozuoba, Rivers State - our mission, values and how to reach the team." },
  @{ File = "services.html";        Page = "services";   Title = "Laboratory Tests & Test Catalogue | MSB Medical Diagnostics"; Description = "Browse the tests listed by MSB Medical Diagnostics: FBC, hormonal profile, liver and kidney function, HIV screening and confirmation, PSA and malaria. Ask about a test on WhatsApp." },
  @{ File = "home-collection.html"; Page = "collection"; Title = "Home Sample Collection | MSB Medical Diagnostics"; Description = "Ask MSB Medical Diagnostics about home sample collection in Ozuoba, Rivers State. Message the laboratory on WhatsApp to confirm availability for your test." },
  @{ File = "contact.html";         Page = "contact";    Title = "Contact & Directions | MSB Medical Diagnostics, Ozuoba"; Description = "Contact MSB Medical Diagnostics at 17, Seed Mall Plaza, Radio Estate, Ozuoba, Rivers State. Phone and WhatsApp +234 705 681 2499. Opening hours and directions." },
  @{ File = "privacy.html";         Page = "privacy";    Title = "Privacy Policy | MSB Medical Diagnostics"; Description = "How MSB Medical Diagnostics handles information in connection with this website, WhatsApp enquiries and phone contact." },
  @{ File = "terms.html";           Page = "terms";      Title = "Terms & Conditions | MSB Medical Diagnostics"; Description = "The terms on which the MSB Medical Diagnostics website may be used, including information accuracy, appointments, payment and liability." },
  @{ File = "404.html";             Page = "not-found";  Title = "Page Not Found | MSB Medical Diagnostics"; Description = "The page you were looking for could not be found. Browse the test catalogue or contact MSB Medical Diagnostics on WhatsApp."; Robots = "noindex, follow" }
)

foreach ($p in $pages) {
  $fragment = Join-Path $fragmentDir $p.File
  if (-not (Test-Path -LiteralPath $fragment)) { throw "Missing fragment: $fragment" }

  $body = [System.IO.File]::ReadAllText($fragment, [System.Text.Encoding]::UTF8)
  $newHead = Build-Head -Title $p.Title -Description $p.Description -Path $p.File -WebPageName $p.Title -Robots $p.Robots

  $newTop = $top.Replace('<body data-page="home">', '<body data-page="' + $p.Page + '">')

  $html = $newHead + $newTop + '<main id="main">' + $body + '</main>' + $bottom
  $out = Join-Path $root $p.File
  $utf8 = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($out, $html, $utf8)
  Write-Host ("built {0} ({1:N0} chars)" -f $p.File, $html.Length)
}

Write-Host "Done."
