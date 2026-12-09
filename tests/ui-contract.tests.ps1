$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$htmlPath = Join-Path $projectRoot 'index.html'
$cssPath = Join-Path $projectRoot 'assets\css\style.css'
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
  Assert-Condition ($html -match '<title>The Tailor Karen \| Bespoke Tailoring</title>') 'Rebranded page title is missing.'
  Assert-Condition ($html -match 'rel="icon" type="image/svg\+xml" href="\./assets/images/the-tailor-karen-mark\.svg"') 'Tailor Karen logo favicon is missing.'
  Assert-Condition ($html -match '<link\b[^>]*href="\./assets/css/style\.css"') 'Relative stylesheet link is missing.'
}

Invoke-UiTest 'Fashion header includes a brand lockup, navigation, and booking CTA' {
  $header = [regex]::Match($html, '(?is)<header\b[^>]*>(.*?)</header>')
  Assert-Condition $header.Success 'Site header is missing.'
  Assert-Condition ($header.Groups[1].Value -match 'class="brand-lockup"[^>]*href="#home"') 'Home brand lockup is missing.'
  Assert-Condition ($header.Groups[1].Value -match 'class="brand-mark" src="\./assets/images/the-tailor-karen-mark\.svg" alt=""') 'Decorative tailor logo is missing.'
  Assert-Condition ($header.Groups[1].Value -match 'class="brand-article">The</span>') 'Wordmark article is missing.'
  Assert-Condition ($header.Groups[1].Value -match 'class="business-name">Tailor</span>') 'Tailor wordmark is missing.'
  Assert-Condition ($header.Groups[1].Value -match 'class="brand-name-suffix">Karen</span>') 'Karen brand suffix is missing.'
  Assert-Condition ($html -notmatch 'Hang Fit|HF') 'Old business name or initials remain in the page.'
  Assert-Condition (Test-Path -LiteralPath (Join-Path $projectRoot 'assets\images\the-tailor-karen-mark.svg') -PathType Leaf) 'Custom tailor logo asset is missing.'
  Assert-Condition ($header.Groups[1].Value -notmatch 'brand-tagline|Karen · Nairobi') 'Location tagline should not appear in the header.'
  Assert-Condition ($header.Groups[1].Value -match '<nav\b[^>]*aria-label="Main navigation"') 'Accessible main navigation is missing.'
  Assert-Condition ($header.Groups[1].Value -notmatch 'href="#work"') 'Main navigation should not link to the removed work showcase.'
  Assert-Condition ($header.Groups[1].Value -match 'class="header-cta" href="https://wa\.me/254114135494"') 'Header booking CTA is missing or misdirected.'
  Assert-Condition ($css -match '(?s)\.site-header\s*\{[^}]*display:\s*grid') 'Header should use a structured responsive layout.'
  Assert-Condition ($css -match '(?s)\.site-header\s*\{[^}]*border-radius:\s*var\(--radius-card\)[^}]*background:\s*var\(--color-surface\)') 'Header should use a softly framed premium masthead.'
  Assert-Condition ($css -match '(?s)\.business-name\s*\{[^}]*font-family:\s*var\(--font-display\)[^}]*font-style:\s*italic') 'Wordmark should pair an editorial italic serif with the sans-serif accents.'
  Assert-Condition ($css -match '(?s)\.site-nav a\s*\{[^}]*color:\s*var\(--color-green\)') 'Header navigation should use the brand green.'
  Assert-Condition ($css -match '(?s)\.site-nav a::after\s*\{[^}]*background:\s*var\(--color-gold\)') 'Fashion navigation underline treatment is missing.'
  Assert-Condition ($css -match '(?s)\.brand-name-suffix::after\s*\{[^}]*background:\s*linear-gradient\(90deg,\s*var\(--color-gold\),\s*transparent\)') 'Wordmark should include its fine gold tailoring accent.'
  Assert-Condition ($css -match '(?s)\.header-cta\s*\{[^}]*border-radius:\s*var\(--radius-control\)') 'Header CTA should use the rounded control treatment.'
  $desktopStyles = [regex]::Match($css, '(?s)@media\s*\(min-width:\s*900px\)\s*\{(.*?)(?=@media|$)').Groups[1].Value
  Assert-Condition ($desktopStyles -match '\.site-header\s*\{[^}]*grid-template-columns:\s*minmax\(0,\s*1fr\)\s*auto\s*minmax\(0,\s*1fr\)') 'Desktop header should align brand, navigation, and CTA in one row.'
}

