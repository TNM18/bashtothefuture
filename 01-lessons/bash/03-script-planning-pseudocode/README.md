# Lesson 03: Script Planning and Pseudocode

**Session:** 1 — Bash and Git Fundamentals
**Required classroom exercise:** Create [`employee_onboarding_plan.md`](exercises/README.md)
**Suggested live classroom focus:** 20 minutes; complete the written planning exercise as required independent study.
**Environment:** Planning is platform-independent; do not make real account changes.

## 1. Introduction

Planning turns a request into clear, testable steps before code is written. Pseudocode describes logic in ordinary language, while a flowchart makes decisions and possible paths visible. Neither is Bash code, and neither should be mistaken for permission to perform an unapproved operation.

## 2. Learning objectives

By the end of this lesson, you can:

- Separate business requirements from technical requirements.
- Identify inputs, processing, outputs, prerequisites, and potential failures.
- Break a task into small, ordered steps.
- Write pseudocode and a Mermaid flowchart that agree with each other.
- Define expected outcomes, acceptance criteria, and positive and negative tests.
- Explain how planning helps prevent unsafe or incomplete administration scripts.
- Create an onboarding plan without creating or changing Linux accounts.

## 3. Why planning matters to a Linux System Administrator

An administrator is accountable for the intended outcome, not just for commands that happen to run. Poorly planned automation can omit approvals, mishandle an unknown account, or change the wrong system. Requirements, prerequisites, inputs, and failure paths should be understood before scripting begins.

Planning also improves communication. A reviewer can inspect a proposed process before it is implemented, ask about missing requirements, and agree on how success will be measured.

## 4. Real-world scenario

An authorized manager submits an onboarding request for a fictional employee. The request may include an approval reference and employee information such as a fictional identity, start date, requested access profile, and manager contact, or it may be incomplete. The onboarding team must first check whether approval exists. If approval is missing, it requests clarification and reports that status without checking employee information or reviewing the checklist. If approval exists, it checks whether all required employee information is available. If information is missing, it requests clarification and reports that status. Only when both checks pass does the team review the onboarding checklist and report the request status.

The Linux environment and access policy are managed by another team. This lesson plans the decision process only. Students must not create accounts, modify permissions, change system configuration, or carry out onboarding actions.

Employee offboarding is a related scenario. Before any future script changes an account, administrators must determine which action is authorized, what safeguards apply, what must be recorded, and what should happen when a prerequisite fails. This lesson does not design the complete `poofuser.sh` workflow.

## 5. Detailed technical explanation

### Requirements, inputs, processing, and outputs

These terms describe different parts of a plan:

- **Business requirements** state the outcome and policy the organization needs, in terms that do not depend on a particular implementation. For this scenario: only approved requests with complete required employee information proceed to checklist review; incomplete requests receive a clarification request.
- **Technical requirements** state constraints on how a solution may be designed or evaluated. For this lesson: the deliverable is Markdown, the example identity and data are fictional, and no account, permission, or system configuration is changed.
- **Inputs** are the facts or values supplied to the process. Here they include whether an approval reference exists and the fictional employee identity, start date, access profile, and manager contact.
- **Processing** is the ordered checking and decision work performed on the inputs: check approval first; if present, check required information; if both checks pass, review the onboarding checklist.
- **Outputs** are what a person receives from the process. Here the output is a request status stating whether clarification is needed or the checklist was reviewed and the request is ready for authorized follow-up.

Inputs do not become authorized merely because someone supplied them. The plan must state how required information is checked and what the process reports when it is incomplete.

### Prerequisites

A **prerequisite** is a condition that must be satisfied before the process may move to a later step. In this scenario, an approval reference must exist before checking employee information, and all required employee information must be available before checklist review. The required information list should be defined by the business owner; for this fictional exercise, use identity, start date, access profile, and manager contact.

Prerequisites are not processing steps: “approval exists” is a condition; “check whether approval exists” is processing. The distinction makes it easier to identify which decision failed and what clarification is needed.

### Acceptance criteria

**Acceptance criteria** are observable statements that determine whether the plan itself is complete and meets the assignment. They are not inputs, processing steps, or test data. For example, “the diagram includes both clarification branches and a checklist-review path” can be checked by a reviewer. An acceptance criterion describes what must be true of the deliverable; a test case is a specific scenario used to check behavior against it.

### Positive and negative test cases

