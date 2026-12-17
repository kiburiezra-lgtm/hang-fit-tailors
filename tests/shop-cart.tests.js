const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const path = require("node:path");

const source = fs.readFileSync(
  path.join(__dirname, "..", "assets", "js", "shop-cart.js"),
  "utf8"
);
const window = {};
vm.runInNewContext(source, { window });

const cartApi = window.ReadyWearCart;
const product = {
  id: "test-outfit",
  priceKes: 2500,
  variants: [
    { id: "size-s", label: "S", stock: 1 },
    { id: "size-m", label: "M", stock: 2 }
  ]
};

let cart = cartApi.addItem([], product, "size-m");
cart = cartApi.addItem(cart, product, "size-m");
assert.equal(cart.length, 1);
assert.equal(cart[0].quantity, 2);
assert.equal(cartApi.getSubtotal(cart, [product]), 5000);

assert.throws(
  () => cartApi.addItem(cart, product, "size-m"),
  /available quantity/
);
const singleItemCart = cartApi.addItem([], product, "size-s");
assert.throws(() => cartApi.addItem(singleItemCart, product, "size-s"), /available quantity/);

cart = cartApi.setQuantity(cart, product, "size-m", 1);
assert.equal(cart[0].quantity, 1);
assert.equal(cartApi.getSubtotal(cart, [product]), 2500);

cart = cartApi.removeItem(cart, product.id, "size-m");
assert.equal(cart.length, 0);
assert.equal(cartApi.getSubtotal(cart, [product]), 0);

assert.throws(
  () => cartApi.setQuantity([], product, "size-m", 1),
  /not in your bag/
);

console.log("Shop cart behavior checks passed.");
