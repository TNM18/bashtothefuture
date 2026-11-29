# Student Exercise: `maintenance_check.sh`

**Type:** Required classroom exercise for Lesson 05
**Submission path:** `03-exercises/session-01/maintenance_check.sh`
**Environment:** Develop on your personal workstation; retrieve and validate on the assigned RHEL-compatible Linux lab. Git Bash is suitable for initial practice.
**Safety:** Simulated checks only; no maintenance or system changes

## Real-world scenario

An operations team has a planned maintenance request. The script may report readiness only when the request is approved **and** the maintenance window is open. If either prerequisite is missing, it must report not ready. Your script reports the decision only; it must not perform the maintenance.

## Requirements

Create `maintenance_check.sh` at the exact path in your own authorized repository or assigned branch. It must:

1. Start with a Bash shebang and a short purpose comment.
2. Represent both fictional prerequisite states: approval and window availability.
3. Report ready only for the combination `approved` and `open`; the other three combinations must report not ready.
4. Use conditional statements with multiple decision paths.
5. Use a logical operator that enforces both required prerequisites and explain the choice.
6. Print clear messages for ready and not-ready outcomes.
7. Test and record all four approval/window combinations.
8. Perform no actual maintenance, service restart, account change, or configuration modification.
9. Pass `bash -n` and ShellCheck.

Choose the simulated variable names, values, messages, and branch structure yourself. Do not copy a complete solution from the lesson examples or Copilot.

## Create the destination directory

From your own authorized repository root, confirm the current directory with `pwd`. If necessary:

```bash
mkdir -p 03-exercises/session-01
```

`mkdir` creates directories; `-p` creates missing parent directories and tolerates an existing destination; the final argument is the repository-relative path. Create the script using your editor.

## Step-by-step guidance

1. Write down what each simulated prerequisite means.
2. Translate the policy into plain language: both approval and an open window are required.
3. Map all four possible state combinations to the required decision.
4. Choose a conditional structure that makes the policy easy to review.
5. Use `[[ ... ]]` for Bash conditional expressions and quote variable expansions.
6. Change only your exercise's simulated values to run every row in the test matrix below.
7. Run syntax checking and ShellCheck, then record the observed result for each case.

### Hints

- A condition should describe the policy in plain language before you translate it into operators. Here, “both prerequisites” means AND (`&&`), not OR (`||`).
- Do not use real services, accounts, or privileged commands.
- See the [conditional lesson](../README.md) for operator syntax and troubleshooting.

## Expected output

For the single ready combination, output should clearly indicate readiness for review, for example:

```text
Simulated request is ready for review.
```

For each of the other three combinations, output should clearly indicate that work is not ready, for example:

```text
Do not proceed; a prerequisite is missing.
```

Write your own messages and decision logic. The examples above show output intent, not a complete implementation.

## Validation instructions

From the repository root:

```bash
bash -n 03-exercises/session-01/maintenance_check.sh
shellcheck 03-exercises/session-01/maintenance_check.sh
bash 03-exercises/session-01/maintenance_check.sh
```

`bash -n` parses the script without running its commands. `shellcheck` analyzes the file. `bash PATH` starts Bash and reads the named script. Change only your simulated test values between runs; never add a real maintenance command. Run and record every row in this test table:

| Test | Simulated approval | Simulated window | Expected decision | Observed |
|---|---|---|---|---|
| 1 | approved | open | ready | |
| 2 | approved | closed | not ready | |
| 3 | denied | open | not ready | |
| 4 | denied | closed | not ready | |

The expected decisions follow the business rule, not a particular code structure. The exercise solution is yours to design.

## Troubleshooting

- **Unexpected branch:** Write down each current variable value and evaluate the approval and window tests separately before combining them.
- **Syntax error near `then` or `fi`:** Check the conditional structure and closing token; run `bash -n`.
- **`[[: command not found`:** Run the script with Bash; `[[ ]]` is Bash syntax.
- **Test returns a surprising result:** Confirm the exact strings and numeric types used. String comparison is case-sensitive unless logic explicitly handles variants.
- **Any of tests 2–4 reports ready:** Check whether the logic uses `||` where the policy requires `&&`, and verify that both simulated values are compared to the intended states.
- **A script changes the machine:** Stop execution and remove the state-changing command. This exercise must only report simulated decisions.

## Acceptance criteria

- [ ] File exists at `03-exercises/session-01/maintenance_check.sh`.
- [ ] Both approval and window states are represented.
- [ ] Readiness is reported only when approval is approved and the window is open.
- [ ] All four combinations in the test table were run and recorded.
- [ ] The chosen logical operator correctly matches the stated policy.
- [ ] Output clearly distinguishes ready and not-ready states.
- [ ] `bash -n` and ShellCheck pass.
- [ ] The script performs no real maintenance or system modification.
- [ ] The student can explain each condition, operator, and branch.

## Reflection questions

1. What did your positive case prove?
2. Which negative case was easiest to overlook?
3. Why should a script report readiness rather than perform maintenance in this exercise?
4. What does a successful condition say—and what does it not prove?

## Git submission instructions

