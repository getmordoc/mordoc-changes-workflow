---
name: changes-workflow
description: Specify, plan, build, test and review a small change with a few short documents - a proposal or problem, a specification, a technical plan, a QA plan and tasks. Use this skill when you start, specify, plan, build or review a feature, bug fix or refactoring that has a change folder.
---

# Changes workflow

## Where things are

Each repository that uses this workflow has a `.changes-workflow/` folder in its root. It contains:

- `config.yml`, with two settings:
  - `store`: the path to the `changes/` folder in the store. That folder holds all changes.
  - `repository`: the name of this repository. Each change has a subfolder with this name.
- `templates/`: the templates for the change documents.

If the repository has no `.changes-workflow/` folder, it doesn't use this workflow. Stop, and tell the user to install it first.

Each change has its own folder in the store:

```
<store>/feat-short-name/
├── proposal.md     what we want and why
├── problem.md      what is broken, how to reproduce it, and why
├── spec.md         the requirements and acceptance criteria
├── plan.md         what must be built, and the decisions
└── <repository>/   one folder for each repository the change touches
    ├── qa.md       how to test the change in that repository
    └── tasks.md    the tasks for that repository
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

The change folder is named `<type>-<short-name>`, such as `feat-pdf-export`. The branches in the store and in each repository have the same name.

## When the change folder doesn't exist

- When you specify a new change, create its folder. Create its documents from the templates.
- When you build or review a change, don't create the folder. Tell the user that it is missing. The store probably has another branch checked out.

## How to work

- The steps from specifying to sign-off: [workflow.md](workflow.md)
- How to write the documents: [writing.md](writing.md)
- How to write code: [code.md](code.md)
- How to write tests: [testing.md](testing.md)
