# The Tailor Karen Website

A responsive one-page website for The Tailor Karen, planned as a static HTML and CSS project.

## Project files

- `index.html` — semantic page structure and content
- `style.css` — mobile-first styling and responsive layouts
- `assets/images/the-tailor-karen-mark.svg` — custom needle-and-monogram brand logo
- `images/` — four owner-approved gallery photos (`outfit-1.jpg` through `outfit-4.jpg`)

## Preview

Open `index.html` in a browser. The site uses relative paths and does not require a build step.

## UI contract tests

The dependency-free PowerShell checks cover page structure, navigation targets, required service content, gallery slots/assets, and responsive/accessibility CSS contracts. Run them from the project root in Windows PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\ui-contract.tests.ps1
```

These are static contract tests; review the page in a browser at the PRD's target widths for visual layout checks.

## Before publishing

The following owner-provided content is still needed:

- WhatsApp and phone number
- Four business-owned or otherwise permitted gallery photos, with accurate descriptions
- Approval of the headline and About text

Do not publish while the gallery and contact links are still marked as pending. Do not add prices, reviews, opening hours, or other unverified business details.

## Scope

This project uses HTML5 and CSS3 only. It has no JavaScript, framework, build tooling, online ordering, booking, payments, contact form, user accounts, database, blog, or extra pages.
