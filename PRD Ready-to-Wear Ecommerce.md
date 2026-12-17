# PRD: Ready-to-Wear Shop

Dec 17, 2026 · The Tailor Karen

## Overview

Add a dedicated online shop for ready-to-wear outfits sold by The Tailor Karen. Customers should be able to browse available products, choose a size or other available variant, add items to a cart, and complete an order using M-Pesa. After checkout, customers can open WhatsApp with a prepared order receipt and choose to send it to the business.

The existing website is a static, one-page HTML/CSS site. Its current requirements explicitly exclude ecommerce; this document proposes a separate shop experience and the services it requires. Implementation is planned for the `e-commerce-website` branch, with live payments gated on provider verification, business setup, and acceptance testing.

## Goals

- Make ready-to-wear outfits and their current prices and availability easy to browse, especially on phones.
- Let customers select product variants, review a cart, and place an order without creating an account.
- Accept M-Pesa payment and record an order as paid only after trusted payment confirmation.
- Give customers a convenient way to share their order receipt with the business on WhatsApp.
- Let the business maintain product details, availability, and orders without editing application code.

## Non-goals

- Online booking or payment for tailoring, alterations, repairs, or made-to-measure work.
- Automatic WhatsApp messages sent by the business to customers. The initial flow is customer-initiated sharing.
- Customer accounts, loyalty features, subscriptions, wishlists, or a marketplace for other sellers.
- International sales, delivery, or currencies unless the business later confirms a need.
- Building a custom payment processor or storing payment credentials.

## Users

- **Shopper:** Primarily a phone user in Kenya who wants to find a ready-to-wear outfit, check its size and availability, pay, and understand delivery or collection arrangements.
- **Shop operator:** A business owner or authorized staff member who needs to update the catalogue and handle incoming paid orders.

## Proposed experience

Keep the current informational website as the brand homepage and add a clearly visible “Shop ready-to-wear” link to a dedicated shop experience. The shop may be hosted separately and linked from the current site; its final URL and branding integration depend on the platform decision.

Recommended implementation direction: use a hosted ecommerce platform or managed service that demonstrably supports Kenyan M-Pesa checkout, product/stock administration, and order records. Keep the existing static site on its current hosting and link to the shop, preferably on a business-owned domain or subdomain if available. Do not put payment credentials, order secrets, or payment-confirmation logic in the static website. If no hosted option meets the requirements, evaluate a custom backend as a separate engineering decision.

Platform and M-Pesa provider capabilities, fees, account eligibility, callbacks, and WhatsApp behavior must be verified before selecting a vendor. This PRD does not assume that a particular provider or platform is already configured or approved.

## API-free storefront scope

The first implementation on `e-commerce-website` is a static storefront with client-side cart behavior and a customer-initiated WhatsApp order request. Product data is maintained locally in `assets/js/ready-to-wear-products.js`; there is no server, external API, authoritative inventory check, or online payment.

The WhatsApp action sends a prefilled request for the business to review. It does not reserve stock, confirm an order, send a receipt automatically, or confirm payment. The business must reply with availability, payment instructions, and delivery or collection details. M-Pesa checkout and server-verified payment states remain a later phase and must not be represented as active in this version.

The catalogue must remain empty until owner-approved product names, images, descriptions, prices, variants, and stock are provided. Do not substitute tailoring-process photos or made-to-measure service examples for ready-to-wear products.

## Collection visual direction

Use the reference template as high-level inspiration for a centered collection heading, category filter pills, and image-led product cards. Adapt these patterns to The Tailor Karen's existing cream, deep-green, and warm-gold palette, editorial serif headings, and restrained styling. Product cards should prioritize owner-approved outfit photography, category, name, KES price, size/option, and the add-to-bag action. Do not copy the template's restaurant-specific content, assets, or exact visual composition.

## Phased delivery and implementation plan

Implement the shop in order on the `e-commerce-website` branch. Each phase should be reviewed against its exit criteria before starting the next. Keep the existing homepage available throughout; do not publish an empty or sample catalogue as real inventory. Product content and payment credentials must come from the business and the selected provider, not source-code placeholders.

### Phase 0: Readiness and platform decision

**Work**

- Confirm product information, approved photos, variants, stock rules, delivery/collection process, and returns/refund policies.
- Compare hosted ecommerce options against required Kenya M-Pesa support, server-verified payment results, stock/order administration, fees, data export, and support.
- Confirm business eligibility and onboarding needs with the selected platform/payment provider. Create sandbox/test access through the provider's secure account process; do not send secrets in chat or commit them.
- Confirm the shop URL and business WhatsApp destination.