Invoke-UiTest 'Typography pairs a clean sans-serif with an elegant display face' {
  Assert-Condition ($css -match '--font-sans:\s*"Avenir Next",\s*"Segoe UI",\s*Arial,\s*sans-serif') 'Modern sans-serif font stack is missing.'
  Assert-Condition ($css -match '--font-display:\s*"Baskerville",\s*"Palatino Linotype",\s*Georgia,\s*serif') 'Elegant display font stack is missing.'
  Assert-Condition ($css -match '(?s)body\s*\{[^}]*font-family:\s*var\(--font-sans\)') 'Body should use the clean sans-serif stack.'
  Assert-Condition ($css -match '(?s)\.hero h1\s*\{[^}]*font-family:\s*var\(--font-display\)[^}]*font-weight:\s*500') 'Hero heading should use the lighter editorial display style.'
  Assert-Condition ($css -match '(?s)h2,\s*h3\s*\{[^}]*font-family:\s*var\(--font-display\)') 'Section headings should use the editorial display style.'
  Assert-Condition ($css -notmatch '@import|fonts\.googleapis\.com') 'Typography should not depend on an external font service.'
}

Invoke-UiTest 'Hero image retains its height and widens on desktop' {
  $image = [regex]::Match($html, '<img\b[^>]*class="hero-image"[^>]*>')
  Assert-Condition $image.Success 'Hero image element is missing.'
  Assert-Condition ($image.Value -match 'src="\./assets/images/header-img\.jpg"') 'Hero image source is missing or not relative.'
  Assert-Condition ($image.Value -match 'alt="[^"]{20,}"') 'Hero image needs descriptive alt text.'
  Assert-Condition ($css -match '(?s)\.hero-image\s*\{[^}]*max-width:\s*100%[^}]*height:\s*100%[^}]*max-height:\s*100%[^}]*object-fit:\s*contain') 'Mobile hero image should preserve its full composition.'
  Assert-Condition ($css -match '(?s)\.hero-visual\s*\{[^}]*height:\s*22rem') 'Mobile hero image height is not capped to the content panel.'
  Assert-Condition ($css -match '(?s)\.hero-visual\s*\{[^}]*background:\s*transparent') 'Hero image backdrop should be transparent.'
  Assert-Condition ($css -match '(?s)\.hero-content\s*\{[^}]*min-height:\s*22rem') 'Mobile hero content panel does not match the image height.'
  $desktopStyles = [regex]::Match($css, '(?s)@media\s*\(min-width:\s*900px\)\s*\{(.*?)(?=@media|$)').Groups[1].Value
  Assert-Condition ($desktopStyles -match '\.hero-inner\s*\{[^}]*grid-template-columns:\s*minmax\(0,\s*1\.2fr\)\s*minmax\(0,\s*0\.8fr\)') 'Desktop hero should give more width to the image.'
  Assert-Condition ($desktopStyles -match '(?s)\.hero-visual\s*\{[^}]*height:\s*32rem') 'Desktop hero image height is missing.'
  Assert-Condition ($desktopStyles -match '(?s)\.hero-image\s*\{[^}]*width:\s*100%[^}]*object-fit:\s*cover') 'Desktop hero image should fill its wider frame.'
  Assert-Condition ($desktopStyles -match '(?s)\.hero-content\s*\{[^}]*min-height:\s*32rem') 'Desktop hero content panel does not match the image height.'
  Assert-Condition ($css -match '(?s)\.hero-content \.eyebrow::before\s*\{[^}]*background:\s*var\(--color-gold\)') 'Hero should feature the signature gold accent.'
  Assert-Condition (Test-Path -LiteralPath (Join-Path $projectRoot 'assets\images\header-img.jpg') -PathType Leaf) 'Hero image asset is missing.'
}

