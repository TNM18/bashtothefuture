# Lesson 06: String Test Operators

**Session:** 1 — Bash and Git Fundamentals
**Required classroom exercise:** Create [`account_input_validator.sh`](exercises/README.md)
**Required live classroom demonstrations:** 15 minutes total. Additional demonstrations are independent practice.
**Environment:** Bash on the assigned RHEL-compatible Linux lab; Git Bash is suitable for initial practice. On Windows, use Git Bash for Bash syntax; PowerShell is a different shell.

## 1. Introduction

String tests let a Bash script check whether a value is empty, present, equal to an expected value, or different from an expected value. Administrators use these checks to catch missing input and recognize known configuration values before a script reports what it would do. This lesson uses fictional onboarding and backup-configuration values in read-only examples; it does not create, change, or remove accounts, backups, or configuration.

## 2. Learning objectives

By the end of this lesson, you can:

- Explain what `-z`, `-n`, `=`, `==`, and `!=` test.
- Distinguish an unset variable, an empty string, and a string containing only whitespace.
- Explain that `-n` means only “has one or more characters,” not “is valid.”
- Use exact, case-sensitive string comparisons and intentional Bash pattern matching.
- Quote variable expansions in `test`, `[ ]`, and `[[ ]]`.
- Explain which string-test forms are portable and which are Bash-specific.
- Test positive and negative outcomes using fictional administrative input.

## 3. Why this matters to a Linux System Administrator

Administrative scripts receive usernames, department names, account states, and configuration values. If an input is missing or unexpected, a script should detect that condition before it acts. String tests are a small but important part of input validation: a nonempty string can still be malformed, misspelled, unauthorized, or outside policy.

Testing strings does not validate account existence, permissions, or whether an operation will succeed. Later lessons introduce numeric and file tests; account lookup and safe account operations are taught later in the curriculum.

## 4. Real-world scenario

An infrastructure team receives employee onboarding requests and maintains backup configuration. Administrators need to detect missing usernames and departments, compare requested account status against policy, and check that backup setting strings are present and recognized. The lesson examples use separate fictional policies: the backup configuration example accepts `full` or `incremental`; the student account exercise accepts `active` or `pending`. No example runs a backup or invokes account-management commands.

## 5. Detailed technical explanation

### String length tests: `-z` and `-n`

In a test expression, `-z STRING` succeeds when `STRING` has zero characters. `-n STRING` succeeds when it has one or more characters. Quotes keep an expansion together as one string:

```bash
[[ -z "$requested_username" ]]
[[ -n "$requested_username" ]]
```

`-n` does **not** establish that the value is valid. For example, `?`, `bad name`, or a string of spaces all have nonzero length. A separate policy check is needed to determine which values are acceptable.

A string containing spaces is not an empty string. `'   '` contains three space characters, so `-z` is false and `-n` is true. If whitespace-only values must be rejected, that needs a deliberate validation rule; do not assume `-z` trims whitespace.

### Empty strings and unset variables

An **empty** variable exists and contains zero characters, for example `department=''`. An **unset** variable has no assigned value. Without strict unset-variable checking, an unset variable expansion usually produces an empty value. The Bash `set -u` option (also spelled `set -o nounset`) changes this behavior: expanding an unset variable generally causes a nonzero error and can stop the script. Administrators use it to catch misspelled or forgotten variable names early, but scripts must then handle optional/unset values deliberately.

The parameter expansion `${NAME-}` is POSIX-compatible. It expands to the value of `NAME` if it is set, and to an empty string if it is unset; it does not change `NAME`. A set-but-empty variable remains empty, so this expansion safely handles unset state but does not by itself distinguish unset from empty. In Bash, `[[ -v NAME ]]` tests whether `NAME` is set even when it contains an empty string. This `-v` test requires Bash 4.2 or later; it is not a POSIX `test` operator. You can combine `-v` with `-z` to distinguish unset from set-but-empty.

### Equality and inequality: `=`, `==`, and `!=`

