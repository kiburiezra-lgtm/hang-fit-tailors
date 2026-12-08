$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$htmlPath = Join-Path $projectRoot 'index.html'
$cssPath = Join-Path $projectRoot 'style.css'
$html = Get-Content -Raw -Path $htmlPath
$css = Get-Content -Raw -Path $cssPath
$passed = 0
$failed = 0

function Assert-Condition {
  param(
    [Parameter(Mandatory = $true)]
    [bool]$Condition,
    [Parameter(Mandatory = $true)]
    [string]$Message
  )

  if (-not $Condition) {
    throw $Message
  }
}

function Invoke-UiTest {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name,
    [Parameter(Mandatory = $true)]
    [scriptblock]$Body
  )

  try {
    & $Body
    $script:passed++
    Write-Output "PASS $Name"
  }
  catch {
    $script:failed++
    Write-Output "FAIL $Name - $($_.Exception.Message)"
  }
}

Invoke-UiTest 'Page metadata and stylesheet are present' {
  Assert-Condition ($html -match '<html\b[^>]*lang="en"') 'Document language is missing.'
  Assert-Condition ($html -match '<meta\b[^>]*name="viewport"') 'Viewport metadata is missing.'
  Assert-Condition ($html -match '<meta\b[^>]*name="description"') 'Meta description is missing.'
  Assert-Condition ($html -match '<title>[^<]+</title>') 'Page title is missing.'
  Assert-Condition ($html -match '<link\b[^>]*href="style\.css"') 'Relative stylesheet link is missing.'
}

Invoke-UiTest 'Required page parts are present and ordered' {
  $parts = @(
    '<header',
    'id="home"',
    'id="services"',
    'id="gallery"',
    'id="about"',
    'id="contact"',
    '<footer'
  )
  $previousIndex = -1

  foreach ($part in $parts) {
    $index = $html.IndexOf($part, [StringComparison]::OrdinalIgnoreCase)
    Assert-Condition ($index -gt $previousIndex) "Missing or out-of-order page part: $part"
    $previousIndex = $index
  }
}

Invoke-UiTest 'Navigation anchors resolve to unique page IDs' {
  $ids = @([regex]::Matches($html, '\bid="([^"]+)"') | ForEach-Object { $_.Groups[1].Value })
  $uniqueIds = @($ids | Select-Object -Unique)
  Assert-Condition ($ids.Count -eq $uniqueIds.Count) 'Duplicate element IDs found.'

  $targets = @(
    [regex]::Matches($html, '<a\b[^>]*\bhref="#([^"]+)"') |
      ForEach-Object { $_.Groups[1].Value }
  )
  Assert-Condition ($targets.Count -gt 0) 'No in-page links found.'

  foreach ($target in $targets) {
    Assert-Condition ($target -in $ids) "Link target does not exist: #$target"
  }
}

Invoke-UiTest 'Required service offerings are listed' {
  foreach ($service in @(
    'Custom Outfits',
    'Alterations',
    'Repairs',
    'Palazzo 2-pieces',
    'Ankara dresses',
    'Senator shirts and trousers',
    'Kimonos',
    'Bomber jackets'
  )) {
    Assert-Condition ($html.Contains($service)) "Required service content is missing: $service"
  }
}

