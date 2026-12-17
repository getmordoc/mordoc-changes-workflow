---
name: changes-workflow
description: Specify a small change (proposal or problem, specification), plan it (technical plan, QA plan, tasks), build and test it one task at a time, or review it before merging. Use when starting, specifying, planning, building or reviewing a feature, bug fix or refactoring that is documented in a change folder.
---

# Changes workflow

## Where things are

`.changes-workflow/` at the repository root holds:

- `config.yml`:
  - `store`: the location of the store's `changes/` folder, which holds all changes.
  - `repository`: the name of this repository within a change.
- `templates/`: the templates for the change documents.

If there is no such folder, this repository doesn't use the workflow. Stop, and say that it must be installed first.

```
<store>/fix-short-name/
├── proposal.md     a change or something new, and why we want it
├── problem.md      what goes wrong, how to reproduce it, and its cause
├── spec.md         acceptance criteria and requirements
├── plan.md         what must be built, and the decisions
└── <repository>/   one per repository where the change is built
    ├── qa.md       how it is verified there
    └── tasks.md    the tasks built there
```

A change is either a proposal or a problem:

- **Proposal**: we want something new or different. It starts with `proposal.md`.
  - `feat`: something new
  - `refactor`: code restructured, behavior the same
  - `perf`: faster or lighter, behavior the same
  - `test`: tests only
  - `docs`: documentation only
  - `chore`: maintenance, such as tooling or dependencies
- **Problem**: something goes wrong. It starts with `problem.md`.
  - `fix`: a bug or a defect

The folder name is `<type>-<short-name>`, and it is also the branch name, in the store and in each repository.

- When building or reviewing, and the change folder doesn't exist: say so, and don't create it. The store may have another branch checked out.
- When specifying a new change: create the folder, and create its documents from the templates.

## How to work

- The steps of a change, from specifying to sign-off: [workflow.md](workflow.md)
- Writing the documents: [writing.md](writing.md)
- Writing code: [code.md](code.md)
- Writing tests: [testing.md](testing.md)