- `=` checks whether two strings are equal. It is the portable string-equality operator for `test` and `[ ]`.
- `==` also checks string equality in Bash `[[ ]]`. Bash accepts it in `test` and `[ ]` too, but that spelling is not portable across all `test` implementations.
- `!=` succeeds when the two strings differ. In Bash `[[ ]]`, if its right operand is an unquoted pattern, it succeeds when the left string does **not** match that pattern. In `test` and `[ ]`, it checks literal inequality.

String comparisons in Bash are case-sensitive by default: `Active` is not equal to `active`. Leading/trailing spaces and other characters also matter. Bash's `nocasematch` shell option can affect `[[ ]]` pattern comparisons; this lesson assumes the normal default, where case matters.

Inside Bash `[[ ... ]]`, both `=` and `==` perform string matching. If the right-hand operand is unquoted, it is interpreted as a shell pattern. For example, `[[ "$file_name" = *.conf ]]` and `[[ "$file_name" == *.conf ]]` both match a value ending in `.conf`. Similarly, `[[ "$file_name" != *.conf ]]` is true when the value does not match that pattern. Quote the right operand, such as `[[ "$value" == "$expected" ]]`, when you want literal equality; quote it for `!=` too when you mean literal inequality. In `test` and `[ ]`, `=` and `!=` compare literal strings and do not provide `[[ ]]` pattern matching.

### The three conditional forms

`test EXPRESSION` and `[ EXPRESSION ]` are command forms: in the bracket spelling, `[` is the command and `]` is a required final argument. Spaces around each token are required. These forms are POSIX-compatible when used with portable operators and syntax. Use `=` rather than `==` for portable equality.

`[[ EXPRESSION ]]` is a Bash conditional compound command. It avoids ordinary word splitting and filename expansion on its operands and supports `&&`, `||`, parentheses for grouping, and pattern matching inside the expression. `[[ ]]` is not POSIX shell syntax. For Bash workshop scripts, prefer it for clarity; use `test` or `[ ]` when portability to POSIX shells is required.

Always quote variable expansions in `test` and `[ ]`, for example `[ -n "$username" ]`. An unquoted empty value can change the number of arguments to the test command; values containing spaces can split into multiple arguments, and wildcard characters can expand to filenames. `[[ ]]` suppresses those ordinary expansions, but quoting variable values remains clear and avoids unintended pattern behavior on the right operand.

### String policies in this lesson

The examples intentionally demonstrate different policies, not one universal account or configuration standard. Examples 1–2 test only whether a username is empty or nonempty. Examples 3 and 6 require an exact `staging` value and exact lowercase status respectively. Example 4 compares against one expected status only; it is not a full allow-list. Example 5 demonstrates variable state and length, not whether whitespace-only input should be accepted. Example 7 models a filename shape using a pattern. Example 8 uses fictional backup settings and accepts either `full` or `incremental` modes only when destination and label are also nonempty. The student exercise has its own explicit policy: statuses `active` and `pending` are accepted; all other values are unexpected.

## 6. Syntax breakdown

```bash
requested_username='mrivera'

if [[ -n "$requested_username" && "$requested_username" != 'root' ]]; then
    printf '%s\n' 'A nonempty username was supplied for review.'
else
    printf '%s\n' 'A username is missing or not allowed by this example.'
fi
```

- `requested_username='mrivera'` assigns a fictional value; assignment has no spaces around `=`.
- `if` tests the status returned by the expression.
- `[[ ... ]]` begins and ends a Bash conditional expression.
- `-n "$requested_username"` succeeds if the quoted value has nonzero length.
- `&&` requires both conditions to succeed.
- `!= 'root'` succeeds when the value is not exactly the literal `root`.
- `then` begins the successful branch; `else` begins the fallback branch; `fi` closes the structure.
- `printf '%s\n'` prints one message followed by a newline.

The default value meets both tests, so the first message prints. An empty value fails `-n`; the literal value `root` fails `!=`; either selects `else`. This example illustrates string tests only. It is not a complete username validator or authorization check.

## 7. Command, operator, and special syntax explanations

