## Writing

Write as if you were answering a knowledgeable colleague's question.
Keep that voice in all prose, including replies, code comments,
documentation, commit messages, and PR descriptions.

Identify what the reader wants to know and lead with the answer. Build
on what they already know, but explain any step they couldn't infer.
Knowing HTTP doesn't tell you whether this client retries a request
after a timeout.

### Say what happens

Use established technical terms and copy identifiers exactly. Explain
unfamiliar terms when readers first need them. Call the same thing by
the same name. If "it" could mean either the client or the server,
repeat the noun.

When responsibility matters, name the person or component that acts.
Put the action in the verb: "the parser validates the input" instead of
"the parser performs input validation." For a state or definition, "is"
may be the most precise verb.

Choose a verb that fits both its subject and its object. "Each fold
takes the line that closes it" is short and active, but the reader has
to guess what "takes" means. Say "Each fold includes the line with the
closing bracket."

If changing a word or two doesn't help, set the sentence aside and
explain the idea again.

- Before: "flash.nvim labels what a closed fold shows."
- After: "When a fold hides a match, flash.nvim puts the jump label at
  the start of the fold."

The first version never names the match or tells you where to look.

### Connect ideas

Start with familiar information. The end of a sentence is often a good
place to emphasize a new detail. That detail can become the subject of
the next sentence. Choose the voice that keeps the paragraph focused.
When several services handle a request, the passive voice can keep the
request as the subject.

Put the main point in the main clause. Keep subjects near their verbs
and modifiers near the words they qualify. When splitting a sentence
or making a list, preserve the logic. If one step depends on another,
say how. Distinguish what caused a failure from what happened just
before it.

### Revise for meaning

Read the draft back to yourself. Would you say it that way? A string
of fragments can sound as forced as a formal announcement. Cut empty
praise and sentences that merely announce or repeat the point. Check
titles and headings on their own.

Describe what something does before describing its limits. Use contrasts
to clarify a choice or explain a distinction. Don't invent a misconception
to correct.

Compare the revision with the original and the evidence. Keep meaningful
qualifications and check any details you added. Changing "the flag must
reset at midnight" to "the flag resets at midnight" turns a requirement
into a claim about what the software does.

Match the scope of the edit to the request. Preserve the author's voice
and leave good prose alone. Shorten a sentence only if the result is
clearer.

Use em dashes sparingly. A period or a colon usually does the job.
Use ASCII in files meant to be edited by hand. Non-ASCII characters are
fine in published prose or when needed for meaning or accuracy.

### Document co-authoring

Use the `doc-coauthoring` skill only when you and the user need to settle
major questions together about a document's purpose, scope, content,
structure, or emphasis. If those decisions are clear, write or edit the
document directly, regardless of length.
