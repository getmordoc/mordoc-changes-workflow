# Writing the documents

These rules apply to `proposal.md`, `problem.md`, `spec.md`, `plan.md`, `qa.md` and `tasks.md`.

## Templates

Each document has a template. The template explains what belongs in each section and why.

1. Copy the template for the document from `.changes-workflow/templates/`.
2. Replace each instruction between `<` and `>` with your own text. The first instruction explains the purpose of the document. Read it, then remove it.
3. Keep the sections in the same order. Don't add sections. If information doesn't fit in any section, propose a change to the template.

When you mention a change, use its folder name, such as `feat-pdf-export`. Don't link to it.

## Tasks

- After each task, the code must work and be testable.
- If two pieces of code depend on each other to work, such as a new function and the code that calls it, put them in the same task.

## Style

1. Write clear, natural and grammatically correct English. Use complete sentences that say who does what, including the articles and connecting words needed to make them read naturally. Write "The build stops", not "Stopping of the build".
2. Keep sentences focused. Combine closely related ideas when doing so improves readability. Split sentences when they become difficult to understand.
3. Be concise by removing unnecessary information, not by shortening sentence structures. Never sacrifice clarity or grammatical correctness for brevity.
4. Use simple, everyday words. Use technical terms when they are more precise than everyday words. Avoid unnecessary jargon and shorthand.
5. Be specific. Describe what happens, when and where. Name the relevant component, action or condition. Avoid vague expressions such as "the rules", "as needed" or "correctly" without explaining what they mean.
6. Keep each list item focused on one topic. Include the conditions and outcomes that belong to that topic. An item may refer to another item by its ID, such as FR-002, but must remain understandable on its own.
7. Use consistent terminology throughout all documents. Don't introduce synonyms for the same concept just to vary the wording.
8. Remove unnecessary introductions, explanations, repetition and filler. Keep the information that a reader needs to understand or check the document.
9. Before finishing, read the document as someone who is new to the project. Rewrite sentences that are unnatural, ambiguous or difficult to understand.

| Instead of | Write |
|---|---|
| Errors shown for invalid links. | The author sees an error when a link points to a page that doesn't exist. |
| Paths are handled correctly. | Links are case-insensitive. For example, `/Guide` opens `/guide`. |
| The build is fast. | A site of 500 pages builds within 10 seconds on the CI server. |
| On validation failure, abort and report. | If validation fails, stop the build and report the error. |
| Apply the rules in the preview after a page is saved. | When the author saves a page in the preview, print an error for each link to a page that doesn't exist. Each error includes the file name and line number. |
