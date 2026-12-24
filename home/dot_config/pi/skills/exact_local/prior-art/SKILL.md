---
name: prior-art
description: Compare existing solutions when the user asks for prior art, what they can reuse, or how other projects solve the same problem.
---

Identify the decision the user is making.
Are they looking for something to adopt, an implementation to learn from, or both?
Infer the constraints from the conversation and project before asking for clarification.

Check how the project and its existing dependencies handle the problem.
Look for comparable projects and maintained packages in the same ecosystem.
Start with the strongest matches and favor examples that illustrate different approaches.

Use `repo-scout` to inspect relevant GitHub repositories.
For implementation questions, trace the behavior in source or tests rather than relying on a README.
For adoption questions, check the documented API and compatibility with the project's versions.
Distinguish what you verified from what you inferred.

Lead with what you'd reuse or do differently and why.
Compare only the differences that matter to the decision, linking directly to the evidence.
If you found no close match, say what you checked and where the closest example falls short.
Answer in chat without changing the project or starting the implementation.