| Syntax | Definition and practical effect |
|---|---|
| `-z STRING` | Succeeds if `STRING` has zero characters. Use it to detect a missing/empty required input. |
| `-n STRING` | Succeeds if `STRING` has one or more characters. It does not prove validity or reject whitespace-only text. |
| `STRING1 = STRING2` | Literal equality in `test` and `[ ]`, and equality in `[[ ]]` when the right operand is quoted. Use `=` for portable equality in `test` and `[ ]`; an unquoted right operand in `[[ ]]` is a pattern. |
| `STRING1 == STRING2` | In Bash `[[ ]]`, string equality; same pattern behavior as `=` when the right operand is unquoted. Quote the right side for literal equality. In `[ ]`/`test`, Bash accepts `==` but portable code should use `=`. |
| `STRING1 != STRING2` | Succeeds when strings differ; in `[[ ]]` an unquoted right-hand pattern means “does not match this pattern.” It does not establish that the left value is valid. |
| `[[ -v NAME ]]` | Bash 4.2 or later test that succeeds if variable `NAME` is set, even if empty. `NAME` is written literally, without `$`. |
| `${NAME-}` | POSIX-compatible parameter expansion: use `NAME`'s value if set; otherwise substitute an empty string. Braces delimit the name and `-` supplies the unset default. |
| `set -u` / `set -o nounset` | Enables unset-variable checking in Bash; an unset expansion generally reports an error instead of silently expanding empty. |
| `( expression )` | Groups expressions inside Bash `[[ ]]` so AND/OR logic is evaluated as one unit. Parentheses here group tests; they do not launch a subshell. |
| `test EXPRESSION` | POSIX-style test command; returns status zero when the expression is true. |
| `[ EXPRESSION ]` | Alternate spelling of `test`; `[` and `]` are command tokens and need spaces around the expression. |
| `[[ EXPRESSION ]]` | Bash conditional compound command; supports safer word handling and Bash pattern matching. |
| `"$NAME"` | Quoted variable expansion; preserves the value as one string and prevents ordinary splitting and filename expansion. |

Use the portable `test`/`[ ]` forms only with portable syntax. Bash-specific `[[ ]]` and its `-v` operator should not be assumed to work in `/bin/sh`; `${NAME-}` is POSIX-compatible parameter expansion and can be used to safely substitute an empty string for an unset variable in portable shell scripts. `set -u` is supported by POSIX shells as well as Bash, though exact diagnostic wording may differ.

## 8. Practical examples

Each linked file is complete and runnable. From the repository root, replace `PATH` with the example path and run `bash PATH`. Run syntax validation with `bash -n PATH` (`-n` parses without executing the script), then run `shellcheck PATH` for static analysis. Examples use fictional values or inspect harmless existing values; no example changes accounts or configuration. To try alternatives, change only the sample assignments in a local practice copy.

### Example 1: detect an empty onboarding username with `-z`

- **Definition and syntax:** `[[ -z "$value" ]]` succeeds when the expanded string has zero characters. `[[` and `]]` delimit Bash's condition; `-z` is the operator; quotes preserve the value.
- **Scenario and complete runnable example:** [01-empty-username.sh](examples/01-empty-username.sh) models an onboarding request with a blank username.
- **Variables:** `requested_username` is the fictional input.
- **Expected output:** `Username is required for the onboarding request.`
- **Positive/negative tests:** Empty string selects the message. Change the value to `jrivera`; the `else` message reports that some value was supplied.
- **Common mistake:** Assuming `-z` trims whitespace. A value of spaces is not zero length.
- **Troubleshooting:** Print the value with visible delimiters (for example `printf '<%s>\n' "$requested_username"`) in a local test copy. If the `else` branch appears, verify that the variable really is empty rather than spaces.

### Example 2: check a populated username with `-n`

