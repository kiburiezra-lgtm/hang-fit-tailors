const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const root = path.join(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
const home = read("index.html");
const shop = read("shop.html");
const css = read(path.join("assets", "css", "style.css"));
const products = read(path.join("assets", "js", "ready-to-wear-products.js"));
const shopScript = read(path.join("assets", "js", "shop.js"));
const cartScript = read(path.join("assets", "js", "shop-cart.js"));

assert.match(home, /<a href="\.\/shop\.html">Shop<\/a>/);
assert.match(shop, /<title>Ready to Wear \| The Tailor Karen<\/title>/);
assert.match(shop, /id="products"/);
assert.match(shop, /id="cart"/);
assert.match(shop, /id="shop-filters"[^>]*aria-label="Filter ready-to-wear products by category"/);
assert.match(shop, /id="whatsapp-order-link"/);
assert.match(shop, /No online payment is taken here/);
assert.match(products, /window\.READY_TO_WEAR_PRODUCTS\s*=\s*\[\s*\]/);
assert.match(shop, /ready-to-wear-products\.js/);
assert.match(shop, /shop-cart\.js/);
assert.match(shop, /shop\.js/);
assert.doesNotMatch(shopScript, /\bfetch\s*\(|XMLHttpRequest|axios\./);
assert.match(css, /\.shop-products-grid\s*\{[^}]*grid-template-columns:\s*minmax\(0,\s*1fr\)/s);
assert.match(shopScript, /product\.category/);
assert.match(shopScript, /aria-pressed/);
assert.match(css, /\.shop-variant-select:focus-visible,[^{}]*\{[^}]*outline:/s);
assert.match(css, /\.shop-order-button\[hidden\]\s*\{[^}]*display:\s*none/s);
assert.match(cartScript, /variant\.stock/);

console.log("Shop contract checks passed.");
