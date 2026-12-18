# mordoc-changes-workflow

mordoc-changes-workflow is a simple workflow for building software with AI agents. Every change starts with a few short documents, and agents plan, build and review the change from those documents.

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
plan.md                     what must be built, and the technical decisions
  │
  ▼
qa.md + tasks.md            the test plan and the tasks for each repository
  │
  ▼
build                       one task at a time, each approved before it is built
  │
  ▼
test                        run every check in qa.md and put the results in the pull request
  │
  ▼
review                      findings go back to the build step
  │
  ▼
sign-off                    no findings left
```

## Where the documents live

Each change gets its own folder in the **store**. The store is the git repository that holds the change documents.

```
changes/feat-short-name/
├── proposal.md     what we want and why
├── problem.md      what is broken, how to reproduce it, and why
├── spec.md         the requirements and acceptance criteria
├── plan.md         what must be built, and the technical decisions
└── web-app/        one folder for each repository the change touches
    ├── qa.md       how to test the change in web-app
    └── tasks.md    the tasks for web-app, in order
```

Only the change documents are committed to git. The workflow's other files stay on your machine:

```
.changes-workflow/config.yml        where the store is, and the name of this repository
.changes-workflow/repositories.yml  only in the store: the local folder of each repository
.changes-workflow/templates/        templates for the documents
.agents/skills/changes-workflow/    the rules for the agent
AGENTS.md                           a short note that points the agent to the rules
```

## Single-repository setup

Use this when you have one repository. The change documents go in a `changes/` folder in that repository.

```bash
git clone https://github.com/getmordoc/mordoc-changes-workflow.git
cd mordoc-changes-workflow
./install.sh --repo /path/to/repo
```

Make sure your agent has access to the repository.

## Multi-repository setup

Use this when one change can touch several repositories. The change documents go in one store. The store can be a separate repository, or one of your code repositories that is set up as its own store. Install the workflow in each repository with the same `--store` option:

```bash
git clone https://github.com/getmordoc/mordoc-changes-workflow.git
cd mordoc-changes-workflow
./install.sh --repo /path/to/web-app --store /path/to/my-changes-store
./install.sh --repo /path/to/api     --store /path/to/my-changes-store
```

The install script also sets up the store, so you can run an agent there too.

Make sure your agent has access to both the repository and the store's `changes/` folder. When it plans a change in the store, it also needs access to the repositories that the change touches.

## How the repositories are linked

Each repository's `config.yml` points to the store. The store's `repositories.yml` points back to the local folder of each repository. The install script adds a repository to that file when you install it with `--store`. Paths are relative to the store, and the file isn't committed. You may edit it, for example to use an absolute path. The install script keeps your changes.

For example, when `mordoc` is its own store and `mordoc-docs` uses it:

```
~/dev/mordoc/.changes-workflow/config.yml        ~/dev/mordoc-docs/.changes-workflow/config.yml
store: "changes"                                 store: "../mordoc/changes"
repository: "mordoc"                             repository: "mordoc-docs"

~/dev/mordoc/.changes-workflow/repositories.yml
mordoc: "."
mordoc-docs: "../mordoc-docs"
```

An agent in the store looks up a repository's folder in `repositories.yml`, so it can read the code before it writes the plan, `qa.md` and `tasks.md`. An agent in `mordoc-docs` follows `store` to the store and finds the other repositories in the same file.

If you move a repository, install it again with the same `--store`. The script updates its path and prints a warning. Repository names come from folder names, so the script refuses to add a folder whose name `repositories.yml` already uses for another folder that still exists.

## Starting a change

1. Start your agent in the store. In the single-repository setup, the store is your repository.
2. Tell it what you want, for example "a proposal for exporting to PDF" or "a problem: login fails after a password reset".

If the type or the short name is missing, the agent asks for it. After asking you, it creates a branch with the change's name, such as `feat-pdf-export`. It then writes `proposal.md` or `problem.md`, followed by `spec.md`, and asks you to approve each document before it writes the next one. Finally, it writes `plan.md`, and then `qa.md` and `tasks.md` for each repository.

## Building a change

1. In the store, check out the change's branch.
2. Start your agent in the repository you want to work on.
3. Tell it the name of the change, for example `feat-short-name`.

The agent reads the change documents and the `qa.md` and `tasks.md` for its repository, and creates the change's branch in that repository after asking you. It then builds one task at a time and asks for your approval before each task.

## Updating

Run `install.sh` again with the same options. It overwrites its own files without asking. These are `config.yml`, the rules and the templates. It keeps `repositories.yml`, and only adds or updates the line for the repository that you install. To make a change that lasts, make it in the `scaffold/` folder of mordoc-changes-workflow, not in an installed copy.

## What the install script does

The script copies its files from the `scaffold/` folder. It doesn't copy anything from the root of mordoc-changes-workflow. The `scaffold/` folder has two layers, and each has the same layout as an installed repository:

- `scaffold/repository/` goes into every repository. Its `config.yml` is a template: the script fills in the store's path and the repository's name.
- `scaffold/store/` goes on top of it in a store, which is any repository that you install without `--store`. It holds the starting `repositories.yml`.

In each repository, the script:

- Creates `.changes-workflow/` with `config.yml` and the templates.
- In a store, creates `.changes-workflow/repositories.yml` if it doesn't exist yet. When you install a repository with `--store`, it adds that repository to the store's `repositories.yml`.
- Copies the agent rules to `.agents/skills/changes-workflow/` and links them from `.claude/skills/` for Claude Code.
- Adds a short block to `AGENTS.md`, and makes `CLAUDE.md` load `AGENTS.md`. It creates these files if they don't exist, and keeps the rest of their content if they do.
- Adds everything it creates to `.git/info/exclude`, so git ignores it. If your repository already commits `AGENTS.md` or `CLAUDE.md`, the block that the script adds to `AGENTS.md` and the line that it adds to `CLAUDE.md` show up as changes in git.

## Working on mordoc-changes-workflow

The files that the install script copies are in `scaffold/repository/` and `scaffold/store/`. Edit them there.

To use the workflow for changes to this repository, install it into the repository itself:

```bash
./install.sh --repo .
```

As in any other repository, git ignores the installed copies in `.agents/`, `.claude/` and `.changes-workflow/`. The change documents go in a `changes/` folder in this repository.

## Tests

```bash
tests/install.sh
```

This command runs the install script in temporary repositories and checks the result.
