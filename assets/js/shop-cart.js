(function () {
  "use strict";

  function findVariant(product, variantId) {
    if (!product || !Array.isArray(product.variants)) {
      throw new TypeError("A product with variants is required.");
    }

    var variant = product.variants.find(function (item) {
      return item.id === variantId;
    });

    if (!variant) {
      throw new RangeError("That product option is no longer available.");
    }

    return variant;
  }

  function validateCart(cart) {
    if (!Array.isArray(cart)) {
      throw new TypeError("The shopping bag must be a list.");
    }
  }

  function addItem(cart, product, variantId) {
    validateCart(cart);

    var variant = findVariant(product, variantId);
    if (!Number.isSafeInteger(variant.stock) || variant.stock < 1) {
      throw new RangeError("That product option is unavailable.");
    }

    var existing = cart.find(function (item) {
      return item.productId === product.id && item.variantId === variantId;
    });

    if (existing && existing.quantity >= variant.stock) {
      throw new RangeError("The available quantity is already in your bag.");
    }

    if (existing) {
      return cart.map(function (item) {
        return item === existing
          ? { productId: item.productId, variantId: item.variantId, quantity: item.quantity + 1 }
          : item;
      });
    }

    return cart.concat([{ productId: product.id, variantId: variantId, quantity: 1 }]);
  }

  function setQuantity(cart, product, variantId, quantity) {
    validateCart(cart);

    var variant = findVariant(product, variantId);
    if (!Number.isSafeInteger(quantity) || quantity < 1 || quantity > variant.stock) {
      throw new RangeError("Choose a quantity within the available stock.");
    }

    var found = cart.some(function (item) {
      return item.productId === product.id && item.variantId === variantId;
    });
    if (!found) {
      throw new RangeError("That item is not in your bag.");
    }

    return cart.map(function (item) {
      return item.productId === product.id && item.variantId === variantId
        ? { productId: item.productId, variantId: item.variantId, quantity: quantity }
        : item;
    });
  }

  function removeItem(cart, productId, variantId) {
    validateCart(cart);
    return cart.filter(function (item) {
      return item.productId !== productId || item.variantId !== variantId;
    });
  }

  function getSubtotal(cart, products) {
    validateCart(cart);

    return cart.reduce(function (subtotal, item) {
      var product = products.find(function (candidate) {
        return candidate.id === item.productId;
      });
      if (!product || !Number.isSafeInteger(product.priceKes) || product.priceKes < 1) {
        throw new RangeError("A bag item has no valid catalogue price.");
      }

      return subtotal + product.priceKes * item.quantity;
    }, 0);
  }

  window.ReadyWearCart = Object.freeze({
    addItem: addItem,
    setQuantity: setQuantity,
    removeItem: removeItem,
    getSubtotal: getSubtotal
  });
})();
