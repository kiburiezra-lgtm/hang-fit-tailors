(function () {
  "use strict";

  var whatsappNumber = "254114135494";
  var storageKey = "the-tailor-karen-ready-to-wear-cart";
  var products = window.READY_TO_WEAR_PRODUCTS;
  var cartApi = window.ReadyWearCart;
  var productGrid = document.getElementById("product-grid");
  var productCount = document.getElementById("product-count");
  var filterList = document.getElementById("shop-filters");
  var shopStatus = document.getElementById("shop-status");
  var cartItems = document.getElementById("cart-items");
  var cartEmpty = document.getElementById("cart-empty");
  var cartCount = document.getElementById("cart-count");
  var cartSubtotal = document.getElementById("cart-subtotal");
  var orderLink = document.getElementById("whatsapp-order-link");
  var cart = [];
  var storageAvailable = true;
  var activeCategory = "All";

  function setStatus(message) {
    shopStatus.textContent = message;
  }

  function validateProducts(catalogue) {
    if (!Array.isArray(catalogue)) {
      throw new TypeError("The product catalogue must be a list.");
    }

    var ids = new Set();
    catalogue.forEach(function (product) {
      var validProduct = product &&
        typeof product.id === "string" &&
        product.id.length > 0 &&
        !ids.has(product.id) &&
        typeof product.category === "string" &&
        product.category.trim().length > 0 &&
        typeof product.name === "string" &&
        product.name.trim().length > 0 &&
        typeof product.description === "string" &&
        typeof product.image === "string" &&
        product.image.indexOf("./assets/images/") === 0 &&
        product.image.indexOf("..") === -1 &&
        typeof product.imageAlt === "string" &&
        product.imageAlt.trim().length > 0 &&
        Number.isSafeInteger(product.priceKes) &&
        product.priceKes > 0 &&
        Array.isArray(product.variants) &&
        product.variants.length > 0;

      if (!validProduct) {
        throw new TypeError("A product has missing or invalid owner-approved details.");
      }
      ids.add(product.id);

      var variantIds = new Set();
      product.variants.forEach(function (variant) {
        if (!variant ||
          typeof variant.id !== "string" ||
          variant.id.length === 0 ||
          variantIds.has(variant.id) ||
          typeof variant.label !== "string" ||
          variant.label.trim().length === 0 ||
          !Number.isSafeInteger(variant.stock) ||
          variant.stock < 0) {
          throw new TypeError("A product option has missing or invalid availability details.");
        }
        variantIds.add(variant.id);
      });
    });
  }

  function createElement(tagName, className, text) {
    var element = document.createElement(tagName);
    if (className) {
      element.className = className;
    }
    if (typeof text === "string") {
      element.textContent = text;
    }
    return element;
  }

  function getVariant(product, variantId) {
    return product.variants.find(function (variant) {
      return variant.id === variantId;
    });
  }

  function formatPrice(amount) {
    return new Intl.NumberFormat("en-KE", {
      style: "currency",
      currency: "KES",
      maximumFractionDigits: 0
    }).format(amount);
  }

  function renderEmptyCatalogue(message) {
    productGrid.replaceChildren();
    var empty = createElement("div", "shop-empty-state");
    empty.appendChild(createElement("p", "eyebrow", "A new collection is on its way"));
    empty.appendChild(createElement("h3", "", message));
    empty.appendChild(createElement(
      "p",
      "",
      "We are preparing the approved product photos, prices, sizes, and availability before listing pieces for sale."
    ));
    var inquiry = createElement("a", "shop-empty-link", "Ask us about ready-to-wear");
    inquiry.href = "https://wa.me/" + whatsappNumber + "?text=" +
      encodeURIComponent("Hello, I am interested in ready-to-wear pieces from The Tailor Karen. What is currently available?");
    inquiry.target = "_blank";
    inquiry.rel = "noopener noreferrer";
    empty.appendChild(inquiry);
    productGrid.appendChild(empty);
  }

  function renderProduct(product, index) {
    var card = createElement("article", "shop-product-card");
    var imageFrame = createElement("div", "shop-product-image-frame");
    var image = createElement("img", "shop-product-image");
    image.src = product.image;
    image.alt = product.imageAlt;
    image.loading = "lazy";
    image.decoding = "async";
    imageFrame.appendChild(image);
    imageFrame.appendChild(createElement("span", "shop-product-category", product.category));

    var body = createElement("div", "shop-product-body");
    body.appendChild(createElement("p", "shop-product-index", "Piece " + String(index + 1).padStart(2, "0")));
    body.appendChild(createElement("h3", "", product.name));
    body.appendChild(createElement("p", "shop-product-description", product.description));
    body.appendChild(createElement("p", "shop-product-price", formatPrice(product.priceKes)));

    var variantLabel = createElement("label", "shop-variant-label", "Size or option");
    var select = createElement("select", "shop-variant-select");
    select.name = "variant-" + product.id;
    product.variants.forEach(function (variant) {
      var option = createElement("option", "", variant.label);
      option.value = variant.id;
      option.disabled = variant.stock < 1;
      if (variant.stock < 1) {
        option.textContent += " — sold out";
      }
      select.appendChild(option);
    });
    variantLabel.appendChild(select);
    body.appendChild(variantLabel);

    var addButton = createElement("button", "button shop-add-button", "Add to bag");
    addButton.type = "button";
    addButton.disabled = product.variants.every(function (variant) {
      return variant.stock < 1;
    });
    addButton.addEventListener("click", function () {
      try {
        var variant = getVariant(product, select.value);
        cart = cartApi.addItem(cart, product, variant.id);
        saveCart();
        renderCart();
        setStatus(product.name + " added to your bag.");
      } catch (error) {
        setStatus(error.message);
      }
    });
    body.appendChild(addButton);
    card.appendChild(imageFrame);
    card.appendChild(body);
    return card;
  }

  function renderFilterButton(category) {
    var button = createElement("button", "shop-filter-button", category);
    button.type = "button";
    button.setAttribute("aria-pressed", String(activeCategory === category));
    if (activeCategory === category) {
      button.classList.add("is-active");
    }
    button.addEventListener("click", function () {
      activeCategory = category;
      renderFilters();
      renderFilteredProducts();
      var shownProducts = activeCategory === "All"
        ? products.length
        : products.filter(function (product) {
          return product.category === activeCategory;
        }).length;
      setStatus("Showing " + shownProducts + (shownProducts === 1 ? " piece" : " pieces") +
        (activeCategory === "All" ? " in all categories." : " in " + activeCategory + "."));
    });
    filterList.appendChild(button);
  }

  function renderFilters() {
    var categories = Array.from(new Set(products.map(function (product) {
      return product.category;
    }))).sort(function (first, second) {
      return first.localeCompare(second);
    });

    filterList.replaceChildren();
    filterList.hidden = categories.length < 2;
    if (filterList.hidden) {
      return;
    }

    renderFilterButton("All");
    categories.forEach(renderFilterButton);
  }

  function renderFilteredProducts() {
    productGrid.replaceChildren();
    var visibleProducts = activeCategory === "All"
      ? products
      : products.filter(function (product) {
        return product.category === activeCategory;
      });

    visibleProducts.forEach(function (product, index) {
      productGrid.appendChild(renderProduct(product, index));
    });
  }

  function restoreCart() {
    var stored;
    try {
      stored = window.sessionStorage.getItem(storageKey);
    } catch (error) {
      storageAvailable = false;
      setStatus("Your bag is available for this visit, but this browser cannot save it for the session.");
      return [];
    }

    if (!stored) {
      return [];
    }

    var savedItems;
    try {
      savedItems = JSON.parse(stored);
    } catch (error) {
      try {
        window.sessionStorage.removeItem(storageKey);
      } catch (removeError) {
        storageAvailable = false;
      }
      setStatus("We could not restore your previous bag. Please add your items again.");
      return [];
    }

    if (!Array.isArray(savedItems)) {
      setStatus("We could not restore your previous bag. Please add your items again.");
      return [];
    }

    var restoredItems = [];
    var changed = false;
    savedItems.forEach(function (item) {
      if (!item ||
        typeof item.productId !== "string" ||
        typeof item.variantId !== "string" ||
        !Number.isSafeInteger(item.quantity) ||
        item.quantity < 1) {
        changed = true;
        return;
      }
      var product = products.find(function (candidate) {
        return candidate.id === item.productId;
      });
      var variant = product && getVariant(product, item.variantId);
      if (!variant || variant.stock < 1) {
        changed = true;
        return;
      }

      var existing = restoredItems.find(function (savedItem) {
        return savedItem.productId === item.productId && savedItem.variantId === item.variantId;
      });
      var combinedQuantity = (existing ? existing.quantity : 0) + item.quantity;
      if (combinedQuantity > variant.stock) {
        combinedQuantity = variant.stock;
        changed = true;
      }
      if (existing) {
        existing.quantity = combinedQuantity;
      } else {
        restoredItems.push({
          productId: item.productId,
          variantId: item.variantId,
          quantity: combinedQuantity
        });
      }
    });

    if (changed) {
      setStatus("Some items in your previous bag could not be restored because they are no longer available. Please review your bag.");
    }
    return restoredItems;
  }

  function saveCart() {
    if (!storageAvailable) {
      return;
    }
    try {
      window.sessionStorage.setItem(storageKey, JSON.stringify(cart));
    } catch (error) {
      storageAvailable = false;
      setStatus("Your bag works for this visit, but this browser could not save it for the session.");
    }
  }

  function renderCartItem(item) {
    var product = products.find(function (candidate) {
      return candidate.id === item.productId;
    });
    var variant = product && getVariant(product, item.variantId);
    if (!product || !variant) {
      return null;
    }

    var row = createElement("li", "shop-cart-item");
    var details = createElement("div", "shop-cart-item-details");
    details.appendChild(createElement("strong", "", product.name));
    details.appendChild(createElement("span", "", variant.label));
    details.appendChild(createElement("span", "shop-cart-item-price",
      formatPrice(product.priceKes) + " each"));

    var controls = createElement("div", "shop-quantity-controls");
    controls.setAttribute("role", "group");
    controls.setAttribute("aria-label", "Quantity for " + product.name + ", " + variant.label);
    var decrease = createElement("button", "shop-quantity-button", "−");
    decrease.type = "button";
    decrease.setAttribute("aria-label", "Decrease quantity of " + product.name + ", " + variant.label);
    decrease.disabled = item.quantity <= 1;
    decrease.addEventListener("click", function () {
      cart = cartApi.setQuantity(cart, product, variant.id, item.quantity - 1);
      saveCart();
      renderCart();
    });

    var quantity = createElement("span", "shop-quantity", String(item.quantity));
    quantity.setAttribute("aria-live", "polite");
    var increase = createElement("button", "shop-quantity-button", "+");
    increase.type = "button";
    increase.setAttribute("aria-label", "Increase quantity of " + product.name + ", " + variant.label);
    increase.disabled = item.quantity >= variant.stock;
    increase.addEventListener("click", function () {
      try {
        cart = cartApi.setQuantity(cart, product, variant.id, item.quantity + 1);
        saveCart();
        renderCart();
      } catch (error) {
        setStatus(error.message);
      }
    });

    var remove = createElement("button", "shop-remove-button", "Remove");
    remove.type = "button";
    remove.setAttribute("aria-label", "Remove " + product.name + ", " + variant.label + ", from your bag");
    remove.addEventListener("click", function () {
      cart = cartApi.removeItem(cart, product.id, variant.id);
      saveCart();
      renderCart();
      setStatus(product.name + " removed from your bag.");
    });

    controls.appendChild(decrease);
    controls.appendChild(quantity);
    controls.appendChild(increase);
    row.appendChild(details);
    row.appendChild(controls);
    row.appendChild(remove);
    return row;
  }

  function buildOrderMessage() {
    var lines = cart.map(function (item) {
      var product = products.find(function (candidate) {
        return candidate.id === item.productId;
      });
      var variant = getVariant(product, item.variantId);
      return "- " + product.name + " (" + variant.label + ") × " + item.quantity +
        " — " + formatPrice(product.priceKes * item.quantity);
    });

    return [
      "Hello, I would like to request these ready-to-wear items from The Tailor Karen:",
      "",
      lines.join("\n"),
      "",
      "Estimated subtotal: " + formatPrice(cartApi.getSubtotal(cart, products)),
      "",
      "Please confirm availability, delivery or collection details, and payment instructions. I understand this request does not reserve stock and no payment has been made."
    ].join("\n");
  }

  function renderCart() {
    cartItems.replaceChildren();
    var quantityTotal = cart.reduce(function (total, item) {
      return total + item.quantity;
    }, 0);

    cart.forEach(function (item) {
      var row = renderCartItem(item);
      if (row) {
        cartItems.appendChild(row);
      }
    });

    cartEmpty.hidden = cart.length > 0;
    cartCount.textContent = "(" + quantityTotal + ")";
    cartSubtotal.textContent = formatPrice(cartApi.getSubtotal(cart, products));
    orderLink.hidden = cart.length === 0;
    if (cart.length > 0) {
      orderLink.href = "https://wa.me/" + whatsappNumber + "?text=" +
        encodeURIComponent(buildOrderMessage());
    } else {
      orderLink.removeAttribute("href");
    }
  }

  function renderCatalogue() {
    productGrid.replaceChildren();
    if (products.length === 0) {
      productCount.textContent = "Collection coming soon";
      filterList.hidden = true;
      renderEmptyCatalogue("We are getting the collection ready.");
      return;
    }

    productCount.textContent = products.length + (products.length === 1 ? " piece" : " pieces");
    renderFilters();
    renderFilteredProducts();
  }

  try {
    validateProducts(products);
  } catch (error) {
    productCount.textContent = "Catalogue unavailable";
    renderEmptyCatalogue("We are unable to display the collection right now.");
    setStatus(error.message);
    orderLink.hidden = true;
    return;
  }

  cart = restoreCart();
  saveCart();
  renderCatalogue();
  renderCart();
})();
