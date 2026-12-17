# Writing the documents

These rules apply to `proposal.md`, `problem.md`, `spec.md`, `plan.md`, `qa.md` and `tasks.md`.

## Templates

Each document has a template. The template says what goes in each section, and why.

1. Copy the template of the document from `.changes-workflow/templates/`.
2. Replace each instruction between `<` and `>` with your own text. The first instruction explains what the document is for. Read it, then remove it.
3. Keep the sections in the same order. Don't add sections. If something doesn't fit in any section, propose a change to the template.

When you mention a change, use its folder name, such as `feat-pdf-export`. Don't link to it.

## Tasks

- After each task, the code must work and be testable.
- If two pieces of code need each other to work, such as a new function and the code that calls it, put them in the same task.

## Style

1. Write full sentences. Each sentence says who does what. Write "The build stops", not "Stopping of the build".
2. Put one idea in each sentence. If a sentence has two ideas, make two sentences.
3. Choose clear over short. Leave out ideas the reader doesn't need, but keep the words that make an idea clear.
4. Use everyday words. Don't use jargon or shorthand when a common word works.
5. Be exact. Say what happens, when and where. Name the thing it happens to, such as the page, the button or the error. Don't write "the rules" or "correctly" without saying which rules, or how.
6. Put one thing in each list item. An item may refer to another item by its ID, such as FR-002. It must still be clear on its own.
7. Use the same word for the same thing in all documents.
8. Leave out introductions, repetition and filler.
9. Before you finish, read the text as someone who is new to the project. If you have to stop and think about what a sentence means, rewrite it.

| Instead of | Write |
|---|---|
| Errors are shown. | The author sees an error when a link points to a page that doesn't exist. |
| Paths are handled correctly. | A link works with any mix of upper and lower case: `/Guide` opens `/guide`. |
| The build is fast. | A site of 500 pages builds within 10 seconds on the CI server. |
| Apply the rules in the preview after a page is saved. | When the author saves a page in the preview, print an error for each link to a page that doesn't exist. The error names the file and the line. |