Invoke-UiTest 'Gallery has six valid image slots' {
  $galleryMatch = [regex]::Match($html, '(?is)<section\b[^>]*id="gallery"[^>]*>(.*?)</section>')
  Assert-Condition $galleryMatch.Success 'Gallery section is missing.'
  $gallery = $galleryMatch.Groups[1].Value
  $images = @([regex]::Matches($gallery, '(?is)<img\b[^>]*>'))
  $placeholders = @([regex]::Matches($gallery, '(?is)<div\b[^>]*class="[^"]*\bgallery-placeholder\b[^"]*"[^>]*>'))

  if ($images.Count -eq 6) {
    $expectedSources = 1..6 | ForEach-Object { "images/outfit-$_.jpg" }
    for ($index = 0; $index -lt $images.Count; $index++) {
      $image = $images[$index].Value
      $sourceMatch = [regex]::Match($image, '\bsrc="([^"]+)"')
      $altMatch = [regex]::Match($image, '\balt="([^"]+)"')
      Assert-Condition ($sourceMatch.Success -and $sourceMatch.Groups[1].Value -eq $expectedSources[$index]) "Unexpected gallery source at position $($index + 1)."
      Assert-Condition ($altMatch.Success -and -not [string]::IsNullOrWhiteSpace($altMatch.Groups[1].Value)) "Gallery image $($index + 1) needs descriptive alt text."
      $imagePath = Join-Path $projectRoot ($sourceMatch.Groups[1].Value -replace '/', '\')
      Assert-Condition (Test-Path -LiteralPath $imagePath -PathType Leaf) "Gallery image file is missing: $($sourceMatch.Groups[1].Value)"
    }
  }
  else {
    Assert-Condition ($images.Count -eq 0 -and $placeholders.Count -eq 6) 'Expected six approved images or six pending gallery placeholders.'
  }
}

Invoke-UiTest 'Page contains no JavaScript' {
  Assert-Condition ($html -notmatch '(?is)<script\b') 'Script element found in the HTML.'
  Assert-Condition ($html -notmatch '(?i)\bon[a-z]+\s*=') 'Inline JavaScript event handler found in the HTML.'
}

Invoke-UiTest 'CSS provides mobile-first responsive grids' {
  $firstMediaQuery = $css.IndexOf('@media', [StringComparison]::Ordinal)
  Assert-Condition ($firstMediaQuery -ge 0) 'Responsive media queries are missing.'
  $baseStyles = $css.Substring(0, $firstMediaQuery)
  $tabletStyles = [regex]::Match(
    $css,
    '(?s)@media\s*\(min-width:\s*600px\)\s*\{(.*?)(?=@media|$)'
  ).Groups[1].Value
  $desktopStyles = [regex]::Match(
    $css,
    '(?s)@media\s*\(min-width:\s*900px\)\s*\{(.*?)(?=@media|$)'
  ).Groups[1].Value
  Assert-Condition ($baseStyles -match '(?s)\.card-grid,\s*\.gallery-grid\s*\{[^}]*grid-template-columns:\s*minmax\(0,\s*1fr\)') 'Single-column mobile grid is missing.'
  Assert-Condition ($tabletStyles -match 'grid-template-columns:\s*repeat\(2,\s*minmax\(0,\s*1fr\)\)') 'Two-column 600px layout is missing.'
  Assert-Condition ($desktopStyles -match 'grid-template-columns:\s*repeat\(3,\s*minmax\(0,\s*1fr\)\)') 'Three-column 900px layout is missing.'
  Assert-Condition ($css -match '@media\s*\(min-width:\s*1200px\)') '1200px layout breakpoint is missing.'
  Assert-Condition ($css -match '--content-width:\s*71\.25rem') '1140px content maximum is missing.'
}

Invoke-UiTest 'CSS includes interaction and gallery accessibility styles' {
  Assert-Condition ($css -match 'box-sizing:\s*border-box') 'Border-box sizing reset is missing.'
  Assert-Condition ($css -match 'display:\s*flex') 'Flexbox layout is missing.'
  Assert-Condition ($css -match 'display:\s*grid') 'CSS Grid layout is missing.'
  Assert-Condition ($css -match 'object-fit:\s*cover') 'Gallery image crop behavior is missing.'
  Assert-Condition ($css -match ':hover') 'Hover styling is missing.'
  Assert-Condition ($css -match ':focus-visible') 'Keyboard focus styling is missing.'
  Assert-Condition ($css -match 'scroll-behavior:\s*smooth') 'Smooth section navigation is missing.'
  Assert-Condition ($css -match 'prefers-reduced-motion:\s*reduce') 'Reduced-motion support is missing.'
}

Write-Output "`nUI contract tests: $passed passed, $failed failed."
if ($failed -gt 0) {
  exit 1
}