Invoke-UiTest 'Hero and content surfaces have rounded edges' {
  Assert-Condition ($css -match '--radius-large:\s*2rem') 'Shared large corner radius is missing.'
  Assert-Condition ($css -match '(?s)\.hero-inner\s*\{[^}]*border-radius:\s*var\(--radius-large\)') 'Hero panel should have rounded edges.'
  Assert-Condition ($css -match '(?s)\.service-card\s*\{[^}]*border-radius:\s*var\(--radius-large\)') 'Service cards should have rounded edges.'
  Assert-Condition ($css -match '(?s)\.premium-services\s*\{[^}]*border-radius:\s*var\(--radius-large\)') 'Premium services panel should have rounded edges.'
  Assert-Condition ($css -match '(?s)\.gallery-card\s*\{[^}]*border-radius:\s*var\(--radius-card\)') 'Gallery image cards should have rounded edges.'
}

Invoke-UiTest 'Site uses modern off-white, charcoal, and light gold-accented borders' {
  Assert-Condition ($css -match '--color-background:\s*#f8f7f3') 'The site background should use a soft white shade.'
  Assert-Condition ($css -match '--color-surface:\s*#fffefa') 'Cards should use a softly tinted white surface.'
  Assert-Condition ($css -match '--color-text:\s*#24221f') 'Main text should use charcoal rather than pure black.'
  Assert-Condition ($css -match '--color-gold:\s*#8a5e08') 'Signature tailoring gold is missing.'
  Assert-Condition ($css -match '--color-border:\s*#eeeae2') 'Light neutral divider token is missing.'
  Assert-Condition ($css -match '(?s)body\s*\{[^}]*background:\s*var\(--color-background\)') 'Main site background should be white.'
  Assert-Condition ($css -match '(?s)\.hero\s*\{[^}]*background:\s*var\(--color-background\)') 'Hero section should blend into the white page.'
  Assert-Condition ($css -match '(?s)\.gallery-section\s*\{[^}]*background:\s*var\(--color-background\)') 'Gallery section should use the white page background.'
  Assert-Condition ($css -match '(?s)\.site-footer\s*\{[^}]*background:\s*var\(--color-background\)') 'Footer should use the white page background.'
  Assert-Condition ($css -notmatch '#ffffff|#000000') 'Pure white or pure black colors remain.'
}

