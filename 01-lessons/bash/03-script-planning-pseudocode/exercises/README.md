# Student Exercise: `employee_onboarding_plan.md`

**Type:** Required classroom exercise for Lesson 03
**Submission path:** `03-exercises/session-01/employee_onboarding_plan.md`
**Safety:** Documentation only. Do not create accounts, modify permissions, or change system configuration. Do not execute account-management commands.

## Real-world scenario

An authorized manager submits a fictional onboarding request for a new analyst. The request may be incomplete. Your plan must first check whether approval exists. If approval is missing, request clarification and report the status. Only if approval exists, check whether all required employee information is available. If information is missing, request clarification and report the status. If both conditions are satisfied, review the onboarding checklist and report the request status. You are planning, not executing.

## Requirements

Create `employee_onboarding_plan.md` at the exact path in your own authorized repository or assigned branch. Include:

- **Business requirements:** the needed onboarding outcome and policy.
- **Technical requirements:** constraints on the plan or future design, including the documentation-only scope and safety limits.
- **Prerequisites:** conditions that must pass before later steps: approval exists before employee information is checked; all required information exists before checklist review.
- **Inputs:** fictional approval status/reference and employee information. State required fields; use fictional identity, start date, access profile, and manager contact.
- **Processing:** approval check first; missing approval leads to clarification and status reporting. If approval exists, check all required employee information; missing information leads to clarification and status reporting. Review the onboarding checklist only if both checks pass, then report status.
- **Outputs:** a status for each path, including why clarification was requested or that the checklist was reviewed and the request is ready for authorized follow-up.
- Pseudocode and a Mermaid flowchart with matching order and outcomes.
- Potential failures and a safe response for each.
- Positive and negative tests, including separate cases for missing approval and missing required information, plus a boundary case.
- Measurable acceptance criteria for the plan itself.

Use fictional generic names and data only. Do not include passwords, SSH keys, Social Security numbers, real employee details, real hostnames, or internal addresses. This exercise is strictly documentation-only: do not create accounts, modify permissions, change system configuration, or execute account-management commands. Do not include a complete user-creation procedure.

### Distinguish the planning terms

- **Business requirement:** the outcome or policy that is needed.
- **Technical requirement:** a constraint on the plan or future implementation.
- **Input:** a fact or value supplied to the process.
- **Processing:** the checks and review performed using the inputs.
- **Output:** the status or information reported.
- **Prerequisite:** a condition that must pass before a later processing step.
- **Acceptance criterion:** a reviewer-verifiable condition that says the submitted plan is complete.
- **Positive test case:** a case expected to pass the prerequisites and reach checklist review.
- **Negative test case:** a case expected to request clarification because a required condition is missing.

Acceptance criteria evaluate the deliverable; test cases exercise the planned decision logic. They are related but not interchangeable.

## Create the destination directory

From the root of your authorized repository, run `pwd` to print the current working directory. If the destination is missing:

```bash
mkdir -p 03-exercises/session-01
```

`mkdir` creates directories; `-p` creates missing parent directories and tolerates an existing target; the final text is a relative path from the current directory. This only creates a directory in your own working tree. Create the Markdown plan in your editor. Do not use shell commands to create accounts, change permissions, or configure the system.

## Step-by-step guidance

1. Write down the business outcome and separate it from technical constraints.
2. List known facts, assumptions, and questions for the requester.
3. Identify inputs, outputs, and prerequisites as separate categories.
4. Describe the processing order: check approval; only if present check required information; only if both checks pass review the checklist.
5. Give each missing-condition path a clarification action and a request-status output.
6. Draw a Mermaid flowchart that follows the same sequence and outcomes as your pseudocode.
7. List potential failures and safe responses.
8. Add a positive case, a missing-approval case, a missing-information case, and a boundary case.
9. Write acceptance criteria a reviewer can verify directly from the document.
10. Ensure the document contains no real commands or system-changing steps.

### Hints

- Check approval first. If it is missing, request clarification and report status; do not check later conditions or review the checklist.
- Check employee information only after approval exists.
- Review the onboarding checklist only after both approval and all required employee information are present.
- Give separate request-status outcomes for missing approval, missing information, and checklist review.
- Use generic fictional labels such as “Example Analyst.”
- Keep the scenario, pseudocode, tests, and flowchart synchronized.
- See the two small planning examples linked from the [lesson](../README.md); they illustrate decision logic but do not include the full requirements, tests, or acceptance criteria for this exercise.

## Expected deliverable

