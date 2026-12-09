# PRD: The Tailor Karen Website

Dec 8, 2026 · @Ezra

## Overview

This project delivers a responsive one-page website for The Tailor Karen, a custom tailoring business at Karen Town Centre, Nairobi. It is built with HTML and CSS only, using GitHub Copilot in VS Code.

**Goals**

- Show what the business makes and does
- Show visitors where the shop is
- Let visitors reach the shop by WhatsApp or phone in one tap

**Users**

- New customers looking for a tailor, mostly expected on phones
- Existing customers who want to see outfits or get in touch

## Scope and page requirements

The page has seven parts, in this order.

| Section | Must contain |
| --- | --- |
| Header | The Tailor Karen name and custom logo; links to Services, Gallery, About and Contact |
| Hero | Headline, one short sentence, "Chat on WhatsApp" button |
| Services | Three detailed cards: Everyday Alterations, Clothing Repairs, and Official & Custom Wear; include the supplied 48-hour/same-day turnaround note, item descriptions and prices, plus the custom outfit list (palazzo 2-pieces, Ankara dresses, senator shirts and trousers, kimonos, and bomber jackets). A separate Premium Services panel below the cards lists express orders with a 20% extra fee and door-to-door service with location-based logistics fees. |
| Gallery | Four photos, `images/outfit-1.jpg` to `images/outfit-4.jpg` |
| About | Short paragraph about custom tailoring at the Karen shop |
| Contact | Location, WhatsApp link, phone link |
| Footer | Business name and the year 2026 |

**Out of scope:** online payments, online ordering or booking, contact form, user accounts, database, blog and extra pages.

## Development constraints

Every constraint below is mandatory.

**Technology**

- HTML5 and CSS3 only
- No JavaScript, frameworks, libraries or build tools
- One HTML file (`index.html`) and one stylesheet (`style.css`)
- Photos in `images/`, plus a `README.md`
- Semantic HTML with a viewport meta tag, page title and meta description

**Content**

- No invented prices, reviews, opening hours or contact details
- Use the business's own photos, or photos it has permission to use
- Every image has descriptive alt text

**Using Copilot**

- Give Copilot the project rules before it creates any file
- Run one prompt per stage and check the result in a browser
- The developer runs all Git commands, not Copilot

**Hosting**

- GitHub Pages from a public repository
- Relative file paths, with file names matching exactly, including capital letters
- No passwords or private information in the repository

## Design and responsive requirements

The design is mobile-first: phone styles are the default and media queries add to them.

| Screen width | Services | Gallery | Other layout |
| --- | --- | --- | --- |
| Below 600px | 1 column | 2 columns | Navigation links wrap |
| From 600px | 2 columns | 2 columns | No other change |
| From 900px | 3 columns | 2 columns | Name and navigation on one row; larger hero |
| From 1200px | 3 columns | 2 columns | Content centred, maximum width 1140px |

- Colours are CSS variables: deep green, warm gold, cream and dark grey
- Flexbox for header and navigation; CSS Grid for services and gallery
- `box-sizing: border-box` and a simple reset
- Gallery photos are equal in size, using `object-fit: cover`
- Images never overflow, and nothing scrolls sideways at 360px
- Buttons and links have hover and keyboard focus states
- Navigation scrolls smoothly to each section
- Normal text has a contrast ratio of at least 4.5:1

## Git workflow and deployment

Git is initialised before any code is written, and the website is built on `feature/homepage`.

1. Create an empty public GitHub repository named `hangfit-website`.
2. Run `git init -b main` in the project folder.
3. Commit `README.md`, connect the remote and push `main`.
4. Create the branch with `git switch -c feature/homepage`.
5. Commit after each stage, using the messages below.
6. Push the branch, open a pull request and merge it into `main`.
7. Turn on GitHub Pages from `main`, folder `/ (root)`.

| Stage | Commit message |
| --- | --- |
| Setup | Initial commit: add README |
| Structure | Add homepage HTML structure |
| Styling | Add base mobile-first styling |
| Responsiveness | Add responsive media queries |
| Finish | Add gallery photos, contact details and final fixes |

## Acceptance criteria

The website is complete when every item is ticked.

- [ ] All seven page parts are present and in order
- [ ] All navigation, WhatsApp and phone links work
- [ ] Layout is correct at 360px, 768px, 1024px and 1366px
- [ ] All four photos load and have accurate alt text
- [ ] The project contains no JavaScript
- [ ] The pull request is merged and the live GitHub Pages link opens on a phone

## Open items

- [ ] Provide the WhatsApp and phone number
- [ ] Choose the four gallery photos
- [ ] Approve the headline and About text