- **Definition and syntax:** `[ -n "$value" ]` uses single brackets (the `test` command form) and succeeds when the value has nonzero length. `[` and `]` are separate command tokens with required spaces; the variable is quoted.
- **Scenario and complete runnable example:** [02-populated-username.sh](examples/02-populated-username.sh) checks whether an account request supplied a username.
- **Variables:** `requested_username` contains the fictional username.
- **Expected output:** `A username value was supplied for review.`
- **Positive/negative tests:** `jrivera` selects the nonempty branch; change it to `''` to select the missing-input branch.
- **Common mistake:** Treating a nonempty value as a valid username. `-n` does not validate characters, policy, account existence, or authorization.
- **Troubleshooting:** If a whitespace-only value passes `-n`, that is expected: the spaces are characters. Create a separate whitespace rule if the application requires it.

### Example 3: compare an environment using portable `=`

- **Definition and syntax:** `test "$left" = "$right"` succeeds for literal equality. `test` is the command, quoted expansions are operands, and `=` is the portable equality operator.
- **Scenario and complete runnable example:** [03-environment-equality.sh](examples/03-environment-equality.sh) selects a message for a fictional deployment environment.
- **Variables:** `deployment_environment` stores the sample environment; `staging` is the expected literal.
- **Expected output:** `Staging environment selected.`
- **Positive/negative tests:** `staging` matches; change to `production` to select the fallback.
- **Common mistake:** Using Bash `==` when a script claims POSIX `test` portability, or assuming pattern matching occurs in `test`.
- **Troubleshooting:** Check capitalization and spaces; `test` equality is exact and case-sensitive.

### Example 4: detect an unexpected account status with `!=`

- **Definition and syntax:** `[[ "$actual" != "$expected" ]]` succeeds if the strings differ.
- **Scenario and complete runnable example:** [04-unexpected-account-status.sh](examples/04-unexpected-account-status.sh) reports an unexpected fictional requested account status.
- **Variables:** `requested_status` is supplied state; `expected_status` is the allowed state for this demonstration.
- **Expected output:** `Unexpected account status: pending`
- **Positive/negative tests:** `pending` differs from the expected status and reports unexpected; change it to `active` to select the recognized-status branch.
- **Common mistake:** Assuming `!=` means the input is invalid by itself. It only compares against the one value provided; a real allow-list may contain several accepted values.
- **Troubleshooting:** Verify both operands and consider empty input separately; an empty string is also unequal to `active`.

### Example 5: distinguish unset, empty, and whitespace-only inputs

- **Definition and syntax:** Bash `[[ -v NAME ]]` tests whether a variable exists; `-z "$value"` checks zero length; `-n "$value"` checks nonzero length. `set -u` enables errors on unset-variable expansion. `unset NAME` removes that variable from the current shell. `${NAME-}` is POSIX-compatible expansion that substitutes an empty string only when `NAME` is unset. In `printf '...<%s>...\n' "$value"`, `%s` is the string placeholder, `\n` prints a newline, and the angle-bracket characters make spaces visible.
- **Scenario and complete runnable example:** [05-empty-unset-whitespace.sh](examples/05-empty-unset-whitespace.sh) compares four fictional onboarding note states without changing system data.
- **Variables:** `unset_note` is removed with `unset`; `empty_note` is assigned `''`; `whitespace_note` contains three spaces; `populated_note` contains `Backup review requested`.
- **Expected output:**
  ```text
  unset_note is unset.
  unset_note with safe expansion: <>
  unset_note value has zero length.
  empty_note is set.
  empty_note has zero length: <>
  whitespace_note is set.
  whitespace_note has nonzero length: <   >
  populated_note is set.
  populated_note has nonzero length: <Backup review requested>
  ```
- **Positive/negative tests:** `-v` distinguishes unset from set variables, including set-but-empty. `-z` succeeds for the safely expanded unset value and the empty value. `-n` succeeds for both three spaces and the populated value. Change `whitespace_note` to `''` to see its `-n` test fail; set `unset_note=''` to see it become set while its safely expanded value remains zero-length.
- **Common mistake:** Calling whitespace-only text “empty.” Spaces are characters. Another mistake is expanding `unset_note` directly with `set -u`; the `${unset_note-}` form prevents an unset-variable error for that expansion.
- **Troubleshooting:** Compare the delimiters to see the three spaces. If `-v` is unavailable, check the Bash version; `[[ -v NAME ]]` requires Bash 4.2 or later. Do not rely on `echo`, which can make whitespace hard to inspect.

