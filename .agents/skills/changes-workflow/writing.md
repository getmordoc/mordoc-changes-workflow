# Writing the documents

How to write `proposal.md` or `problem.md`, `spec.md`, `plan.md`, `qa.md` and `tasks.md`.

## Templates

The template says what goes where, and why.

1. Copy the document's template from `.changes-workflow/templates/`.
2. Replace each instruction between `<` and `>` with your text, as the instruction says. The first one says what the document is for: read it, and remove it.
3. Keep the sections in their order, and don't add any. If something doesn't fit in a section, propose a change to the template.

Refer to a change by its folder name, such as `feat-pdf-export`. Don't link to it.

## Style

- Write plain English in short sentences that say who or what does something: "The build stops", not "Stopping of the build".
- Be exact: say what happens, when and where, and name what it happens to, such as the page, the button or the error. Don't write "the rules" or "correctly" without saying which or how.
- Put one thing in each item. An item may refer to another by its number, such as FR-002, but must still be clear on its own.
- Use the same word for the same thing in all documents.
- Leave out introductions, repetition and filler. If a shorter sentence is less clear, keep the longer one.

| Instead of | Write |
|---|---|
| Errors are shown. | The author sees an error when a link leads to no page. |
| Paths are handled correctly. | A link finds its page in any letter case: `/Guide` leads to `/guide`. |
| The build is fast. | A site of 500 pages builds within 10 seconds on the CI server. |
| Apply the rules in the preview after a page is saved. | When the author saves a page in the preview, print an error, with the file and line, for each link that leads to no page. |
