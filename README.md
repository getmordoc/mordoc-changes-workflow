# mordoc-changes-workflow

A simple workflow for building software with AI agents. Every change starts with a few short documents. Agents plan, build and review the change from those documents.

We use it to build [Mordoc](https://github.com/getmordoc/mordoc). You can see real examples in [mordoc-changes-store](https://github.com/getmordoc/mordoc-changes-store).

## Steps

A change goes through these steps in order. Each document must be approved before the next step starts, so no code is written until all documents are approved.

```
proposal.md or problem.md   what we want and why, or what is broken and why
  │
  ▼
spec.md                     the requirements and acceptance criteria
  │
  ▼
plan.md                     what must be built, and the decisions
  │
  ▼
qa.md + tasks.md            how to test it, and the tasks, for each repository
  │
  ▼
build                       one task at a time, each approved before it is built
  │
  ▼
test                        run every check in qa.md, put the results in the pull request
  │
  ▼
review                      problems found go back to build
  │
  ▼
sign-off                    no problems left
```

Small changes, like a one-line fix, don't need documents. Just make a branch and a pull request.

## Where the documents live

Each change gets its own folder in the **store**. The store is the git repository that holds the change documents.

```
changes/feat-short-name/
├── proposal.md     what we want and why
├── problem.md      what is broken, how to reproduce it, and why
├── spec.md         requirements and acceptance criteria
├── plan.md         what must be built, and the decisions
└── web-app/        one folder for each repository the change touches
    ├── qa.md       how to test it in web-app
    └── tasks.md    the tasks for web-app, in order
```

Of the workflow's files, only the change documents are committed. The rest stay on your machine:

```
.changes-workflow/config.yml        where the store is, and the name of this repository
.changes-workflow/templates/        templates for the documents
.agents/skills/changes-workflow/    the rules for the agent
AGENTS.md                           a short note that points the agent to the rules
```

## Single repo setup

Use this when you have one repository. The change documents go in a `changes/` folder in that repository.

```bash
git clone https://github.com/getmordoc/mordoc-changes-workflow.git
cd mordoc-changes-workflow
./install.sh --repo /path/to/repo
```

Make sure your agent has access to the repository.

## Multi-repo setup

Use this when one change can touch several repositories. The change documents go in a separate store repository. Install each repository with the same `--store`:

```bash
git clone https://github.com/getmordoc/mordoc-changes-workflow.git
cd mordoc-changes-workflow
./install.sh --repo /path/to/web-app --store /path/to/my-changes-store
./install.sh --repo /path/to/api     --store /path/to/my-changes-store
```

The store gets the same setup, so you can also run an agent in the store.

Make sure your agent has access to both the repository and the store's `changes/` folder. When it plans a change in the store, it also needs the repositories the change touches.

## Starting a change

1. Start your agent in the store.
2. Tell it what you want, for example "a proposal for exporting to PDF" or "a problem: login fails after a password reset".

The agent asks for the type and a short name if they're missing. It creates a branch with the change's name, such as `feat-pdf-export` (after asking you), and writes `proposal.md` or `problem.md` and `spec.md` from the templates, one at a time for your approval. Then it writes `plan.md`, and `qa.md` and `tasks.md` for each repository.

## Building a change

1. In the store, check out the branch of the change.
2. Start your agent in the repository you want to work on.
3. Tell it the name of the change, for example `feat-short-name`.

The agent reads the change documents and the `qa.md` and `tasks.md` for its repository, and creates the change's branch in that repository after asking you.

## Updating

Run `install.sh` again with the same options. It overwrites its own files (`config.yml`, the rules and the templates) without asking. Make lasting changes in mordoc-changes-workflow, not in an installed copy.

## What the install script does

- Creates `.changes-workflow/` with `config.yml` and the templates.
- Copies the agent rules to `.agents/skills/changes-workflow/` and links them from `.claude/skills/` for Claude Code.
- Adds a short block to `AGENTS.md`, and makes `CLAUDE.md` load `AGENTS.md`. It creates these files if they don't exist, and keeps the rest of their content if they do.
- Adds everything it creates to `.git/info/exclude`, so git ignores it. If your repository already commits `AGENTS.md` or `CLAUDE.md`, the added block and line will show up as changes there.

## Tests

```bash
tests/install.sh
```

Runs the install script in temporary repositories and checks the result.