A **positive test case** supplies values that satisfy the prerequisites and expects the process to reach checklist review. A **negative test case** supplies an invalid, missing, or incomplete condition and expects the process to request clarification instead of proceeding. Here, include separate negative cases for missing approval and missing required employee information. Test cases do not perform account changes; they validate the planned decision logic.

### Pseudocode

Pseudocode is a structured description of logic using everyday words. It is not executed by Bash. Use ordered steps and explicit decision branches. Avoid putting real passwords, sensitive employee data, or copy-pasteable destructive commands into a planning document.

Poor plan:

```text
Set up the user.
Tell the manager.
```

The plan does not say what was approved, what is checked, what “set up” means, or what happens on failure.

The decision logic for this lesson is:

```text
Receive the fictional employee onboarding request.
Check whether an approval reference exists.
If approval is missing:
    request clarification about approval
    report status: clarification needed because approval is missing
Otherwise:
    check whether all required employee information is available
    If required information is missing:
        request clarification about the missing information
        report status: clarification needed because information is incomplete
    Otherwise:
        review the onboarding checklist
        report status: checklist reviewed; request ready for authorized follow-up
```

This outline defines only the shared decision logic. Students must still specify the business and technical requirements, identify the exact inputs and outputs, describe failure and boundary cases, create matching tests, and write measurable acceptance criteria. It is not an account-creation procedure.

### Flowcharts with Mermaid

Mermaid flowcharts use text to describe nodes and arrows. For example:

```mermaid
flowchart TD
    A[Receive employee onboarding request] --> B{Approval exists?}
    B -- No --> C[Request clarification: approval missing]
    C --> H[Report request status]
    B -- Yes --> D{All required employee information available?}
    D -- No --> E[Request clarification: information missing]
    E --> H
    D -- Yes --> F[Review onboarding checklist]
    F --> H
```

- `flowchart TD` declares a flowchart with direction top-to-bottom (`TD`).
- `A` through `H` are node identifiers used to connect steps.
- Square brackets `[...]` draw process boxes; braces `{...}` draw a decision node.
- `-->` draws a directed arrow.
- `-- No -->` labels a branch with the word “No.”

The flowchart and pseudocode follow the same ordered decisions: approval first; employee information second; checklist review only when both checks pass; then report the status. The two clarification branches also report status. This diagram does not describe or authorize actual account provisioning.

### Edge cases

An **edge case** checks a boundary or unusual but plausible input. For example, a required manager-contact field that contains only spaces may be treated as missing by the policy. State how it is classified rather than leaving the result ambiguous. Edge cases complement positive and negative tests.

## 6. Syntax and document breakdown

Planning documents can use Markdown:

- `#` begins a top-level heading.
- `##` begins a second-level heading.
- `-` begins an unordered list item.
- Numbered list items such as `1.` express an ordered sequence.
- A fenced code block starts and ends with three backticks. A language label such as `text` or `mermaid` identifies how a renderer may display the contents; it does not execute the block.

These are Markdown conventions, not Bash commands. Keep pseudocode inside a `text` code fence so students do not accidentally try to execute it.

## 7. Command explanations

This is a planning-only lesson. It introduces no Linux administration commands and requires no terminal command to complete. If you choose to use an editor or Git, follow the editor and Git instructions in the exercise; the Git commands are explained there. Do not execute account-management commands for this activity.

## 8. Practical examples

Read [Example 1: a small request-planning comparison](examples/01-request-planning.md) and [Example 2: a bounded decision flowchart](examples/02-decision-flowchart.md). They illustrate planning methods, not an actual system setup procedure and not the completed student deliverable.

## 9. Expected deliverable

The required exercise is a Markdown planning document at `03-exercises/session-01/employee_onboarding_plan.md`. It must follow the exact approval-first decision logic shown above, be specific enough for a reviewer to evaluate, and remain documentation-only. It must not create accounts, modify permissions, or change system configuration. The exercise guide defines its required headings and test cases.

## 10. Required live classroom demonstrations

1. Compare the poor outline and the decision pseudocode above. Identify unstated assumptions in the poor plan.
2. Walk through the Mermaid diagram. Predict the path for missing approval, missing required information, and a complete approved request.
3. Convert a vague fictional request into business requirements, technical requirements, and questions for the requester.
4. Ask students to propose positive and separate negative tests for each clarification branch without performing any account operation.

### Required independent study

Complete and review the planning document exercise. Required independent study means students finish the deliverable and validation; it does not mean running account commands.

### Optional independent learning

