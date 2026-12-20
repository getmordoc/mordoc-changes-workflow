---
name: changes-workflow
description: Specify, plan, build, test and review a small change with a few short documents: a proposal or a problem, a specification, a technical plan, a QA plan and a task list. Use this skill when you start, specify, plan, build or review a feature, bug fix or refactoring that has a change folder.
---

# Changes workflow

## Where things are

The store is the git repository that holds the change documents. Each repository that uses this workflow has a `.changes-workflow/` folder in its root. It contains:

- `config.yml`, with these settings:
  - `store`: the path to the `changes/` folder in the store, which holds all changes.
  - `repository`: the name of this repository. Each change has a subfolder with this name.
- `templates/`: the templates for the change documents.
- `repositories.yml`: only in the store. It links the name of each repository that uses the store to the repository's local folder, such as `mordoc-docs: "../mordoc-docs"`. A relative path starts at the store's root folder.

If the repository has no `.changes-workflow/` folder, it doesn't use this workflow. Stop and tell the user to install the workflow first.

To find the folder of another repository, open the store's `repositories.yml`. It is in the `.changes-workflow/` folder next to the `changes/` folder that `store` points to. Look up the repository's name there. If the name is missing, or its folder doesn't exist, ask the user where the repository is. Don't search for it.

Each change has its own folder in the store:

```
<store>/feat-short-name/
├── proposal.md     what we want and why
├── problem.md      what is broken, how to reproduce it, and why
├── spec.md         the requirements and acceptance criteria
├── plan.md         an overview of how the change is built, and the decisions
└── <repository>/   one folder for each repository the change touches
    ├── qa.md       how to test the change in that repository
    └── tasks.md    the tasks for that repository, with the details of what to build
```

## Types of change

A change is either a proposal or a problem.

A **proposal** is something new or different that we want. It starts with `proposal.md`. Its type is one of these:

- `feat`: a new feature
- `refactor`: the code is restructured, and the behavior stays the same
- `perf`: the code becomes faster or uses less memory, and the behavior stays the same
- `test`: only tests change
- `docs`: only documentation changes
- `chore`: maintenance, such as tools or dependencies

A **problem** is something that goes wrong. It starts with `problem.md`. Its type is:

- `fix`: a bug fix

## Names

The change folder is named `<type>-<short-name>`, such as `feat-pdf-export`. The change's branch in the store and in each repository has the same name as the folder.

## When the change folder doesn't exist

- When you specify a new change, create its folder and create its documents from the templates.
- When you build or review a change, don't create the folder. Tell the user that the folder is missing. This usually means that the store has another branch checked out.

## How to work

- The stages from specification to sign-off: [workflow.md](workflow.md)
- How to write the documents: [writing.md](writing.md)
- How to write code: [code.md](code.md)
- How to write tests: [testing.md](testing.md)
