// A practice user. Never keep real passwords in code.
const users = { ada: "practice-only" };

function canLogin(name, password) {
  return Object.hasOwn(users, name) && users[name] === password;
}

module.exports = { canLogin };