Invoke-UiTest 'Contact area and footer have a refined closing layout' {
  Assert-Condition ($html -match 'class="[^"]*\bcontact-section\b[^"]*"') 'Contact section is missing.'
  Assert-Condition ($html -match 'class="contact-panel"') 'Premium contact panel is missing.'
  Assert-Condition ($html -match 'id="contact-title"') 'Contact panel heading is missing.'
  Assert-Condition ($html -match 'class="contact-cta" href="https://wa\.me/254114135494"[^>]*>Book your fitting on WhatsApp') 'Contact panel booking call to action is missing or misdirected.'
  Assert-Condition ($html -match 'Let’s make it fit\.') 'Contact panel should use an inviting booking message.'
  Assert-Condition ([regex]::Matches($html, 'class="contact-item"').Count -eq 2) 'Contact panel should display location and phone details.'
  Assert-Condition ([regex]::Matches($html, 'class="contact-icon"').Count -eq 2) 'Location and phone details should use icons instead of numbers.'
  Assert-Condition ($html -notmatch 'class="contact-number"') 'Contact rows should not use editorial numbers.'
  Assert-Condition ($html -match 'class="footer-inner"') 'Footer layout wrapper is missing.'
  Assert-Condition ($html -match 'class="footer-brand" href="#home"') 'Footer brand link is missing.'
  Assert-Condition ($html -match 'class="footer-nav" aria-label="Footer navigation"') 'Accessible footer navigation is missing.'
  Assert-Condition ($html -match 'class="footer-back-to-top" href="#home"') 'Footer back-to-top link is missing.'
  Assert-Condition ($html -match 'class="contact-signature-mark" src="\./assets/images/the-tailor-karen-mark\.svg" alt=""') 'Contact section should use the custom logo.'
  Assert-Condition ($css -match '(?s)\.contact-section\s*\{[^}]*width:\s*100%[^}]*background:\s*var\(--color-green\)') 'Contact area should carry the full-width green background.'
  Assert-Condition ($css -match '(?s)\.contact-panel\s*\{[^}]*display:\s*grid[^}]*border-radius:\s*var\(--radius-large\)') 'Contact content should use a rounded premium panel.'
  Assert-Condition ($css -match '(?s)\.contact-item\s*\{[^}]*border-radius:\s*var\(--radius-card\)[^}]*background:\s*rgba\(248,\s*247,\s*243,\s*0\.07\)') 'Contact details should use softly rounded, translucent cards.'
  Assert-Condition ($css -match '(?s)\.contact-cta:focus-visible\s*\{[^}]*outline:') 'Contact call to action needs a visible keyboard focus state.'
  Assert-Condition ([regex]::Matches($html, '<svg viewBox="0 0 24 24" focusable="false">').Count -eq 2) 'Location and phone icons should be decorative SVGs.'
  Assert-Condition ($css -match '(?s)\.footer-inner\s*\{[^}]*display:\s*grid') 'Footer should use a structured responsive layout.'
  Assert-Condition ($css -match '(?s)\.footer-nav-list\s*\{[^}]*display:\s*flex[^}]*flex-wrap:\s*wrap') 'Footer navigation should wrap cleanly on narrow screens.'
  Assert-Condition ($html -match 'class="footer-mark" src="\./assets/images/the-tailor-karen-mark\.svg" alt=""') 'Footer should use the custom tailor logo.'
  $tabletStyles = [regex]::Match($css, '(?s)@media\s*\(min-width:\s*600px\)\s*\{(.*?)(?=@media|$)').Groups[1].Value
  Assert-Condition ($tabletStyles -match '\.footer-main\s*\{[^}]*grid-template-columns:\s*minmax\(0,\s*0\.8fr\)\s*minmax\(0,\s*1\.2fr\)') 'Footer brand and links should align in columns on wider screens.'
  $desktopStyles = [regex]::Match($css, '(?s)@media\s*\(min-width:\s*900px\)\s*\{(.*?)(?=@media|$)').Groups[1].Value
  Assert-Condition ($desktopStyles -match '\.contact-panel\s*\{[^}]*grid-template-columns:\s*minmax\(0,\s*0\.88fr\)\s*minmax\(0,\s*1\.12fr\)') 'Desktop contact panel should use an asymmetric split layout.'
}

Invoke-UiTest 'Services section uses editorial typography and refined card details' {
  Assert-Condition ($html -match 'class="services-heading-copy"') 'Editorial service heading wrapper is missing.'
  Assert-Condition ($html -match 'class="services-turnaround"') 'Turnaround information should have a dedicated callout.'
  Assert-Condition ([regex]::Matches($html, 'class="service-index"').Count -eq 3) 'Each service category should have an editorial index.'
  Assert-Condition ($html -match 'class="premium-heading-copy"') 'Premium services heading wrapper is missing.'
  Assert-Condition ($css -match '(?s)\.services-header h2\s*\{[^}]*font-size:\s*clamp') 'Service heading needs a responsive display scale.'
  Assert-Condition ($css -match '(?s)\.service-card\s*\{[^}]*border-radius:\s*var\(--radius-large\)') 'Service cards should use the larger rounded panel style.'
  Assert-Condition ($css -match '(?s)\.service-card summary::after\s*\{[^}]*border-radius:\s*50%') 'Accordion indicators should use a rounded outline.'
  Assert-Condition ([regex]::Matches($html, 'class="premium-card-kicker"').Count -eq 2) 'Optional services should have distinct editorial labels.'
  Assert-Condition ($css -match '(?s)\.premium-heading \.eyebrow\s*\{[^}]*border-radius:\s*var\(--radius-control\)[^}]*background:\s*#f1ecdf') 'Optional services should use a soft gold pill rather than a hard accent border.'
  Assert-Condition ($css -notmatch '\.premium-services\s*\{[^}]*border-top:\s*2px solid var\(--color-gold\)') 'Sharp gold border remains on the optional services panel.'
  $desktopStyles = [regex]::Match($css, '(?s)@media\s*\(min-width:\s*900px\)\s*\{(.*?)(?=@media|$)').Groups[1].Value
  Assert-Condition ($desktopStyles -match '\.services-header\s*\{[^}]*grid-template-columns:\s*minmax\(0,\s*1\.35fr\)\s*minmax\(17rem,\s*0\.65fr\)') 'Desktop service introduction should use an editorial split layout.'
}

