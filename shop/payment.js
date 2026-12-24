const accepted = ["card", "mobile money"];

function canPay(method, amount) {
  return accepted.includes(method) && amount > 0;
}

module.exports = { canPay };
