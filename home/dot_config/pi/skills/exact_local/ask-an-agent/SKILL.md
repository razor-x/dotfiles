---
name: ask-an-agent
description: Draft a self-contained request for another agent without handing off the work.
disable-model-invocation: true
---

Identify what the user needs to learn from the other agent and why.
Use the conversation to fill in the details.
If the goal is unclear, ask the user one focused question before drafting.

Write directly to the other agent as if it has never seen this conversation.
Lead with the question or, if there are several, a numbered list in priority order.
Ask for a response to each, using the same numbering.
Specify what each answer should include, such as evidence for a recommendation or a way to verify a diagnosis.
Include only the relevant constraints, observations, and attempts already made.
Distinguish confirmed facts from assumptions.
Point to files or commits the recipient can access and include essential excerpts when it can't.
Omit secrets and private details the recipient doesn't need.

Ask for answers, not for the agent to take over the task or make changes.
Return only a copyable prompt in chat.
Leave sending it to the user.