Invoke-UiTest 'About section pairs the family tailoring story with an image card' {
  $about = [regex]::Match($html, '(?is)<section\b[^>]*id="about"[^>]*>(.*?)</section>')
  Assert-Condition $about.Success 'About section is missing.'
  Assert-Condition ($about.Groups[1].Value -match 'id="about-title"') 'About section heading is missing.'
  Assert-Condition ($about.Groups[1].Value -match 'class="about-lead">The right outfit can turn a moment into a memory\.') 'About summary should open with a compelling hook.'
  $aboutSummary = [regex]::Match($about.Groups[1].Value, '(?is)<div class="about-copy">(.*?)<details class="about-more">').Groups[1].Value
  Assert-Condition ($aboutSummary -match 'occasions you celebrate and the everyday in between') 'About summary should continue the hook with a personal, relatable promise.'
  Assert-Condition ($aboutSummary -notmatch 'Ankara dresses|senator shirts|bomber jackets') 'About summary should leave specific garment details for the expanded story.'
  Assert-Condition ($about.Groups[1].Value -match 'class="about-more">\s*<summary>Read more about The Tailor Karen</summary>') 'About section should provide a native Read More disclosure.'
  Assert-Condition ($about.Groups[1].Value -match 'every piece begins with your idea') 'Expanded story should continue by explaining the tailoring process.'
  Assert-Condition ($about.Groups[1].Value -match 'your partner or your little ones') 'Expanded about story should describe tailoring for the family.'
  Assert-Condition ($about.Groups[1].Value -match 'palazzo two-pieces, Ankara dresses') 'Expanded about story should describe the featured custom garments.'
  Assert-Condition ($about.Groups[1].Value -match 'professional alterations and repairs') 'Expanded about story should describe alteration and repair services.'
  Assert-Condition ($about.Groups[1].Value -match 'class="about-image-card"') 'About image card is missing.'
  Assert-Condition ($about.Groups[1].Value -match 'src="\./assets/images/measurements-img\.jpg"[^>]*alt="[^"]+"') 'About image needs a valid source and descriptive alt text.'
  Assert-Condition ($about.Groups[1].Value -match 'class="about-image-caption"') 'About image caption is missing.'
  Assert-Condition ($css -match '(?s)\.about-layout\s*\{[^}]*display:\s*grid[^}]*grid-template-columns:\s*minmax\(0,\s*1fr\)') 'About content should stack on narrow viewports.'
  Assert-Condition ($css -match '(?s)\.about-image-card\s*\{[^}]*aspect-ratio:\s*4\s*/\s*3[^}]*border-radius:\s*var\(--radius-large\)') 'About image should be presented in a rounded image card.'
  Assert-Condition ($css -match '(?s)\.about-more summary:focus-visible\s*\{[^}]*outline:') 'Read More control needs a visible keyboard focus state.'
  $desktopStyles = [regex]::Match($css, '(?s)@media\s*\(min-width:\s*900px\)\s*\{(.*?)(?=@media|$)').Groups[1].Value
  Assert-Condition ($desktopStyles -match '\.about-layout\s*\{[^}]*grid-template-columns:\s*minmax\(0,\s*1\.08fr\)\s*minmax\(16rem,\s*0\.92fr\)') 'Desktop about copy and image should sit side by side.'
}