### Example 6: case-sensitive comparison

- **Definition and syntax:** `[[ "$left" == "$right" ]]` checks literal string equality in Bash when the right operand is quoted.
- **Scenario and complete runnable example:** [06-case-sensitive-status.sh](examples/06-case-sensitive-status.sh) checks a fictional account status from a configuration value.
- **Variables:** `configured_status` holds the supplied capitalization; `expected_status` holds the exact expected spelling.
- **Expected output:** `Status does not match the exact expected spelling.`
- **Positive/negative tests:** `Active` differs from `active`; set the sample value to lowercase `active` for the equal branch.
- **Common mistake:** Expecting case-insensitive behavior. Bash string comparisons are case-sensitive by default; only explicitly changing behavior, such as enabling `nocasematch` for pattern comparisons, alters that assumption.
- **Troubleshooting:** Display both operands with delimiters and compare their exact characters and capitalization.

### Example 7: literal equality versus Bash pattern matching

- **Definition and syntax:** With a quoted right operand, `[[ "$name" == "$expected" ]]` compares literally. Inside `[[ ]]`, both `=` and `==` perform pattern matching if the right operand is unquoted; `!=` succeeds when the value does not match that unquoted pattern. `*` matches zero or more characters.
- **Scenario and complete runnable example:** [07-literal-and-pattern.sh](examples/07-literal-and-pattern.sh) checks a fictional configuration filename.
- **Variables:** `config_name` is the sample name; `expected_name` is an exact expected name.
- **Expected output:**
  ```text
  Configuration filename does not match exactly.
  Configuration filename matches the .conf pattern with ==.
  Configuration filename matches the .conf pattern with =.
  Configuration filename does not match the .txt pattern.
  ```
- **Positive/negative tests:** Set the name to `backup.conf` to make the literal check match and retain both `.conf` pattern matches. Set it to `backup.txt` to fail the `.conf` patterns and make the `!= *.txt` condition false, selecting its matching fallback.
- **Common mistake:** Quoting `*.conf` when intending a wildcard match; that makes the asterisk literal. Conversely, leaving a right operand unquoted can unintentionally enable pattern matching for `=`, `==`, or `!=`.
- **Troubleshooting:** Decide whether policy calls for an exact name or a filename shape. Quote the right operand for literal equality/inequality; leave a pattern unquoted only when matching or non-matching that pattern is intended.

### Example 8: combine backup configuration string tests

- **Definition and syntax:** `&&` requires all required-field tests to succeed, while parentheses group an OR expression for the allowed modes. The condition `A && B && (C || D)` means A and B must both pass, and either C or D must pass.
- **Scenario and complete runnable example:** [08-combined-backup-checks.sh](examples/08-combined-backup-checks.sh) checks fictional backup settings only; it does not create a backup or modify the filesystem.
- **Variables:** `backup_destination` is a destination string, `backup_label` is a label, and `backup_mode` is the requested mode. This example's policy accepts `full` or `incremental` only when destination and label are nonempty.
- **Expected output:** `Backup configuration values are complete and the mode is recognized.`
- **Positive/negative tests:** The default nonempty destination and label with `incremental` pass. Change mode to `full` for the other allowed mode. Change mode to `archive`, or set either required string to `''`, to select the fallback.
- **Common mistake:** Omitting parentheses around the allowed-mode OR expression. `A && B && C || D` can allow D by itself; grouping `(C || D)` requires A and B regardless of which valid mode matches.
- **Troubleshooting:** Check all three values and compare the logical grouping to the policy in plain language. Keep the parentheses inside `[[ ... ]]`; they group conditional expressions and do not run a subshell.

## 9. Expected output

With the included default sample values, the eight examples report: a missing username; a supplied username; staging selected; an unexpected `pending` status; unset, empty, whitespace-only, and populated values; a case mismatch; literal mismatch, `.conf` matches with both equality operators, and a negative `.txt` pattern match; and accepted fictional backup settings. Exact messages are listed in Section 8. Changing a sample value changes the selected branch. No example performs account administration, runs a backup, or writes files.