**Exit criteria**

- The business approves the catalogue and fulfilment policies needed for launch.
- A platform and M-Pesa test route are selected based on verified current provider capabilities and fees.
- A staging environment and authorized test access are available, with a documented path for securely configuring secrets.

### Phase 1: Shop foundation and branded entry

**Work**

- Configure the selected platform's staging shop and basic brand presentation.
- Add a clear “Shop ready-to-wear” entry point from the existing Tailor Karen website and define how customers return to the main site.
- Set up the catalogue structure and navigation without publishing unapproved product claims or sample stock.
- Confirm mobile, keyboard, and screen-reader behavior for the shop shell.

**Exit criteria**

- A shopper can reach the staging shop from the homepage and navigate back.
- The shop shell works at phone and desktop sizes and has no real products or prices until approved data is loaded.
- The current API-free storefront implements the local shop shell and homepage entry point; hosted-platform setup is still required for production operations.

### Phase 2: Product catalogue and content

**Work**

- Load approved products, photos, KES prices, size/color variants, stock, and size guidance.
- Build and review listing/detail pages, availability states, and any justified category/size filters.
- Confirm the business can add, edit, unpublish, and mark items sold out in the platform's admin interface.

**Exit criteria**

- Every published listing has owner-approved content and accurate variant/availability information.
- Unavailable products cannot be selected for purchase, and staff can maintain the catalogue without code changes.

### Phase 3: Cart and guest checkout

**Work**

- Implement or configure add/update/remove cart behavior and itemized totals.
- Add guest checkout fields based on the confirmed fulfilment process and show fees and order details before payment.
- Recheck prices and stock at checkout; resolve changed/unavailable items before continuing.

**Exit criteria**

- Cart totals and variants are correct through add, edit, remove, and refresh scenarios.
- Checkout does not require an account and does not proceed with stale price or stock information.

### Phase 4: M-Pesa payment and order records

**Work**

- Integrate the selected provider's supported M-Pesa checkout in its test environment.
- Persist orders and handle pending, successful, failed, canceled, timed-out, repeated, and delayed payment notifications.
- Validate payment through the provider's trusted server-side mechanism; never rely on a browser redirect or screenshot.
- Verify that secrets are configured outside the repository and client-side bundle.

**Exit criteria**

- Test cases show that only verified successful payments mark one order paid.
- Failed or uncertain payments remain visibly distinct and can be safely retried or reconciled.
- No live payment is enabled before provider-approved production setup and end-to-end testing.

### Phase 5: Receipt sharing and order operations

**Work**

- Add the customer-initiated “Share receipt on WhatsApp” action and a copy-receipt fallback.
- Confirm that the message is correctly encoded, contains only necessary order details, and opens to the approved business number.
- Configure order/stock administration and document staff steps for fulfilment, payment reconciliation, cancellation, and refunds.

**Exit criteria**

- The customer reviews and explicitly sends the WhatsApp message; the UI does not claim that opening WhatsApp means the receipt was delivered.
- Staff can find a paid order and follow the approved fulfilment and issue-resolution process.

### Phase 6: Acceptance, pilot, and launch

**Work**

- Run the end-to-end acceptance checklist on phone, tablet, desktop, keyboard, and supported assistive technology.
- Test successful, failed, delayed, and duplicate payment outcomes in the provider's test environment.
- Verify privacy/policy text, domain and HTTPS, stock accuracy, fulfilment readiness, support ownership, and production credentials inside the provider's secure configuration.
- Pilot with a small owner-approved set of products/orders before wider promotion.

**Exit criteria**

- All acceptance criteria pass and the business signs off on products, fees, policies, payment and fulfilment procedures.
- A monitored rollback/disable path exists for checkout if payment or stock handling fails.
- Production checkout is enabled only after explicit business/provider readiness and test sign-off.

### Branch implementation practice

- Keep work on `e-commerce-website`; make one focused change set per phase and run the relevant checks before moving on.
- Commit only application code and non-sensitive configuration/documentation. Never commit API keys, M-Pesa credentials, customer records, or production payment data.
- If the selected hosted platform makes a phase primarily configuration-based, record the setup and verification steps without copying secrets into this repository.

## Functional requirements

### 1. Shop catalogue

- Show a responsive product listing with product image(s), name, price in KES, and a clear availability state.
- Support product details with description, available sizes and other variants (such as color, only where applicable), a size guide, and additional images.
- Allow customers to browse all products and, if the catalogue warrants it, filter by category, size, or availability.
- Make unavailable or sold-out products visibly unavailable and prevent them from being added to the cart.
- Use only business-approved product photos and accurate product descriptions.
- Show delivery or collection information and the applicable policy before payment.

