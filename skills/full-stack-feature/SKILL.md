---
name: full-stack-feature
description: Plan and implement a feature that spans both the Spring Boot backend and the Next.js frontend, by delegating to the architect agent. Use for any request that needs both backend and frontend changes to be "fully implemented."
argument-hint: "[feature description]"
---

Feature request: $ARGUMENTS

Delegate this to the `architect` agent with the full feature request above, plus any relevant context already established in this conversation. The architect will design the approach and API contract, coordinate `java-backend-developer` and `nextjs-frontend-developer`, verify the contract and tests, and report back what it built and any assumptions it made.

Relay the architect's final report back as the result — don't re-summarize it away or drop the assumptions it flagged. Mention the `/run` or `/verify` skill as a way to manually confirm the change if the app can be launched.