## 10. Required live classroom demonstrations

1. **4 minutes:** Run Examples 1 and 2; predict `-z` and `-n` outcomes for empty and populated values.
2. **3 minutes:** Compare `test "$value" = 'staging'`, `[ "$value" = 'staging' ]`, and `[[ "$value" == 'staging' ]]`; discuss portable syntax and spaces.
3. **4 minutes:** Run Example 5 and distinguish unset, empty, and whitespace-only values using `-v`, `-z`, `-n`, and safe expansion.
4. **4 minutes:** Predict Example 7 outcomes for literal equality and pattern matching.

### Required independent study

Complete `account_input_validator.sh` and run positive and negative input tests. The script must only validate and report fictional request data.

### Optional independent practice

Run all alternate cases in Section 8. Compare a POSIX-compatible test in a small `/bin/sh` script with Bash `[[ ]]` in a Bash script. Explore `set -u` by comparing a direct unset-variable expansion with `"${NAME-}"` in a local test script. Try Example 8's accepted and rejected modes and then remove its grouping in a local copy to observe why precedence matters. Do not change system accounts or configuration.

## 11. Common mistakes

- Forgetting to quote variable expansions in `test` or `[ ]`.
- Omitting required spaces around `[` and `]`.
- Assuming `-n` validates a username instead of checking only string length.
- Treating a string of spaces as empty.
- Treating unset and set-to-empty as the same state when the distinction matters.
- Using `==` in `test` or `[ ]` and assuming it is portable; use `=` for portable equality.
- Assuming string comparisons ignore capitalization.
- Quoting a right-hand `[[ ]]` pattern when wildcard matching is intended, or leaving a pattern unquoted for literal comparison.
- Using `!=` to imply validity rather than simple inequality with one expected value.
- Using Bash-only syntax such as `[[ ]]` in a script intended to run under `/bin/sh`.

## 12. Troubleshooting

| Symptom | Likely cause | Safe next step |
|---|---|---|
| `[: too many arguments` or unexpected test result | An unquoted value split into multiple arguments or expanded as filenames. | Quote variable expansions in `test` and `[ ]`; inspect the exact value. |
| `missing ']'` | Missing space or closing bracket in `[ ... ]`. | Ensure `[` and `]` are separate tokens with spaces; run `bash -n path/to/script.sh`. |
| `[[: command not found` | Script is running under a shell that does not support Bash `[[ ]]`. | Run it with Bash and check the shebang; use POSIX `test` syntax if `/bin/sh` portability is required. |
| A spaces-only value passes `-n` | Spaces are characters, so the string is not empty. | Add a deliberate whitespace rule if the requirements demand it; `-n` does not trim. |
| A value that looks equal selects the other branch | String tests are exact and case-sensitive, or contain hidden whitespace. | Print quoted delimiters around each value and inspect capitalization and spaces. |
| Unset-variable warning or failure with strict mode | The script uses an unset expansion while `set -u` is enabled. | Check set state with Bash `[[ -v NAME ]]` or use safe expansion such as `"${NAME-}"`. |
| Wildcard test only matches the literal `*` | The right-hand pattern is quoted. | In `[[ ]]`, quote ordinary values but leave an intentional pattern operand unquoted. |
| Exercise accepts an invalid-looking username | `-n` checks only length. | Add a separate, clearly specified validation condition; do not treat nonempty as valid. |

## 13. Student exercise

Complete [Student Exercise: `account_input_validator.sh`](exercises/README.md). It checks fictional onboarding-request fields and reports missing, empty, or unexpected values. It must not create, modify, or remove an account or configuration.

## 14. Validation instructions

Run `bash -n` and ShellCheck on the exercise. Execute all cases in the exercise test matrix: both accepted status values; each empty field; an unset required variable; an unexpected status; incorrect capitalization; a whitespace-only username; and multiple missing fields. Record the input values and observed field-specific messages. Confirm the script performs no system changes.

## 15. Acceptance criteria