A Markdown plan with a Mermaid code fence. Its positive test describes an approved request with all required fictional employee information. Include separate negative tests for missing approval and missing information, plus a boundary case. Each path reports status, and checklist review occurs only when both prerequisites pass. This remains documentation-only; students determine the remaining content and policy questions.

## Validation instructions

No Bash execution is required. Review the file for:

- All required sections listed above.
- Approval is checked before required information.
- Missing approval and missing information each lead to clarification and status reporting.
- Checklist review occurs only when approval and all required information exist.
- Every decision branch has an explicit status outcome.
- Tests that map to requirements.
- No real personal or credential data.
- No account creation, permission changes, system configuration changes, or executable account-management commands.

If the Mermaid renderer is available in your Markdown preview, inspect the diagram. A preview is helpful but does not replace checking that the text includes all branches.

## Troubleshooting

- **The request seems underspecified:** Write the unanswered question instead of inventing policy.
- **Approval is checked after employee information:** Reorder the plan so approval is the first decision.
- **The diagram has an unlabeled branch:** Decide what the branch means and where it leads; include a status output.
- **The checklist is reviewed when a prerequisite is missing:** Add explicit stop-and-clarify behavior to that branch.
- **The pseudocode looks like a real script:** Replace commands or syntax with ordinary-language actions.
- **The plan contains real employee information:** Remove it and use fictional placeholders.
- **A test does not check any requirement:** Add a matching criterion or revise the test.
- **The document contains account or permission commands:** Remove them; this exercise is planning documentation only.

## Acceptance criteria

- [ ] The file is at `03-exercises/session-01/employee_onboarding_plan.md`.
- [ ] Business requirements and technical requirements are distinguished.
- [ ] Prerequisites, inputs, processing, outputs, and acceptance criteria are defined separately.
- [ ] The scenario, pseudocode, and Mermaid flowchart follow the same approval-first decisions.
- [ ] Missing approval and missing information each have separate clarification and status paths.
- [ ] Checklist review occurs only when approval and all required employee information are present.
- [ ] Positive, negative, and boundary test cases are included and distinguishable from acceptance criteria.
- [ ] The work remains documentation-only: no accounts created, permissions modified, or system configuration changed.
- [ ] No real personal/credential data or executable account-management commands are included.
- [ ] The student can explain why the plan stops when a prerequisite is missing.

## Reflection questions

1. Which item in your document is a business requirement, and which is a technical requirement?
2. Give one input, one processing step, and one output.
3. Why is approval a prerequisite to checking employee information?
4. How does an acceptance criterion differ from a positive or negative test?
5. What uncertainty did you choose not to resolve by assumption?
6. What would need approval before any future implementation?

## Git submission instructions

Work only in your own authorized repository or branch. Never push to the instructor's repository without explicit authorization. Run `git remote -v` to list remote names and fetch/push URLs; `-v` means verbose. A remote is a named connection to another repository. Confirm the push URL is yours or explicitly approved.

```bash
git status --short
git diff -- 03-exercises/session-01/employee_onboarding_plan.md
git add -- 03-exercises/session-01/employee_onboarding_plan.md
git diff --cached --check
git diff --cached -- 03-exercises/session-01/employee_onboarding_plan.md
git commit -m "Add onboarding plan exercise"
git push -u origin YOUR_BRANCH
```

- `git status --short` gives a compact list of changed files.
- `git diff -- PATH` reviews unstaged tracked changes; `--` separates options from the path. For a new untracked file, review it in your editor before staging.
- `git add -- PATH` stages only the chosen file; `--` stops option parsing.
- `git diff --cached --check` checks staged changes for whitespace errors. `git diff --cached -- PATH` displays the staged file.
- `git commit -m "..."` creates a local commit; `-m` supplies its descriptive message.
- `git push -u origin YOUR_BRANCH` sends the named branch to remote `origin`; `-u` records the upstream. Replace the branch and remote with approved names. Do not push if the destination is not authorized.

## Copilot learning prompts

Use these as optional reasoning aids, not to generate the deliverable:

1. “Ask me five clarifying questions about this fictional request without making assumptions.”
2. “Check whether my plan includes prerequisites, inputs, processing, outputs, and failure outcomes.”
3. “Compare my diagram and pseudocode for consistency; do not rewrite either.”
4. “Suggest one positive, separate missing-approval and missing-information tests, and one boundary test without writing my plan.”
5. “Point out privacy and authorization risks in my fictional scenario.”

## Git checkpoint and `poofuser.sh` connection

Review and stage only this planning document. Planning the eventual `poofuser.sh` will use the same skills—requirements, prerequisites, failure paths, tests, and measurable outcomes—but later lessons will introduce its account-specific concepts in sequence.
