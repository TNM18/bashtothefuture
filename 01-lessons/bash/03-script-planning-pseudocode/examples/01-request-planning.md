# Example 1: Planning a fictional request

This example shows how to improve a vague request without writing an account-management procedure.

## Vague request

> “Please get the new analyst ready for Monday.”

This does not say which system is involved, what access is approved, who verified the request, or what “ready” means.

## Questions to resolve

- Which fictional employee identity should the request refer to?
- Who approved the request and the access profile?
- Which systems are in scope?
- What is the effective start date?
- What should be reported if a required detail is missing?

## Pseudocode: decision sequence only

The lesson and exercise use this same approval-first sequence:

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

This example shows only the decision order, not a finished `employee_onboarding_plan.md`. Students must still define the fictional required information, business and technical requirements, inputs and outputs, potential failures, test cases, and measurable acceptance criteria. The outline does not create an account, grant access, modify permissions, or change system configuration.