Invoke-UiTest 'Selected commissions section is removed cleanly' {
  Assert-Condition ($html -notmatch 'id="work"') 'Selected commissions section should be removed.'
  Assert-Condition ($html -notmatch 'href="#work"') 'Navigation should not link to the removed section.'
  Assert-Condition ($css -notmatch '\.work-(section|heading|intro|projects|project|clients|client-list|gallery-link)\b') 'Styles for the removed section should be removed.'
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

Invoke-UiTest 'Footer displays the copyright symbol and year' {
  $footer = [regex]::Match($html, '(?is)<footer\b[^>]*>(.*?)</footer>')
  Assert-Condition $footer.Success 'Footer is missing.'
  Assert-Condition ($footer.Groups[1].Value -match '&copy;|©') 'Copyright symbol is missing from the footer.'
  Assert-Condition ($footer.Groups[1].Value -match '2026') 'Footer year is missing.'
  Assert-Condition ($footer.Groups[1].Value -notmatch '&middot;|·') 'Dot separator remains in the footer.'
  $footerNav = [regex]::Match($footer.Groups[1].Value, '(?is)<nav\b[^>]*class="footer-nav"[^>]*>(.*?)</nav>')
  Assert-Condition $footerNav.Success 'Footer navigation is missing.'
  Assert-Condition ($footerNav.Groups[1].Value -match 'href="#services">Services</a>') 'Footer Services link is missing.'
  Assert-Condition ($footerNav.Groups[1].Value -match 'href="#gallery">Gallery</a>') 'Footer Gallery link is missing.'
  Assert-Condition ($footerNav.Groups[1].Value -match 'href="#about">Our story</a>') 'Footer About link is missing.'
  Assert-Condition ($footerNav.Groups[1].Value -match 'href="#contact">Contact</a>') 'Footer Contact link is missing.'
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
    'Everyday Alterations',
    'Clothing Repairs',
    'Official &amp; Custom Wear',
    '48-hour standard turnaround',
    'Same-day express available on request',
    'Hemming &amp; Length',
    'From KES 300',
    'Waist &amp; Seat Resizing',
    'From KES 500',
    'Tapering &amp; Slimming',
    'From KES 600',
    'Sleeve &amp; Strap Adjustments',
    'From KES 400',
    'Zipper &amp; Fasteners',
    'From KES 350',
    'Seam &amp; Tear Mending',
    'From KES 250',
    'Darning &amp; Invisible Mending',
    'From KES 700',
    'Suit &amp; Blazer Tailoring',
    'From KES 1,200',
    'Bridal &amp; Evening Gowns',
    'From KES 1,500',
    'Uniforms &amp; Corporate Wear',
    'Bulk Rates',
    'Custom Fit &amp; Upcycling',
    'Quote',
    'Custom Outfit Styles',
    'Premium Services',
    'Express Orders',
    '20% extra fee',
    'A 20% fee is added to the standard service price',
    'Door-to-Door Service',
    'Location-based logistics fee',
    'logistics fee applies and depends on your location',
    'Palazzo 2-pieces',
    'Ankara dresses',
    'Senator shirts and trousers',
    'Kimonos',
    'Bomber jackets'
  )) {
    Assert-Condition ($html.Contains($service)) "Required service content is missing: $service"
  }
  $services = [regex]::Match($html, '(?is)<section\b[^>]*id="services"[^>]*>(.*?)</section>')
  Assert-Condition ([regex]::Matches($services.Groups[1].Value, '(?i)<details\b').Count -eq 13) 'Expected 13 expandable service details.'
  Assert-Condition ($html -match 'href="https://wa\.me/254114135494"[^>]*>\s*Ask about services on WhatsApp') 'Services WhatsApp CTA is missing or misdirected.'
  Assert-Condition ($css -match '\.service-card summary::after') 'Expandable service rows need a visible indicator.'

  $premiumIndex = $html.IndexOf('class="premium-services"', [StringComparison]::Ordinal)
  $lastServiceCardIndex = $html.LastIndexOf('</article>', $premiumIndex, [StringComparison]::Ordinal)
  $servicesCtaIndex = $html.IndexOf('class="services-cta"', $premiumIndex, [StringComparison]::Ordinal)
  Assert-Condition ($premiumIndex -gt $lastServiceCardIndex -and $servicesCtaIndex -gt $premiumIndex) 'Premium Services should stand below the three main service cards.'
  Assert-Condition ([regex]::Matches($html, '(?i)class="premium-card"').Count -eq 2) 'Premium Services should display two standalone options.'
}

