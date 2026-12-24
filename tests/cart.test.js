const test = require("node:test");
const assert = require("node:assert");
const { total, applyDiscount } = require("../shop/cart.js");

test("cart adds up the prices", () => {
  assert.strictEqual(total([50, 150]), 200);
});

test("10% off 200 is 180", () => {
  assert.strictEqual(applyDiscount(200, 10), 180);
});