### 2. Cart

- Let shoppers add a chosen product variant, change quantity, and remove items.
- Show each line item, selected options, unit price, quantity, line total, subtotal, delivery fee (when known), and final total.
- Recalculate totals when the cart changes; prices and fees must be clear before the shopper pays.
- Preserve the cart during the current shopping visit and provide a clear empty-cart state.
- Recheck availability and current prices before starting payment. If an item is no longer available or a price changed, explain the issue and require the shopper to review the updated cart before proceeding.
- Do not imply that an item is reserved until the business/platform has a confirmed reservation policy.

### 3. Checkout and M-Pesa

- Allow checkout without creating a customer account.
- Collect only the information needed to process the order and fulfill it: customer name, mobile number, and the delivery or collection details required by the business's confirmed fulfilment policy.
- Show the complete order summary, customer details, delivery/collection choice, fees, and total for review before payment.
- Offer M-Pesa as the initial online payment method. Confirm the exact provider and payment flow (for example, a provider-hosted flow or an M-Pesa prompt) during platform selection.
- Clearly show when payment is pending, successful, failed, canceled, or timed out, with a way to retry or return to the cart where appropriate.
- Create one order record and mark it paid only after the provider's trusted server-side confirmation is validated. A browser redirect, screenshot, or customer-entered confirmation code alone must not count as payment confirmation.
- Handle repeated or delayed payment notifications safely so a payment/order is not duplicated and a late confirmation can be reconciled.
- Never store a customer's M-Pesa PIN or payment credentials. Keep provider secrets out of the website repository and browser.
- After successful payment, show a confirmation page with a unique order reference, the paid order summary, and the next-step fulfilment information.

### 4. WhatsApp receipt sharing

- On the successful order confirmation page, provide a “Share receipt on WhatsApp” action.
- The action opens WhatsApp with a URL-encoded, prefilled message for the customer to review and send. Opening WhatsApp does not itself send the message or prove that the business received it.
- Include only the information needed to identify the order: order reference, purchased items and selected variants, quantities, total, payment status, and fulfilment summary.
- Do not put payment credentials, full payment identifiers, or unnecessary personal/delivery details in the WhatsApp URL or message.
- If WhatsApp cannot be opened, keep the on-page confirmation available and provide an accessible way to copy the receipt text.
- Use a business-approved WhatsApp destination. Confirm the correct number before launch; do not assume the number currently displayed on the homepage is approved for order receipts.
- Automatic WhatsApp delivery, delivery-status tracking, and WhatsApp Business API setup are not part of the initial release.

### 5. Product and order operations

- Authorized staff need a platform-provided way to create, edit, publish, unpublish, and mark products sold out without changing source code.
- Product records should support at least: product name, description, images, price, currency, variants, stock/availability, and publication status.
- Staff need to view orders and their payment/fulfilment states, including enough information to reconcile a customer inquiry with a paid order.
- Define how stock is reduced or reserved and how cancellations, refunds, and order corrections are handled before launch.
- Limit administration access to authorized users and protect it with the platform's supported access controls.

## Order states

At minimum, the shop must distinguish:

- **Cart:** Items selected but no order submitted.
- **Payment pending:** Checkout started; payment confirmation has not been validated.
- **Paid:** A valid provider confirmation has been received and associated with the order.
- **Payment failed/canceled/expired:** Payment did not complete; the customer can retry where supported.
- **Fulfilment in progress / fulfilled:** Order preparation and handoff states defined by the business.
- **Cancelled/refunded:** Used only according to a business-approved cancellation and refund process.

The selected ecommerce platform may use different internal names, but it must represent the same distinctions and must not present pending payment as successful.

## Content and business inputs required

The shop cannot be published with invented product or policy details. The business must supply and approve:

- Product names, descriptions, categories, original product photos, prices in KES, sizes/variants, and stock quantities or availability rules.
- Size guide and any product-care or fit information customers need.
- Delivery areas, delivery fees, delivery estimates, collection option/location (if offered), and fulfilment contact/process.
- Returns, exchanges, cancellations, and refund policy for ready-to-wear purchases.
- The business WhatsApp number to receive customer-shared receipts and order questions.
- Business domain or preferred shop URL, if available.
- The legal/business details required by the selected commerce and M-Pesa providers.

## User experience and accessibility