Invoke-UiTest 'Contact CTA directs visitors to booking and calling' {
  Assert-Condition ($html -match 'href="https://wa\.me/254114135494"[^>]*>Book your fitting on WhatsApp') 'Booking CTA does not direct visitors to business WhatsApp.'
  Assert-Condition ($html -match 'aria-labelledby="contact-title"') 'Contact call to action should have a labelled section.'
  Assert-Condition ($html -match 'href="tel:\+254114135494"> \+254 114 135 494|href="tel:\+254114135494">\+254 114 135 494') 'Phone number should be a working telephone link.'
  Assert-Condition ($html -match '<strong>Location</strong>\s*<span class="contact-value">Karen Town Centre, Nairobi') 'Location should remain visible in the CTA.'
  Assert-Condition ($html -notmatch 'class="whatsapp-link"') 'Redundant WhatsApp contact icon should not remain beside the primary CTA.'
}

Invoke-UiTest 'Gallery slider uses the provided images with captions and alt text' {
  $galleryMatch = [regex]::Match($html, '(?is)<section\b[^>]*id="gallery"[^>]*>(.*?)</section>')
  Assert-Condition $galleryMatch.Success 'Gallery section is missing.'
  $gallery = $galleryMatch.Groups[1].Value
  Assert-Condition ($gallery -match 'class="gallery-slider" role="region" aria-label="Gallery photo slider" tabindex="0"') 'Gallery slider should have an accessible name and keyboard focus.'
  Assert-Condition ($gallery -match 'class="gallery-scroll-hint"') 'Visible gallery scroll instructions are missing.'
  $images = @([regex]::Matches($gallery, '(?is)<img\b[^>]*>'))
  $expectedSources = @(
    './assets/images/measurements-img.jpg',
    './assets/images/cutting-img.jpg',
    './assets/images/repair-img.jpg',
    './assets/images/packaging-img.jpg'
  )
  Assert-Condition ($images.Count -eq $expectedSources.Count) 'Gallery should contain all four supplied images.'
  Assert-Condition ([regex]::Matches($gallery, '(?is)<figure\b[^>]*class="gallery-card"').Count -eq 4) 'Each gallery image should have its own figure card.'
  Assert-Condition ([regex]::Matches($gallery, '(?is)<figcaption\b[^>]*class="gallery-caption"').Count -eq 4) 'Each gallery card should have a descriptive caption.'
  Assert-Condition ($gallery -notmatch 'gallery-placeholder|pending') 'Gallery still contains placeholder content.'

  for ($index = 0; $index -lt $images.Count; $index++) {
    $image = $images[$index].Value
    $sourceMatch = [regex]::Match($image, '\bsrc="([^"]+)"')
    $altMatch = [regex]::Match($image, '\balt="([^"]+)"')
    Assert-Condition ($sourceMatch.Success -and $sourceMatch.Groups[1].Value -eq $expectedSources[$index]) "Unexpected gallery source at position $($index + 1)."
    Assert-Condition ($altMatch.Success -and -not [string]::IsNullOrWhiteSpace($altMatch.Groups[1].Value)) "Gallery image $($index + 1) needs descriptive alt text."
    Assert-Condition ($image -match '\bloading="lazy"') "Gallery image $($index + 1) should load lazily."
    $imagePath = Join-Path $projectRoot ($sourceMatch.Groups[1].Value -replace '/', '\')
    Assert-Condition (Test-Path -LiteralPath $imagePath -PathType Leaf) "Gallery image file is missing: $($sourceMatch.Groups[1].Value)"
  }
}

Invoke-UiTest 'Page contains no JavaScript' {
  Assert-Condition ($html -notmatch '(?is)<script\b') 'Script element found in the HTML.'
  Assert-Condition ($html -notmatch '(?i)\bon[a-z]+\s*=') 'Inline JavaScript event handler found in the HTML.'
}

Invoke-UiTest 'CSS provides responsive service grid and scrollable gallery slider' {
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
  Assert-Condition ($baseStyles -match '(?s)\.card-grid\s*\{[^}]*grid-template-columns:\s*minmax\(0,\s*1fr\)') 'Single-column mobile service grid is missing.'
  Assert-Condition ($baseStyles -match '(?s)\.gallery-slider\s*\{[^}]*grid-auto-columns:\s*88%[^}]*grid-auto-flow:\s*column[^}]*overflow-x:\s*auto[^}]*scroll-snap-type:\s*x mandatory') 'Scrollable, snap-aligned mobile gallery is missing.'
  Assert-Condition ($tabletStyles -match 'grid-template-columns:\s*repeat\(2,\s*minmax\(0,\s*1fr\)\)') 'Two-column 600px layout is missing.'
  Assert-Condition ($desktopStyles -match '\.card-grid\s*\{[^}]*grid-template-columns:\s*repeat\(3,\s*minmax\(0,\s*1fr\)\)') 'Three-column 900px service layout is missing.'
  Assert-Condition ($tabletStyles -match '(?s)\.gallery-slider\s*\{[^}]*grid-auto-columns:\s*80%') 'Tablet gallery cards should remain large while scrolling.'
  Assert-Condition ($desktopStyles -match '(?s)\.gallery-slider\s*\{[^}]*grid-auto-columns:\s*74%') 'Desktop gallery cards should remain large while scrolling.'
  Assert-Condition ($baseStyles -match '(?s)\.gallery-slider\s*\{[^}]*scroll-behavior:\s*smooth[^}]*scroll-padding-inline:\s*1rem[^}]*-webkit-overflow-scrolling:\s*touch') 'Gallery should use smooth, touch-friendly scrolling with a refined snap offset.'
  Assert-Condition ($css -match '(?s)@media\s*\(prefers-reduced-motion:\s*reduce\)\s*\{.*?\.gallery-slider\s*\{[^}]*scroll-behavior:\s*auto[^}]*scroll-snap-type:\s*x proximity') 'Gallery motion should soften for users who request reduced motion.'
  Assert-Condition ($css -match '(?s)\.gallery-slider::-webkit-scrollbar-thumb\s*\{[^}]*background:\s*var\(--color-gold\)') 'Visible gallery scrollbar styling is missing.'
  Assert-Condition ($css -match '(?s)\.gallery-slider:focus-visible\s*\{[^}]*outline:') 'Keyboard focus styling for the gallery slider is missing.'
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
  Assert-Condition ($css -match '(?s)html\s*\{[^}]*scroll-padding-block-start:\s*1\.5rem') 'Anchor navigation should leave a refined scroll offset.'
  Assert-Condition ($css -match '(?s)section\[id\]\s*\{[^}]*scroll-margin-block-start:\s*1\.5rem') 'Section anchors should align with the scroll offset.'
  Assert-Condition ($css -match '(?s)\.site-nav a::after\s*\{[^}]*transition:\s*transform\s+220ms\s+ease') 'Navigation accent should animate smoothly.'
  Assert-Condition ($css -match '(?s)@media\s*\(prefers-reduced-motion:\s*reduce\)\s*\{[^}]*html\s*\{[^}]*scroll-behavior:\s*auto') 'Reduced-motion preference should disable smooth scrolling.'
}

Write-Output "`nUI contract tests: $passed passed, $failed failed."
if ($failed -gt 0) {
  exit 1
}
