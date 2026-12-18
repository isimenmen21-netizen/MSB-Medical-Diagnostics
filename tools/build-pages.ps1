# MSB Medical Diagnostics - page assembler and SEO generator (Windows PowerShell)
# ---------------------------------------------------------------------------
# Builds the interior pages from index.html + tools/fragments/*.html, and
# keeps the technical SEO files in sync with assets/js/config.js:
#   * site.url drives canonical, Open Graph, Twitter, JSON-LD, sitemap.xml and robots.txt
#   * services in config.js drive the MedicalTest structured data
#   * FAQ sections in index.html / fragments drive FAQPage structured data
#
# It is a development convenience only: the generated .html files are the
# deliverable. Re-run it after editing the shared <head>, fragments, config.js
# or FAQ copy:
#
#   powershell -ExecutionPolicy Bypass -File tools/build-pages.ps1

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$indexPath = Join-Path $root "index.html"
$fragmentDir = Join-Path $PSScriptRoot "fragments"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Read-Utf8([string]$path) {
  return [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
}

function Write-Utf8([string]$path, [string]$text) {
  [System.IO.File]::WriteAllText($path, $text, $utf8NoBom)
}

function Esc([string]$s) {
  return $s.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;").Replace('"', "&quot;")
}

function Regex-Set([string]$text, [string]$pattern, [string]$replacement) {
  # Escape "$" so replacement text is treated literally by .NET regex.
  return [regex]::Replace($text, $pattern, $replacement.Replace('$', '$$'))
}

function Strip-Html([string]$html) {
  $text = [regex]::Replace($html, '(?s)<[^>]+>', '')
  $text = [System.Net.WebUtility]::HtmlDecode($text)
  return ([regex]::Replace($text, '\s+', ' ')).Trim()
}

# ---------------------------------------------------------------------------
# Read identity, contact details, opening hours and the services list from
# assets/js/config.js so the structured data and SEO files stay in sync.
# ---------------------------------------------------------------------------
$configText = Read-Utf8 (Join-Path $root "assets\js\config.js")

$siteUrlMatch = [regex]::Match($configText, '(?s)\bsite:\s*\{.*?\burl:\s*"([^"]+)"')
if (-not $siteUrlMatch.Success) { throw "Could not read site.url from assets/js/config.js." }
$siteUrl = $siteUrlMatch.Groups[1].Value.TrimEnd('/')

function Read-ConfigField([string]$block, [string]$pattern, [string]$label) {
  $m = [regex]::Match($block, $pattern)
  if (-not $m.Success) { throw "Could not read $label from assets/js/config.js." }
  return $m.Groups[1].Value
}

function Get-BusinessInfo([string]$config) {
  $siteBlock = [regex]::Match($config, '(?s)\bsite:\s*\{(.*?)\r?\n\s*\},')
  if (-not $siteBlock.Success) { throw "Could not find the site block in assets/js/config.js." }
  $site = $siteBlock.Groups[1].Value

  $contactBlock = [regex]::Match($config, '(?s)\bcontact:\s*\{(.*?)\r?\n\s*\},\s*\r?\n\s*/\*\s*Opening hours')
  if (-not $contactBlock.Success) { throw "Could not find the contact block in assets/js/config.js." }
  $contact = $contactBlock.Groups[1].Value

  $hoursBlock = [regex]::Match($config, '(?s)\bhours:\s*\[(.*?)\r?\n\s*\],')
  if (-not $hoursBlock.Success) { throw "Could not find the hours array in assets/js/config.js." }

  $groups = [ordered]@{}
  $hourPattern = '\{\s*day:\s*"([^"]+)",\s*short:\s*"[^"]+",\s*open:\s*(?:"([^"]+)"|null),\s*close:\s*(?:"([^"]+)"|null),\s*label:\s*"[^"]*"\s*\}'
  foreach ($m in [regex]::Matches($hoursBlock.Groups[1].Value, $hourPattern)) {
    if ($m.Groups[2].Value -and $m.Groups[3].Value) {
      $key = $m.Groups[2].Value + "|" + $m.Groups[3].Value
      if (-not $groups.Contains($key)) {
        $groups[$key] = [ordered]@{ opens = $m.Groups[2].Value; closes = $m.Groups[3].Value; days = @() }
      }
      $groups[$key].days = @($groups[$key].days) + $m.Groups[1].Value
    }
  }
  $hoursSpecs = @()
  foreach ($key in $groups.Keys) {
    $g = $groups[$key]
    $hoursSpecs += [ordered]@{
      "@type"   = "OpeningHoursSpecification"
      dayOfWeek = @($g.days)
      opens     = $g.opens
      closes    = $g.closes
    }
  }

  $country = Read-ConfigField $contact '\bcountry:\s*"([^"]+)"' "contact.address.country"
  $countryCode = $country
  if ($country -eq "Nigeria") { $countryCode = "NG" }

  $mapsQuery = Read-ConfigField $contact '\bmapsQuery:\s*"([^"]+)"' "contact.mapsQuery"
  $paymentFlag = [regex]::Match($config, '\bshowPaymentSection:\s*(true|false)')

  return [ordered]@{
    name        = Read-ConfigField $site '\bname:\s*"([^"]+)"' "site.name"
    tagline     = Read-ConfigField $site '\btagline:\s*"([^"]+)"' "site.tagline"
    logo        = Read-ConfigField $site '\blogo:\s*"([^"]+)"' "site.logo"
    ogImage     = Read-ConfigField $site '\bogImage:\s*"([^"]+)"' "site.ogImage"
    phone       = Read-ConfigField $contact '\bphoneHref:\s*"([^"]+)"' "contact.phoneHref"
    street      = Read-ConfigField $contact '\bline1:\s*"([^"]+)"' "contact.address.line1"
    locality    = Read-ConfigField $contact '\bline2:\s*"([^"]+)"' "contact.address.line2"
    region      = Read-ConfigField $contact '\bregion:\s*"([^"]+)"' "contact.address.region"
    country     = $country
    countryCode = $countryCode
    mapsQuery   = $mapsQuery
    hasMap      = "https://www.google.com/maps/search/?api=1&query=" + (([uri]::EscapeDataString($mapsQuery)) -replace '%20', '+')
    hours       = $hoursSpecs
    payment     = ($paymentFlag.Success -and $paymentFlag.Groups[1].Value -eq "true")
  }
}

function Get-Services([string]$config) {
  $blockMatch = [regex]::Match($config, '(?s)\bservices:\s*\[(.*?)\r?\n\s*\],')
  if (-not $blockMatch.Success) { throw "Could not find the services array in assets/js/config.js." }
  $services = @()
  $pattern = '(?s)\{\s*id:\s*"([^"]+)",\s*name:\s*"([^"]+)",\s*category:\s*"([^"]+)".*?description:\s*"([^"]*)"'
  foreach ($m in [regex]::Matches($blockMatch.Groups[1].Value, $pattern)) {
    $services += [ordered]@{
      id          = $m.Groups[1].Value
      name        = $m.Groups[2].Value
      category    = $m.Groups[3].Value
      description = $m.Groups[4].Value
    }
  }
  if ($services.Count -eq 0) { throw "No services could be parsed from assets/js/config.js." }
  return $services
}

function Get-FaqItems([string]$html) {
  $items = @()
  $pattern = '(?s)<details class="faq-item">\s*<summary>(.*?)<span class="faq-icon"[^>]*>\s*</span>\s*</summary>\s*<div class="faq-a"><div>(.*?)</div></div>\s*</details>'
  foreach ($m in [regex]::Matches($html, $pattern)) {
    $q = Strip-Html $m.Groups[1].Value
    $a = Strip-Html $m.Groups[2].Value
    if ($q -and $a) { $items += [ordered]@{ question = $q; answer = $a } }
  }
  return $items
}

# ---------------------------------------------------------------------------
# JSON-LD building blocks
# ---------------------------------------------------------------------------
function New-BusinessNode([object[]]$svc, $info) {
  $tests = @()
  foreach ($s in $svc) {
    $tests += [ordered]@{
      "@type"       = "MedicalTest"
      name          = $s.name
      description   = $s.description
      url           = "$siteUrl/services.html"
    }
  }
  $node = [ordered]@{
    "@type"      = @("MedicalBusiness", "DiagnosticLab")
    "@id"        = "$siteUrl/#business"
    name         = $info.name
    url          = "$siteUrl/"
    logo         = [ordered]@{ "@type" = "ImageObject"; url = "$siteUrl/" + $info.logo }
    image        = "$siteUrl/" + $info.ogImage
    telephone    = $info.phone
    address      = [ordered]@{
      "@type"           = "PostalAddress"
      streetAddress     = $info.street
      addressLocality   = $info.locality
      addressRegion     = $info.region
      addressCountry    = $info.countryCode
    }
    areaServed   = [ordered]@{ "@type" = "Place"; name = ($info.locality + ", " + $info.region + ", " + $info.country) }
    hasMap       = $info.hasMap
    availableService = @($tests)
  }
  if ($info.tagline) { $node["slogan"] = $info.tagline }
  $node["description"] = "Medical diagnostic laboratory in $($info.locality), $($info.region), $($info.country)."
  if ($info.hours.Count -gt 0) { $node["openingHoursSpecification"] = @($info.hours) }
  if ($info.payment) { $node["paymentAccepted"] = "Cash, Bank transfer" }
  return $node
}

function New-WebsiteNode($info) {
  $node = [ordered]@{
    "@type"           = "WebSite"
    "@id"             = "$siteUrl/#website"
    url               = "$siteUrl/"
    name              = $info.name
    inLanguage        = "en-NG"
    publisher         = [ordered]@{ "@id" = "$siteUrl/#business" }
  }
  # The services catalogue reads ?q= on load, so the search action is real.
  if (Test-Path -LiteralPath (Join-Path $root "services.html")) {
    $node["potentialAction"] = [ordered]@{
      "@type"       = "SearchAction"
      target        = [ordered]@{
        "@type"       = "EntryPoint"
        urlTemplate   = "$siteUrl/services.html?q={search_term_string}"
      }
      "query-input" = "required name=search_term_string"
    }
  }
  return $node
}

function New-FaqEntities([object[]]$faq) {
  $nodes = @()
  foreach ($f in $faq) {
    $nodes += [ordered]@{
      "@type"          = "Question"
      name             = $f.question
      acceptedAnswer   = [ordered]@{ "@type" = "Answer"; text = $f.answer }
    }
  }
  return $nodes
}

function New-TestListNode([object[]]$svc, [string]$url) {
  $items = @()
  $position = 0
  foreach ($s in $svc) {
    $position++
    $items += [ordered]@{
      "@type"    = "ListItem"
      position   = $position
      item       = [ordered]@{
        "@type"      = "MedicalTest"
        name         = $s.name
        description  = $s.description
      }
    }
  }
  return [ordered]@{
    "@type"           = "ItemList"
    "@id"             = "$url#test-list"
    name              = "Laboratory tests listed by MSB Medical Diagnostics"
    numberOfItems     = $items.Count
    itemListElement   = @($items)
  }
}

function ConvertTo-JsonLdScript($graph) {
  $doc = [ordered]@{ "@context" = "https://schema.org"; "@graph" = @($graph) }
  $json = ($doc | ConvertTo-Json -Depth 15) -replace "`r`n", "`n"
  $indented = (($json -split "`n") | ForEach-Object { "  " + $_ }) -join "`n"
  return '<script type="application/ld+json">' + "`n" + $indented + "`n" + '  </script>'
}

# ---------------------------------------------------------------------------
# index.html: sync domain from config.js, then regenerate its JSON-LD
# ---------------------------------------------------------------------------
$index = Read-Utf8 $indexPath

$canonicalMatch = [regex]::Match($index, '<link rel="canonical" href="([^"]+?)/?"')
if (-not $canonicalMatch.Success) { throw "index.html is missing its canonical link." }
$oldBase = $canonicalMatch.Groups[1].Value.TrimEnd('/')
if ($oldBase -and $oldBase -ne $siteUrl) {
  $index = $index.Replace($oldBase, $siteUrl)
}

$services = @(Get-Services $configText)
$info = Get-BusinessInfo $configText
$business = New-BusinessNode $services $info
$website = New-WebsiteNode $info

$homeTitle = [System.Net.WebUtility]::HtmlDecode(([regex]::Match($index, '<title>.*?</title>').Value -replace '^<title>|</title>$', ''))
$homeDesc = [System.Net.WebUtility]::HtmlDecode([regex]::Match($index, '<meta name="description" content="([^"]*)"').Groups[1].Value)
$homeFaq = @(Get-FaqItems $index)

$homeWebPage = [ordered]@{
  "@type"               = @("WebPage", "FAQPage")
  "@id"                 = "$siteUrl/#webpage"
  url                   = "$siteUrl/"
  name                  = $homeTitle
  description           = $homeDesc
  inLanguage            = "en-NG"
  isPartOf              = [ordered]@{ "@id" = "$siteUrl/#website" }
  about                 = [ordered]@{ "@id" = "$siteUrl/#business" }
  primaryImageOfPage    = [ordered]@{
    "@type"   = "ImageObject"
    url       = "$siteUrl/assets/img/og-image.png"
    width     = 1200
    height    = 630
  }
}
if ($homeFaq.Count -gt 0) { $homeWebPage["mainEntity"] = @(New-FaqEntities $homeFaq) }

$homeGraph = @($business, $website, $homeWebPage)
$homeLd = ConvertTo-JsonLdScript $homeGraph

$newIndex = Regex-Set $index '(?s)<script type="application/ld\+json">.*?</script>' $homeLd
if ($newIndex -ne $index) { $index = $newIndex; Write-Host "updated index.html (domain and/or JSON-LD)" }
Write-Utf8 $indexPath $index

# ---------------------------------------------------------------------------
# Shared body shell taken from the updated index.html
# ---------------------------------------------------------------------------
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

function Build-Head {
  param(
    [string]$Title,
    [string]$Description,
    [string]$Path,
    [string]$Robots,
    $Schema
  )
  $h = $head
  $h = Regex-Set $h '(?s)<title>.*?</title>' ('<title>' + (Esc $Title) + '</title>')
  $h = Regex-Set $h '<meta name="description" content="[^"]*">' ('<meta name="description" content="' + (Esc $Description) + '">')

  $robotsValue = "index, follow, max-image-preview:large"
  if (-not [string]::IsNullOrWhiteSpace($Robots)) { $robotsValue = $Robots }
  $h = Regex-Set $h '<meta name="robots" content="[^"]*">' ('<meta name="robots" content="' + $robotsValue + '">')

  $url = "$siteUrl/$Path"
  $h = Regex-Set $h '<meta property="og:title" content="[^"]*">' ('<meta property="og:title" content="' + (Esc $Title) + '">')
  $h = Regex-Set $h '<meta property="og:description" content="[^"]*">' ('<meta property="og:description" content="' + (Esc $Description) + '">')
  $h = Regex-Set $h '<meta property="og:url" content="[^"]*">' ('<meta property="og:url" content="' + $url + '">')
  $h = Regex-Set $h '<meta name="twitter:title" content="[^"]*">' ('<meta name="twitter:title" content="' + (Esc $Title) + '">')
  $h = Regex-Set $h '<meta name="twitter:description" content="[^"]*">' ('<meta name="twitter:description" content="' + (Esc $Description) + '">')

  # The hero preload only belongs on the homepage.
  $h = Regex-Set $h '[ \t]*<!-- Homepage hero[^\r\n]*-->\r?\n' ''
  $h = Regex-Set $h '[ \t]*<link rel="preload" as="image"[^>]*>\r?\n?' ''

  if ([string]::IsNullOrWhiteSpace($Robots)) {
    $h = Regex-Set $h '<link rel="canonical" href="[^"]*">' ('<link rel="canonical" href="' + $url + '">')
  } else {
    # Non-indexable pages (404) get no canonical and no structured data.
    $h = Regex-Set $h '[ \t]*<link rel="canonical" href="[^"]*">\r?\n?' ''
  }

  if ($null -ne $Schema) {
    $h = Regex-Set $h '(?s)<script type="application/ld\+json">.*?</script>' (ConvertTo-JsonLdScript $Schema)
  } else {
    $h = Regex-Set $h '(?s)[ \t]*<script type="application/ld\+json">.*?</script>\r?\n?' ''
  }
  return $h
}

# ---------------------------------------------------------------------------
# Page definitions: titles, descriptions, schema type and breadcrumb label
# ---------------------------------------------------------------------------
$pages = @(
  @{
    File        = "about.html"
    Page        = "about"
    PageType    = "AboutPage"
    Crumb       = "About us"
    Name        = "About MSB Medical Diagnostics"
    Title       = "About MSB Medical Diagnostics | Laboratory in Ozuoba"
    Description = "Learn about MSB Medical Diagnostics, a medical laboratory in Ozuoba, Rivers State - our mission, values, story and commitment to accurate testing."
  },
  @{
    File        = "services.html"
    Page        = "services"
    PageType    = "CollectionPage"
    Crumb       = "Our tests"
    Name        = "Laboratory Tests & Test Catalogue"
    Title       = "Laboratory Tests in Ozuoba | MSB Medical Diagnostics"
    Description = "Browse laboratory tests at MSB Medical Diagnostics in Ozuoba: FBC, hormonal profile, LFT, KFT, HIV screening, PSA and malaria. Enquire on WhatsApp."
    TestList    = $true
  },
  @{
    File        = "home-collection.html"
    Page        = "collection"
    PageType    = "WebPage"
    Crumb       = "Home collection"
    Name        = "Home Sample Collection"
    Title       = "Home Sample Collection in Ozuoba | MSB Medical Diagnostics"
    Description = "Ask MSB Medical Diagnostics about home sample collection in Ozuoba, Rivers State. Message the laboratory on WhatsApp to confirm availability for your test."
  },
  @{
    File        = "contact.html"
    Page        = "contact"
    PageType    = "ContactPage"
    Crumb       = "Contact"
    Name        = "Contact & Directions"
    Title       = "Contact & Directions | MSB Medical Diagnostics, Ozuoba"
    Description = "Contact MSB Medical Diagnostics at 17, Seed Mall Plaza, Radio Estate, Ozuoba, Rivers State. Phone and WhatsApp +234 705 681 2499. Opening hours and directions."
  },
  @{
    File        = "privacy.html"
    Page        = "privacy"
    PageType    = "WebPage"
    Crumb       = "Privacy policy"
    Name        = "Privacy Policy"
    Title       = "Privacy Policy | MSB Medical Diagnostics"
    Description = "How MSB Medical Diagnostics handles information in connection with this website, WhatsApp enquiries and phone contact."
  },
  @{
    File        = "terms.html"
    Page        = "terms"
    PageType    = "WebPage"
    Crumb       = "Terms & conditions"
    Name        = "Terms & Conditions"
    Title       = "Terms & Conditions | MSB Medical Diagnostics"
    Description = "The terms on which the MSB Medical Diagnostics website may be used, including information accuracy, appointments, payment and liability."
  },
  @{
    File        = "404.html"
    Page        = "not-found"
    PageType    = "WebPage"
    Crumb       = "Page not found"
    Name        = "Page Not Found"
    Title       = "Page Not Found | MSB Medical Diagnostics"
    Description = "The page you were looking for could not be found. Browse the test catalogue or contact MSB Medical Diagnostics on WhatsApp."
    Robots      = "noindex, follow"
  }
)

foreach ($p in $pages) {
  $fragment = Join-Path $fragmentDir $p.File
  if (-not (Test-Path -LiteralPath $fragment)) { throw "Missing fragment: $fragment" }

  $body = Read-Utf8 $fragment
  $newHead = $null

  if ([string]::IsNullOrWhiteSpace($p.Robots)) {
    $url = "$siteUrl/" + $p.File
    $faq = @(Get-FaqItems $body)

    $pageType = $p.PageType
    if ($faq.Count -gt 0) { $pageType = @($p.PageType, "FAQPage") }

    $webPage = [ordered]@{
      "@type"               = $pageType
      "@id"                 = "$url#webpage"
      url                   = $url
      name                  = $p.Name
      description           = $p.Description
      inLanguage            = "en-NG"
      isPartOf              = [ordered]@{ "@id" = "$siteUrl/#website" }
      about                 = [ordered]@{ "@id" = "$siteUrl/#business" }
      publisher             = [ordered]@{ "@id" = "$siteUrl/#business" }
      primaryImageOfPage    = [ordered]@{
        "@type"   = "ImageObject"
        url       = "$siteUrl/assets/img/og-image.png"
        width     = 1200
        height    = 630
      }
      breadcrumb            = [ordered]@{ "@id" = "$url#breadcrumb" }
    }

    $breadcrumb = [ordered]@{
      "@type"            = "BreadcrumbList"
      "@id"              = "$url#breadcrumb"
      itemListElement    = @(
        [ordered]@{ "@type" = "ListItem"; position = 1; name = "Home"; item = "$siteUrl/" },
        [ordered]@{ "@type" = "ListItem"; position = 2; name = $p.Crumb; item = $url }
      )
    }

    $graph = @($business, $website, $webPage, $breadcrumb)

    if ($faq.Count -gt 0) {
      $webPage["mainEntity"] = @(New-FaqEntities $faq)
    } elseif ($p.TestList) {
      $list = New-TestListNode $services $url
      $webPage["mainEntity"] = [ordered]@{ "@id" = "$url#test-list" }
      $graph += $list
    }

    $newHead = Build-Head -Title $p.Title -Description $p.Description -Path $p.File -Robots $p.Robots -Schema $graph
  } else {
    $newHead = Build-Head -Title $p.Title -Description $p.Description -Path $p.File -Robots $p.Robots -Schema $null
  }

  $newTop = $top.Replace('<body data-page="home">', '<body data-page="' + $p.Page + '">')
  $html = $newHead + $newTop + '<main id="main">' + $body + '</main>' + $bottom
  $outPath = Join-Path $root $p.File
  Write-Utf8 $outPath $html
  Write-Host ("built {0} ({1:N0} chars)" -f $p.File, $html.Length)
}

# ---------------------------------------------------------------------------
# sitemap.xml and robots.txt (generated from site.url)
# ---------------------------------------------------------------------------
$today = (Get-Date).ToString("yyyy-MM-dd")
$sitemapEntries = @(
  @{ Loc = "$siteUrl/";                    Change = "monthly";  Priority = "1.0" },
  @{ Loc = "$siteUrl/about.html";          Change = "yearly";   Priority = "0.7" },
  @{ Loc = "$siteUrl/services.html";       Change = "monthly";  Priority = "0.9" },
  @{ Loc = "$siteUrl/home-collection.html"; Change = "yearly";  Priority = "0.8" },
  @{ Loc = "$siteUrl/contact.html";        Change = "yearly";   Priority = "0.8" },
  @{ Loc = "$siteUrl/privacy.html";        Change = "yearly";   Priority = "0.3" },
  @{ Loc = "$siteUrl/terms.html";          Change = "yearly";   Priority = "0.3" }
)

$sitemapLines = @()
$sitemapLines += '<?xml version="1.0" encoding="UTF-8"?>'
$sitemapLines += '<!-- Generated by tools/build-pages.ps1 from site.url in assets/js/config.js. -->'
$sitemapLines += '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'
foreach ($e in $sitemapEntries) {
  $sitemapLines += '  <url>'
  $sitemapLines += '    <loc>' + (Esc $e.Loc) + '</loc>'
  $sitemapLines += '    <lastmod>' + $today + '</lastmod>'
  $sitemapLines += '    <changefreq>' + $e.Change + '</changefreq>'
  $sitemapLines += '    <priority>' + $e.Priority + '</priority>'
  $sitemapLines += '  </url>'
}
$sitemapLines += '</urlset>'
Write-Utf8 (Join-Path $root "sitemap.xml") (($sitemapLines -join "`n") + "`n")

$robotsLines = @(
  '# MSB Medical Diagnostics - robots.txt'
  '# Generated by tools/build-pages.ps1 from site.url in assets/js/config.js.'
  ''
  'User-agent: *'
  'Allow: /'
  ''
  '# Error page has no standalone value in search results.'
  'Disallow: /404.html'
  ''
  'Sitemap: ' + $siteUrl + '/sitemap.xml'
)
Write-Utf8 (Join-Path $root "robots.txt") (($robotsLines -join "`n") + "`n")

Write-Host ("SEO files written for {0} (sitemap.xml, robots.txt)" -f $siteUrl)
Write-Host "Done."
