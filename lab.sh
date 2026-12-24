#!/usr/bin/env bash
# Git Undo Lab
#   bash lab.sh break 1   create broken situation 1 (then 2, 3, 4)
#   bash lab.sh check 1   check your fix
#   bash lab.sh final     check everything (GitHub runs this one)

cd "$(dirname "$0")" || exit 1

TYPO="Add serach tset"
FIXED="Add search test"
BAD="Speed up discount calculation"
LOST="Add mobile money test"
GOOD_LINE="return amount - amount \* (percent / 100);"

ok()   { echo "PASS  $1"; }
no()   { echo "NOT YET  $1"; [ -n "$2" ] && echo "         Hint: $2"; FAILED=1; }
stop() { echo "STOP  $1"; exit 1; }
FAILED=0

# How many commits on this branch have exactly this message?
count() { git log --format=%s | grep -cxF -- "$1"; }
started1() { [ -f "$(git rev-parse --git-dir)/undo-lab-1" ]; }
clean() { [ -z "$(git status --porcelain)" ]; }

check1() {
  if clean && grep -q "right password" tests/login.test.js; then
    ok "1. The login tests are back and nothing is left over."
  else
    no "1. Your folder still has changes in it." "git status shows the file. git restore <file> brings it back."
  fi
}

check2() {
  if [ "$(count "$TYPO")" -gt 0 ]; then
    no "2. The misspelled message is still in the history." "git commit --amend -m \"$FIXED\""
  elif [ "$(count "$FIXED")" -ne 1 ]; then
    no "2. I can't find one commit named exactly: $FIXED" "Check spelling and capital letters with git log --oneline"
  elif [ ! -f tests/search.test.js ]; then
    no "2. The message is right, but tests/search.test.js is missing."
  else
    ok "2. The commit message is fixed."
  fi
}

check3() {
  if [ "$(count "$BAD")" -eq 0 ]; then
    no "3. The bad commit is not in the history." "It was already shared, so keep it and add an undo with git revert."
  elif [ "$(count "Revert \"$BAD\"")" -eq 0 ]; then
    no "3. There is no revert commit yet." "git log --oneline to find the id, then git revert --no-edit <id>"
  elif ! grep -q "$GOOD_LINE" shop/cart.js; then
    no "3. The discount in shop/cart.js is still wrong."
  else
    ok "3. The bad commit is safely reverted."
  fi
}

check4() {
  if [ "$(count "$LOST")" -eq 0 ] || [ ! -f tests/mobile-money.test.js ]; then
    no "4. The mobile money test is still lost." "git reflog shows where it was."
  else
    ok "4. The lost commit is back."
  fi
}

pushed() {
  if git rev-parse -q --verify '@{u}' >/dev/null && [ "$(git rev-list --count '@{u}..HEAD')" -eq 0 ]; then
    ok "   Your work is pushed to GitHub."
  else
    no "   Your fix is only on your computer." "git push"
  fi
}

ready() {
  git config user.name >/dev/null && git config user.email >/dev/null ||
    stop "Tell Git who you are first: git config --global user.name \"Your Name\" (and user.email)"
  [ "$(git branch --show-current)" = "main" ] || stop "Go to the main branch first: git switch main"
  clean || stop "You have unsaved changes. Look at git status, then commit or restore them first."
}

# Earlier situations must be fixed before the next one starts.
need() {
  FAILED=0
  for n in $(seq 1 "$1"); do "check$n" >/dev/null; done
  [ "$FAILED" -eq 0 ] || stop "Finish the earlier situation first. Run: bash lab.sh check $1"
}

break1() {
  ready
  touch "$(git rev-parse --git-dir)/undo-lab-1"
  printf 'oops, wrong window\n' > tests/login.test.js
  echo "Situation 1 is ready."
  echo "You typed in the wrong window and saved. The login tests are gone, and nothing is committed."
}

break2() {
  ready; need 1
  started1 || stop "Do situation 1 first. Run: bash lab.sh break 1"
  [ "$(count "$TYPO")" -eq 0 ] && [ "$(count "$FIXED")" -eq 0 ] || stop "Situation 2 was already started. Run: bash lab.sh check 2"
  cat > tests/search.test.js <<'T'
const test = require("node:test");
const assert = require("node:assert");
const { search } = require("../shop/search.js");

test("search ignores capital letters", () => {
  assert.deepStrictEqual(search(["Red Shoes", "Blue Hat"], "shoes"), ["Red Shoes"]);
});
T
  git add tests/search.test.js && git commit -q -m "$TYPO"
  echo "Situation 2 is ready."
  echo "You committed a new test, but the message has spelling mistakes. You have NOT pushed yet."
}

break3() {
  ready; need 2
  [ "$(count "$BAD")" -eq 0 ] || stop "Situation 3 was already started. Run: bash lab.sh check 3"
  sed "s|$GOOD_LINE|return amount - percent;|" shop/cart.js > cart.tmp && cat cart.tmp > shop/cart.js && rm cart.tmp
  git add shop/cart.js && git commit -q --author="Sam Teammate <sam@example.com>" -m "$BAD"
  echo "Situation 3 is ready."
  echo "Sam changed the discount code. Share it now with: git push"
  echo "Then open the Actions tab on GitHub and watch the tests."
}

break4() {
  ready; need 3
  [ "$(count "$LOST")" -eq 0 ] || stop "Situation 4 is already fixed. Run: bash lab.sh check 4"
  cat > tests/mobile-money.test.js <<'T'
const test = require("node:test");
const assert = require("node:assert");
const { canPay } = require("../shop/payment.js");

test("customer can pay with mobile money", () => {
  assert.strictEqual(canPay("mobile money", 5000), true);
});
T
  git add tests/mobile-money.test.js && git commit -q -m "$LOST" && git reset -q --hard HEAD~1
  echo "Situation 4 is ready."
  echo "You committed a mobile money test, then typed: git reset --hard HEAD~1"
  echo "The test is gone from your folder and from git log."
}

case "$1 $2" in
  "break "[1-4]) "break$2" ;;
  "check 1") started1 || stop "Start it first. Run: bash lab.sh break 1"; check1 ;;
  "check 2") check2 ;;
  "check 3"|"check 4") "check$2"; [ "$FAILED" -eq 0 ] && pushed ;;
  "final ") check1; check2; check3; check4
    [ "$FAILED" -eq 0 ] && echo && echo "WELL DONE. All 4 situations are fixed." ;;
  *) sed -n '2,5s/^# *//p' "$0"; exit 1 ;;
esac
exit "$FAILED"
