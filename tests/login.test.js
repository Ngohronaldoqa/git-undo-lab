const test = require("node:test");
const assert = require("node:assert");
const { canLogin } = require("../shop/login.js");

test("user can log in with the right password", () => {
  assert.strictEqual(canLogin("ada", "practice-only"), true);
});

test("user cannot log in with a wrong password", () => {
  assert.strictEqual(canLogin("ada", "wrong"), false);
});
