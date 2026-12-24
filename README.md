# Git Undo Lab

You will break a small online shop project in four ways, then fix it.
Everything here is practice, so you can't harm anything real.

**You need:** Git, a GitHub account, and a terminal. On Windows, use **Git Bash**.

## Before every fix, ask one question

**Where is the mistake?**

| Where is it? | What to use |
|---|---|
| 1. Saved in a file, not committed | `git restore <file>` |
| 2. In my last commit, not pushed | `git commit --amend` |
| 3. Already pushed, others may have it | `git revert <id>` |
| 4. A commit has disappeared | `git reflog` |

## Get your own copy

1. On this page, click **Use this template**, then **Create a new repository**.
2. Make it **Public** and create it.
3. Copy it to your computer. Change `YOUR-NAME` to your GitHub username:

```bash
git clone https://github.com/YOUR-NAME/git-undo-lab.git
cd git-undo-lab
```

**Why your own copy?** You are going to break it, and you need permission to push.

Do the four situations in order.

---

## Situation 1: I damaged a file

```bash
bash lab.sh break 1
```

You typed in the wrong window and saved. The login tests are gone.

| Do this | Why |
|---|---|
| `git status` | Find out **which** file changed. Look before you touch. |
| `git diff` | See **what** changed. Red lines were removed, green lines were added. |
| `git restore tests/login.test.js` | Bring back the last committed version. |
| `git status` | Prove it worked. It should say `working tree clean`. |

> **Careful:** `git restore` throws away your uncommitted changes to that file, and Git can't bring them back. That's why we look at `git diff` first.

```bash
bash lab.sh check 1
```

## Situation 2: My commit message is wrong

```bash
bash lab.sh break 2
```

You committed a new test, but the message is misspelled. You have **not** pushed.

| Do this | Why |
|---|---|
| `git log --oneline -3` | Read the message and note the id at the start of the line. |
| `git status` | It says `ahead of 'origin/main' by 1 commit`, so nobody else has it yet. |
| `git commit --amend -m "Add search test"` | Replace the last commit with a corrected one. |
| `git log --oneline -3` | The message is fixed, **and the id is different**. |

> **Why does the id matter?** Amend makes a *new* commit. If a teammate already had the old one, your histories would no longer match. So amend only before you push.

```bash
bash lab.sh check 2
```

## Situation 3: A bad commit is already on GitHub

```bash
bash lab.sh break 3
git push
```

Your teammate Sam changed the discount code. Open the **Actions** tab on GitHub. The **Shop tests** run turns red.

| Do this | Why |
|---|---|
| Open the red run and read the error | The test tells you what broke: it expected 180 and got 190. |
| `git log --oneline -3` | Find the id of the commit that changed the discount. |
| `git show <id>` | Confirm it's really the guilty one before you undo it. |
| `git revert --no-edit <id>` | Add a **new** commit that does the opposite. |
| `git push` | Share the fix. Watch Actions turn green. |

Type the real id in place of `<id>`, without the `< >`.

> **Why not delete the bad commit?** It's already shared. Deleting it changes history under your teammates. A revert keeps an honest record: what broke, and how it was fixed.

```bash
bash lab.sh check 3
```

## Situation 4: My commit has disappeared

```bash
bash lab.sh break 4
```

You committed a mobile money test, then typed one wrong command. It's gone.

| Do this | Why |
|---|---|
| `ls tests` | Confirm it's missing. There is no `mobile-money.test.js`. |
| `git log --oneline -3` | The normal history doesn't show it either. Don't panic. |
| `git reflog -5` | Git's diary of where you have been. Find `commit: Add mobile money test` and copy its id. |
| `git status` | Make sure it's clean, because the next command deletes uncommitted changes. |
| `git reset --hard <id>` | Go back to that commit. |
| `ls tests` | The mobile money test is back. |
| `git push` | Keep a safe copy on GitHub. |

> **Good to know:** the reflog lives only on your computer, and Git cleans out old entries after some weeks. It can only find work you **committed**.

```bash
bash lab.sh check 4
```

---

## Final check

1. On GitHub, open **Actions**.
2. Choose **Final check**, then **Run workflow**.
3. A green tick means you passed. Send your instructor the link to that run.

If it's red, open it and read the line that says `NOT YET`. It tells you what's left.

## Explain it in your own words

Send these answers with your link:

1. Why did we use `revert` in situation 3 and not `reset`?
2. Which of the four mistakes could have lost your work for good? Why?
3. The bad discount code gives the **right** answer for 10% off 100. What does that teach you about choosing test data?

## Stuck?

| You see | Do this |
|---|---|
| `STOP  You have unsaved changes` | Run `git status`, then restore or commit the file. |
| `STOP  Tell Git who you are first` | Set your name and email with the command it shows. |
| A strange editor opened | Press `Esc`, type `:q!`, press `Enter`. Then use the command exactly as written here. |
| The list won't close after `git log` | Press `q`. |
| Everything is confused | Make a fresh copy from the template and start again. That's fine. |
