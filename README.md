# The Tailor Karen Website

A responsive one-page website for The Tailor Karen, planned as a static HTML and CSS project.

## Project files

- `index.html` — semantic page structure and content
- `shop.html` — separate ready-to-wear storefront and shopping bag
- `assets/css/style.css` — mobile-first styling and responsive layouts
- `assets/js/ready-to-wear-products.js` — owner-managed, local product catalogue
- `assets/js/shop.js` and `assets/js/shop-cart.js` — client-side catalogue and cart behavior
- `assets/images/the-tailor-karen-mark.svg` — custom needle-and-monogram brand logo
- `images/` — four owner-approved gallery photos (`outfit-1.jpg` through `outfit-4.jpg`)

## Preview

Open `index.html` or `shop.html` in a browser. The storefront uses local HTML, CSS, and JavaScript files and does not require a build step or external API.

## UI contract tests

The dependency-free PowerShell checks cover page structure, navigation targets, required service content, gallery slots/assets, and responsive/accessibility CSS contracts. Run them from the project root in Windows PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\ui-contract.tests.ps1
node .\tests\shop-contract.tests.js
node .\tests\shop-cart.tests.js
```

These are static contract tests; review the page in a browser at the PRD's target widths for visual layout checks.

## Before publishing

The following owner-provided content is still needed:

- WhatsApp and phone number
- Four business-owned or otherwise permitted gallery photos, with accurate descriptions
- Approval of the headline and About text

Do not publish while the gallery and contact links are still marked as pending. Do not add prices, reviews, opening hours, or other unverified business details.

The ready-to-wear catalogue is intentionally empty until the business supplies approved product names, descriptions, photos, prices, sizes/options, and availability. Add only confirmed listings to `assets/js/ready-to-wear-products.js`; each entry needs `id`, `category`, `name`, `description`, `image`, `imageAlt`, `priceKes`, and `variants` (`id`, `label`, and integer `stock` per option).

## Scope

The homepage remains a static HTML/CSS page. The separate shop uses vanilla JavaScript for the product catalogue and a session-persisted shopping bag. It has no backend, external APIs, automatic stock verification, user accounts, or online payments. Sending the bag on WhatsApp is an order request only: the business must confirm availability, payment, and fulfilment, and no stock is reserved by the page. M-Pesa checkout is not connected.

See [PRD Ready-to-Wear Ecommerce.md](./PRD%20Ready-to-Wear%20Ecommerce.md) for the full ecommerce requirements and phased path to a verified payment integration.