Compare the written pseudocode and diagram for consistency. Add a test case for a missing prerequisite or ambiguous request. Do not add a complete offboarding design or a deployable user-management procedure.

## 11. Common mistakes

- Starting with commands before understanding the requested outcome.
- Mixing business policy with implementation details.
- Omitting prerequisites or failure paths.
- Treating “the command ran” as an acceptance criterion.
- Writing pseudocode that is really a shell script with unexplained syntax.
- Drawing a flowchart that omits an outcome for one branch.
- Assuming a missing approval can be handled by continuing.
- Including real personal information or credentials in a sample.

## 12. Troubleshooting planning problems

| Problem | Improvement |
|---|---|
| The request is vague | List unanswered questions; do not invent policy. |
| Pseudocode is hard to follow | Split a long step into smaller actions and decisions. |
| A flowchart has a branch with no next step | Define the result for every branch, including failure or clarification. |
| Requirements cannot be tested | Rewrite them as observable outcomes. |
| Tests only cover success | Add a missing-prerequisite case and a boundary case. |
| Planning drifts into implementation | Remove real commands and actual account data; keep this exercise documentation-only. |

## 13. Student exercise

Complete [Student Exercise: `employee_onboarding_plan.md`](exercises/README.md). Plan a fictional onboarding request; do not create or modify any Linux account.

## 14. Validation instructions

Review the document against the exercise acceptance checklist. Confirm it uses approval-first decision order, that pseudocode and flowchart agree, every branch reports a status, each test maps to a requirement, and every acceptance criterion is observable. No shell execution is required.

If Git is used, check the Markdown diff before submitting. Do not stage unrelated work.

## 15. Acceptance criteria

- [ ] The planning document exists at the required path in the student's authorized repository.
- [ ] Business and technical requirements are clearly separated.
- [ ] Prerequisites, inputs, processing, outputs, and potential failures are addressed.
- [ ] Pseudocode, flowchart, and scenario share the same approval-first decisions and outcomes.
- [ ] Positive, missing-approval, and missing-information tests and measurable acceptance criteria are included.
- [ ] The work is documentation-only: no accounts are created, permissions modified, or system configuration changed.
- [ ] No credentials or real sensitive employee data are included.
- [ ] The student can explain why each planned decision exists.

## 16. Knowledge check

1. What is the difference between a business requirement and a technical requirement?
2. Give one input and one output in the onboarding scenario.
3. What is the difference between a prerequisite and a processing step?
4. What makes pseudocode different from Bash?
5. What does a decision node represent in a flowchart?
6. What is the first decision, and what happens if approval is missing?
7. Give a positive test case for the onboarding plan.
8. Give separate negative test cases for missing approval and missing employee information.
9. How does an acceptance criterion differ from a test case?
10. Why must this exercise not create accounts, modify permissions, or change configuration?

## 17. Copilot learning prompts

1. “Ask me questions that would clarify this fictional onboarding request; do not invent missing company policy.”
2. “Review my pseudocode for missing prerequisites and failure outcomes without rewriting the whole plan.”
3. “Compare my flowchart branches with my pseudocode and point out any mismatch.”
4. “Suggest one positive, one negative, and one boundary test for my plan, without writing my deliverable.”
5. “Identify security and privacy concerns in this fictional plan; do not add real commands or user data.”

## 18. Git checkpoint

Follow the Git workflow in [the exercise guide](exercises/README.md). Check `git status --short`, review the plan with `git diff -- path`, stage only the planning document with `git add -- path`, inspect it using `git diff --cached -- path`, commit with `git commit -m "..."`, then push only to your authorized remote and branch using `git push -u remote branch`. `--short` requests compact status; `--` separates options from the path; `--cached` reviews staged changes; `-m` supplies the commit message; `-u` sets the remote tracking branch. Never push to the instructor's repository without authorization.

## 19. Connection to `poofuser.sh`

`poofuser.sh` is a later project involving account changes and archive safeguards. Planning will help students translate its requirements into inputs, decision points, failure handling, tests, and measurable outcomes. This lesson intentionally does not provide the capstone's full algorithm; students build that design incrementally in later sessions.

## 20. Lesson summary

- Understand the request and policy before automating it.
- Separate business and technical requirements.
- Make inputs, prerequisites, decisions, outputs, and failure paths explicit.
- Use pseudocode and diagrams to make reasoning reviewable.
- Test both expected and invalid cases.
- Keep this exercise fictional and documentation-only.
