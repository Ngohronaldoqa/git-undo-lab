// Adds up the prices in the cart.
function total(prices) {
  return prices.reduce((sum, price) => sum + price, 0);
}

// Takes a percentage off the total. Example: 200 with 10% off is 180.
function applyDiscount(amount, percent) {
  return amount - amount * (percent / 100);
}

module.exports = { total, applyDiscount };