Use the development path **personal workstation → personal GitHub fork → Linux lab**, consistent with [repository setup](../../../../00-getting-started/common/repository-setup.md), [Linux environment validation](../../../../00-getting-started/linux/environment-validation.md), and the [Lesson 04 Git checkpoint](../../04-variables-quoting-user-input/exercises/README.md). Work only in your personal fork. The branch name may vary; use the branch assigned for the exercise or the branch verified with `git branch --show-current`. Never push to the instructor's repository.

```bash
git branch --show-current
git remote -v
git status --short
git diff -- 03-exercises/session-01/maintenance_check.sh
```

Confirm the branch is your authorized student branch and `origin` has your GitHub username and personal-fork repository in both fetch and push URLs. `git remote -v` uses `-v` (“verbose”) to show both URLs. `git branch --show-current` prints the checked-out branch. `git status --short` gives a compact view of staged, modified, and untracked paths. Stop and ask the instructor if the branch or remote is unexpected, or if unrelated files are staged. An untracked file is not shown in `git diff`; review it in your editor before staging.

Stage only the exercise and inspect the staged snapshot:

```bash
git add -- 03-exercises/session-01/maintenance_check.sh
git diff --cached --name-only
git diff --cached --stat
git diff --cached --check
git diff --cached -- 03-exercises/session-01/maintenance_check.sh
git commit -m "Add maintenance check exercise"
git push -u origin STUDENT_BRANCH
```

- Replace `STUDENT_BRANCH` with the exact branch name printed by `git branch --show-current`; do not type the placeholder literally.
- `git status --short` lists a compact summary of changed files.
- `git diff -- PATH` reviews unstaged tracked changes; `--` separates options from the path. Review a new untracked file in your editor before staging.
- `git add -- PATH` stages only the named exercise; `--` ends option parsing so the following text is treated as a path.
- `git diff --cached --name-only` lists staged paths; confirm the exercise is the only one.
- `git diff --cached --stat` summarizes the staged change; `--cached` selects the index (staging area), and `--stat` summarizes files and line counts.
- `git diff --cached --check` checks staged changes for whitespace errors. `git diff --cached -- PATH` displays the staged exercise for final review.
- `git commit -m "..."` creates a local commit; `-m` supplies its message.
- `git push -u origin STUDENT_BRANCH` uploads the named branch to your personal-fork remote; `-u` sets its upstream tracking branch. Push only after verifying `origin` and the branch. Do not push directly to the instructor repository.

After the push succeeds, connect to the assigned Linux lab and move into your existing repository clone.

Replace `STUDENT_BRANCH` with the exact branch name verified on GitHub and printed by `git branch --show-current` on your workstation. On GitHub, open your personal fork and select the branch from its branch selector or branch list; confirm the name and latest exercise commit before connecting to Linux.

First, verify `origin` and inspect the local worktree, then fetch the remote updates:

```bash
git remote -v
git status --short
git diff --cached --stat
git fetch origin
```

`git fetch origin` downloads updates from the remote named `origin` and updates remote-tracking references. It does not update the checked-out local branch. Confirm `origin` points to your personal fork. Stop if `git status --short` shows local changes or staged work; `git diff --cached --stat` should be empty.

Choose **one** branch-switching case; do not execute both commands.

**If the student branch does not exist locally:**

```bash
git switch --track origin/STUDENT_BRANCH
```

`git switch` changes the checked-out branch. `--track` creates a local branch based on `origin/STUDENT_BRANCH` and configures it to track that remote branch.

**If the student branch already exists locally:**

```bash
git switch STUDENT_BRANCH
```

Here, `git switch` checks out the existing local branch named `STUDENT_BRANCH`.

In either case, verify the current branch and confirm the working directory is clean:

```bash
git branch --show-current
git status --short
```

The branch output must match `STUDENT_BRANCH`, and `git status --short` must show no changes. Stop if either check fails. Then update the local branch and verify its latest commit before testing:

```bash
git pull --ff-only origin STUDENT_BRANCH
git log -1 --oneline
bash -n 03-exercises/session-01/maintenance_check.sh
shellcheck 03-exercises/session-01/maintenance_check.sh
bash 03-exercises/session-01/maintenance_check.sh
```

`git pull --ff-only origin STUDENT_BRANCH` retrieves the named branch from `origin` and updates the checked-out branch only when Git can fast-forward it. `--ff-only` prevents an automatic merge commit if local and remote histories have diverged. `git log -1 --oneline` shows the latest commit in a compact one-line format; confirm it is the exercise commit you pushed. The remaining commands run Bash syntax checking, ShellCheck, and the exercise; set each simulated pair and verify all four outcomes. A successful push does not prove the script passed Linux tests. If the branch or remote does not match, stop and ask for help; do not force-push or discard lab changes.

## Copilot learning prompts

1. “Give me fictional states and ask me to predict each branch before revealing the result.”
2. “Check whether my logical operator matches the phrase ‘both prerequisites must pass.’”
3. “Explain the difference between `[ ... ]` and `[[ ... ]]` using a simple string example.”
4. “Suggest additional positive and negative tests without writing the exercise logic.”
5. “Review my script for accidental state-changing commands and explain each concern.”

## Git checkpoint and `poofuser.sh` connection

Stage only `maintenance_check.sh` after reviewing the staged diff. Conditional logic will later support `poofuser.sh` decisions, but the capstone will require much more than branching: account validation, archive verification, privilege checks, and safe error handling are taught later.
