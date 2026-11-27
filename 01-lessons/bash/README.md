# Bash Scripting Curriculum

## Introduction

This 24-part curriculum teaches Bash scripting through practical Linux system administration, with a focus on user administration and employee offboarding. Students build foundational scripting skills, apply them in required exercises, and combine them in the final `poofuser.sh` project. Git and GitHub support version control and collaboration; they do not replace Bash instruction or practice.

## Learning objectives

By completing the required curriculum, students will be able to:

- Plan, write, execute, troubleshoot, and validate Bash scripts.
- Use variables, quoting, user input, tests, conditions, functions, loops, and command-line options.
- Explain exit statuses, standard streams, file descriptors, redirection, and pipes.
- Inspect Linux user and group information and perform safe user-administration tasks.
- Apply validation, least privilege, system-account protection, and error handling to automation.
- Test scripts with `bash -n`, ShellCheck, and controlled functional scenarios.
- Use Git and GitHub to track and collaborate on Bash work.
- Design and explain `poofuser.sh` for employee offboarding.

## Table of contents

1. [Introduction to Bash Scripting](01-introduction-to-bash-scripting/README.md)
2. [Script Structure, Shebang, and Permissions](02-script-structure-shebang-permissions/README.md)
3. [Script Planning and Pseudocode](03-script-planning-pseudocode/README.md)
4. [Variables, Quoting, and User Input](04-variables-quoting-user-input/README.md)
5. [Conditional Statements](05-conditional-statements/README.md)
6. [String Test Operators](06-string-test-operators/README.md)
7. [Numeric Test Operators](07-numeric-test-operators/README.md)
8. [File Test Operators](08-file-test-operators/README.md)
9. [Exit Status Codes](09-exit-status-codes/README.md)
10. [Standard Streams, Pipes, and Redirection](10-standard-streams-pipes-redirection/README.md)
11. [Functions and Variable Scope](11-functions-variable-scope/README.md)
12. [Root Privileges and UID Validation](12-root-privileges-uid-validation/README.md)
13. [Positional Parameters](13-positional-parameters/README.md)
14. [Case Statements](14-case-statements/README.md)
15. [getopts](15-getopts/README.md)
16. [OPTIND, Arithmetic, and shift](16-optind-arithmetic-shift/README.md)
17. [For and While Loops](17-for-and-while-loops/README.md)
18. [Linux User and Group Administration](18-linux-user-group-administration/README.md)
19. [Data Extraction with cut](19-data-extraction-cut/README.md)
20. [Account Information with getent](20-account-information-getent/README.md)
21. [Directory Management and Archiving](21-directory-management-archiving/README.md)
22. [Error Handling and Logging](22-error-handling-logging/README.md)
23. [Debugging and Script Testing](23-debugging-script-testing/README.md)
24. [Secure Bash Scripting](24-secure-bash-scripting/README.md)

## Session assignments

| Session | Required lesson directories | Required practical exercise | Contribution to `poofuser.sh` |
|---|---|---|---|
| 1 — Bash and Git Fundamentals | 01–10 | `file_processor.sh` | Establish script structure, planning, safe input and quoting, decisions, tests, exit statuses, and input/output handling. Introduce Git checkpoints for script development. |
| 2 — Building Smarter Bash Scripts | 11–17 | `process_args.sh` | Add reusable functions, privilege and UID checks, robust option and argument parsing, arithmetic, and iteration over multiple accounts. |
| 3 — Linux User Administration and Automation | 18–23 | `user_info.sh` | Apply Linux account lookup, data extraction, directories and archives, error handling, logging, debugging, and test practices. |
| 4 — Final Automation Project | 24 plus integration of 01–23 | `poofuser.sh` | Integrate the prior skills into a secure, validated, tested employee-offboarding workflow. |

## Required classroom material

Complete the lessons assigned to each session and the named practical exercise. Exercises are required learning checkpoints and should be completed in the assigned Linux lab. The final project must preserve the stated account safety, archive-before-modification, dry-run, output, exit-status, syntax-check, ShellCheck, and functional-testing requirements.

Git and GitHub activities that are part of a session support the Bash work through version control, branches, merges, and review. Copilot is optional and may assist with explanations or review; students remain responsible for understanding and explaining their scripts.

## Optional independent learning

After required activities, students may extend their own practice with additional controlled test cases, further documentation, or alternative Bash implementations. Optional work does not replace required lessons, exercises, or `poofuser.sh` acceptance criteria. Do not test account changes against production systems.

## How the curriculum builds `poofuser.sh`

- **Session 1** develops the ability to plan a script, handle data safely, make decisions, report outcomes, and work with files and streams.
- **Session 2** develops reusable logic and reliable handling of options and multiple usernames, including privilege and UID validation.
- **Session 3** connects Bash techniques to Linux account records and administration commands, while building archive, error-handling, and testing practices.
- **Session 4** brings these capabilities together. Account expiration is the default; deletion and home-directory removal require explicit options. If archiving is requested for a user, that user's archive must be created and verified before account changes; an archive failure means no account modification for that user.

## Lesson scaffolding status

Lesson directories currently provide titles and empty `examples/` and `exercises/` folders for future development. Individual lesson content and instructor solutions have not been generated.