- Design mobile-first and support current desktop and mobile browsers.
- Use semantic headings, labels, buttons, and form controls; all shopping and checkout actions must work by keyboard.
- Provide visible focus states, useful validation messages, accessible names for controls, and text alternatives for product images.
- Do not communicate stock, payment, or form errors by color alone.
- Keep prices, fees, payment state, and selected variants legible and understandable.
- Respect reduced-motion preferences and avoid horizontal overflow at narrow phone widths.

## Privacy, security, and reliability

- Use HTTPS for the shop and payment flow.
- Collect the minimum personal data needed for payment and fulfilment; explain how it is used and retained in a privacy notice before launch.
- Use the selected platform/provider's documented and secure payment confirmation mechanism. Protect callbacks and prevent replay or duplicate-order processing.
- Do not expose credentials, private API keys, or sensitive customer/payment data in client-side code, URLs, source control, or logs.
- Ensure that a temporary provider/network failure does not display a false success state. Preserve enough order/payment status to support safe retry and reconciliation.
- Provide useful, non-sensitive error messages and an operator path to investigate unresolved or delayed payments.

## Success measures

Track, using privacy-appropriate analytics and platform reports where available:

- Product detail views and add-to-cart events.
- Cart-to-checkout and checkout-to-paid conversion.
- M-Pesa payment success, failure, cancellation, and pending rates.
- Orders requiring manual payment or stock reconciliation.
- WhatsApp receipt-share action usage (not message delivery, which the shop cannot confirm in this flow).

Establish baselines after launch; do not set targets until the business has agreed them.

## Acceptance criteria

- [ ] A shopper can open a dedicated ready-to-wear shop from the existing Tailor Karen website.
- [ ] The catalogue displays only approved products with accurate images, KES prices, variants, and availability.
- [ ] A shopper can add, update, and remove cart items and see the correct itemized total before payment.
- [ ] Out-of-stock items cannot be checked out; changed availability or price is clearly presented for shopper review.
- [ ] Checkout works without an account and collects only the information required by the confirmed fulfilment process.
- [ ] Successful M-Pesa provider confirmation creates/updates one order as paid and displays an order reference and receipt.
- [ ] Pending, failed, canceled, timed-out, repeated, and delayed payment outcomes do not result in a false or duplicate paid order.
- [ ] The confirmation page offers a WhatsApp action with a correctly encoded, reviewable receipt; the shopper must explicitly send it.
- [ ] If WhatsApp is unavailable, the order confirmation remains usable and the receipt can be copied.
- [ ] Authorized staff can update catalogue availability and view/reconcile orders without editing website source code.
- [ ] The complete shopping and checkout flow is usable by keyboard and at phone, tablet, and desktop widths.
- [ ] No payment credentials or secrets are committed to the repository or exposed in browser code.

## Risks and dependencies

- M-Pesa integration availability and onboarding requirements depend on the chosen platform/provider and the business's account eligibility.
- Hosted platform fees, transaction costs, supported checkout flows, and data/export capabilities must be reviewed before selection.
- A customer-initiated WhatsApp share depends on the customer's device/app and explicit send action; the shop cannot claim successful delivery.
- Inaccurate stock, size, shipping, or returns information can create disputes; the owner needs a reliable update process.
- Orders may be paid while stock or fulfilment details are being updated; the platform and operating procedure must define reconciliation.
- The existing website is static and cannot securely provide server-side payment verification, inventory management, or order persistence by itself.

## Open decisions

1. Which products, photos, prices, sizes, and stock rules will be included at launch?
2. Which delivery/collection areas, fees, timelines, returns, exchanges, cancellation, and refund policies apply?
3. Which M-Pesa merchant account and payment provider/platform are available to the business, and what payment confirmation flow do they support?
4. Which hosted ecommerce platform meets the M-Pesa, product administration, order management, and customer-data requirements? Confirm current Kenya support and fees before choosing.
5. What domain or URL should the shop use, and should it be a subdomain or the platform's hosted address?
6. Which business WhatsApp number should receive customer-shared receipts?
7. Who will manage products, stock, order fulfilment, payment reconciliation, and customer support?
8. What privacy, retention, tax, and consumer-policy text is required for the selected platform and business?

## Relationship to existing project requirements

The current [website PRD](./PRD%20Hang%20Fit%20Tailors%20Website.md) describes a static HTML/CSS informational homepage and excludes ecommerce. This document proposes a separate shop page and does not change the homepage's static scope. The homepage now links to the API-free shop; hosted platform setup and live payment processing remain outside this implementation. Keep payment processing and authoritative order management outside the static site unless a separately reviewed architecture provides secure backend services.
