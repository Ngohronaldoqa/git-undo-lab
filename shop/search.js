// Finds products whose name contains the word, ignoring capital letters.
function search(products, word) {
  return products.filter((p) => p.toLowerCase().includes(word.toLowerCase()));
}

module.exports = { search };
