# Example 2: Onboarding decision flow

This flowchart follows the lesson scenario and pseudocode: approval is checked first; required employee information is checked only after approval exists; the checklist is reviewed only when both prerequisites are satisfied; every route reports status.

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

`flowchart TD` sets a top-to-bottom flow. Each letter is a node identifier; square brackets mark process nodes and braces mark decisions. `-->` connects nodes, and `-- No -->` or `-- Yes -->` labels the decision outcome. The diagram shows decision logic only. It is not a complete plan and contains no account creation, permission change, or system configuration action.