- [ ] The exercise exists at `03-exercises/session-01/account_input_validator.sh`.
- [ ] Username, department, and requested account status are represented as input values.
- [ ] Empty and unset values are detected with appropriate string tests and field-specific messages.
- [ ] `active` and `pending` are accepted; all other status values, including incorrectly capitalized values, are reported as unexpected.
- [ ] A nonempty string is not mistakenly treated as proof of validity.
- [ ] All ten exercise test cases are run and recorded.
- [ ] Whitespace-only username behavior is documented; rejecting it is an optional extension.
- [ ] Output clearly identifies each required field that needs attention.
- [ ] `bash -n` and ShellCheck pass.
- [ ] No actual account or configuration is modified.
- [ ] The student can explain their operators, quoting, and portable/Bash-specific syntax.

## 16. Knowledge check

1. What does `-z` test? What does `-n` test?
2. Why does a value made of spaces pass `-n`?
3. What does `-n` establish, and what does it not establish?
4. How is an unset variable different from a variable assigned `''`?
5. What does Bash `[[ -v variable_name ]]` check?
6. Which string equality operator should you use for portability in `test` and `[ ]`?
7. Where does Bash support `==` for equality?
8. Are Bash string comparisons case-sensitive by default?
9. How do `=` and `==` behave when their right operand is an unquoted pattern inside `[[ ]]`?
10. How does `!=` work with an unquoted pattern inside `[[ ]]`?
11. What does `set -u` change, and why might an administrator enable it?
12. What does the POSIX-compatible `${NAME-}` expansion do?
13. Which Bash version introduced `[[ -v NAME ]]`?
14. How do parentheses change the meaning of combined `&&` and `||` tests?
15. Why can `!= 'active'` not by itself prove that a status is valid?
16. What should an administrator do when a required input is nonempty but fails policy?

## 17. Copilot learning prompts

1. “Quiz me on `-z` and `-n` using empty, unset, whitespace-only, and populated fictional inputs. Ask me to predict first.”
2. “Explain why a nonempty username is not necessarily a valid username, without writing my exercise.”
3. “Compare `test`, `[ ]`, and `[[ ]]` for string equality and identify which syntax is portable.”
4. “Give me pairs of case-sensitive strings and ask me whether `=` or `!=` succeeds.”
5. “Show a harmless Bash pattern comparison and ask me which operand must stay unquoted for wildcard matching.”
6. “Help me design positive and negative test cases for the account input validator without providing its solution.”
7. “Review my own conditions for quoting or empty-input mistakes and explain the reasoning.”
8. “Explain how grouping parentheses change the results of combined AND/OR string tests.”

## 18. Git checkpoint

Follow the corrected personal-workstation → personal-GitHub-fork → Linux-lab workflow in [the exercise Git instructions](exercises/README.md). Verify your student branch and personal-fork `origin`, review changes, stage only the exercise, inspect the staged changes, commit, and push to your authorized student branch. Locate the branch on GitHub. On Linux, fetch from `origin`; choose one branch-switch case—create a local tracking branch if it does not exist, or switch to the existing branch. Verify the branch and clean worktree, pull with `--ff-only`, confirm the latest commit, then run syntax, lint, and functional tests. Never push to the instructor repository.

## 19. Connection to `poofuser.sh`

The final `poofuser.sh` project accepts usernames and may make account changes, so values must be checked before being used. String tests can detect missing input and compare explicit options or states, but they do not prove an account exists or is safe to modify. The capstone will also require account lookup, system-account protection, archive verification, privilege checks, dry-run behavior, and error handling. Do not build that complete logic in this lesson.

## 20. Lesson summary

- `-z` detects zero-length strings; `-n` detects nonzero length, not validity.
- Unset, empty, and whitespace-only values are different states.
- `=`, Bash `==`, and `!=` perform exact, case-sensitive string comparisons except for intentional `[[ ]]` pattern matching.
- Use `=` for portable string equality in `test` and `[ ]`; `[[ ]]` is a Bash-specific conditional.
- Quote expansions, test positive and negative cases, and never let a string test stand in for complete input validation.
