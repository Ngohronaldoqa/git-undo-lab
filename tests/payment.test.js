const test = require("node:test");
const assert = require("node:assert");
const { canPay } = require("../shop/payment.js");

test("customer can pay by card", () => {
  assert.strictEqual(canPay("card", 5000), true);
});

test("customer cannot pay zero", () => {
  assert.strictEqual(canPay("card", 0), false);
});
