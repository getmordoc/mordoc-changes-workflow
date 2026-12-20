# Writing the documents

These rules apply to `proposal.md`, `problem.md`, `spec.md`, `plan.md`, `qa.md` and `tasks.md`.

## Templates

Each document has a template. The template explains what belongs in each section and why.

1. Copy the template for the document from `.changes-workflow/templates/`.
2. Replace each instruction between `<` and `>` with your own text. The first instruction explains the purpose of the document. Read it, then remove it.
3. Keep the sections in the same order. Don't add sections. If information doesn't fit in any section, propose a change to the template.

When you mention a change, use its folder name, such as `feat-pdf-export`. Don't link to it.

## The technical plan

`plan.md` is an overview of how the change is built, for people such as a product owner. They should understand how the change is built without reading the tasks.

- Start with an overview of the whole change in a few sentences.
- Write one section for each repository that the change touches. Summarize at a high level what is built there, without a list of steps, such as "The tests follow the same approach as in the mordoc repository." End the section with one sentence that says in what order the parts are built, and why when that matters. This order is the order of the tasks.
- Write down only the decisions that set the direction of the change. If there are none, write "None".
- Link to a system design, such as a diagram or a design document, if the change has one.
- Don't name files, functions, settings or tests, and don't write detailed technical decisions. These belong in `tasks.md`. How the change is proven belongs in `qa.md`.

## Tasks

A task is a logical step in the implementation. It builds on the tasks before it and adds behavior that can be validated on its own. For example: first read and parse the content files, then check the content of each file, then report the problems in the build.

- Propose the tasks. The user decides on their number and order in the review of stage 2.
- Most changes have one to four tasks. One task for the whole change is fine, such as for a small change. Split a change into several tasks only when each task adds behavior of its own, and when that helps to validate each step, to build a risky part first, or to follow the progress.
- Don't split tasks by file or by tool. For example, adding one workflow file and changing another are one task when together they make the tests run on GitHub.
- After each task, the code must work and be testable. If two pieces of code depend on each other to work, such as a new function and the code that calls it, put them in the same task.
- The title says what the system can do after the task, not which files change.
- List the concrete things to build, such as the files, the functions and the tests.
- Name the acceptance criteria whose checks in `qa.md` prove the task. Every acceptance criterion in `qa.md` is named by at least one task. Together, the tasks implement every functional requirement, non-functional requirement and acceptance criterion of the specification.
- Write the detailed technical decisions in the section "Decisions" at the end of `tasks.md`, each with its reason and the task it applies to.
- A check that only proves that other code works, such as a run against broken input that must fail, belongs to the task whose code it proves. It is not a task of its own.
- A check that can only run after the branch is pushed, such as a check on the pull request or a release, is named by the last task. Write its result when it has run.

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
