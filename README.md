# mordoc-changes-workflow

mordoc-changes-workflow is a simple workflow for building software with AI agents. Every change starts with a few short documents, and agents plan, build and review the change from those documents.

We use it to build [Mordoc](https://github.com/getmordoc/mordoc). You can see real examples in [mordoc-changes-store](https://github.com/getmordoc/mordoc-changes-store).

## Stages

A change goes through five stages in order: specification, technical plan, build, review and sign-off. You review the change three times: at the end of the specification, at the end of the technical plan, and in the review stage. Between these reviews, the agent works without asking you.

```
1. Specification
  │
  ▼
2. Technical plan
  │
  ▼
3. Build
  │
  ▼
4. Review
  │
  ▼
5. Sign-off
```

### 1. Specification

The agent writes down what the change does and why. A proposal describes something new that we want, and a problem describes something that is broken. The specification lists the requirements and the acceptance criteria. You review both documents before the agent plans how to build the change.

### 2. Technical plan

The agent writes a short overview of how the change is built in each repository. For each repository, it also writes the tasks to build and the checks that prove the acceptance criteria. You review these documents, and you decide on the number and the order of the tasks.

### 3. Build

The agent builds the tasks in order. After each task, it runs the tests and the checks, writes down the results and commits the task. It stops and asks you when the work deviates from the plan or when it can't fix a failed check. At the end, it runs every check again, reviews its own work and asks you before it opens the pull request.

### 4. Review

You review the documents and the code in the pull request. The agent fixes your findings as it does in the build stage, and you review the fixes again.

### 5. Sign-off

The change is signed off when the review has no findings left.

## Where the documents live

Each change gets its own folder in the **store**. The store is the git repository that holds the change documents.

```
changes/feat-short-name/
├── proposal.md     what we want and why
├── problem.md      what is broken, how to reproduce it, and why
├── spec.md         the requirements and acceptance criteria
├── plan.md         an overview of how the change is built, and the decisions
└── web-app/        one folder for each repository the change touches
    ├── qa.md       how to test the change in web-app
    └── tasks.md    the tasks for web-app, in order, with the details of what to build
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

Make sure your agent has access to both the repository and the store. When it plans a change in the store, it also needs access to the repositories that the change touches.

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

If you move a repository, install it again with the same `--store`. The script updates its path and prints a warning. Repository names come from folder names, so two folders can have the same name. If another folder that still exists already uses the same name in `repositories.yml`, the script stops with an error.

## Starting a change

1. Start your agent in the store. In the single-repository setup, the store is your repository.
2. Tell it what you want, for example "a proposal for exporting to PDF" or "a problem: login fails after a password reset".

If the type or the short name is missing, the agent asks for it. After asking you, it creates a branch with the change's name, such as `feat-pdf-export`. It then writes `proposal.md` or `problem.md`, followed by `spec.md`, and asks you to review both together. For a problem, it first reproduces the problem and finds its cause.

When you have approved them, the agent writes `plan.md`, and then `qa.md` and `tasks.md` for each repository, and asks you to review them together. `plan.md` is a short overview. It says what is built in each repository, in what order, and which decisions set the direction of the change. `tasks.md` holds the details. Each task is a logical step, such as "check the content of each file", and names the checks in `qa.md` that prove it. Most changes have one to four tasks. In this review you decide on the number and the order of the tasks, and you can mark a task with `[pause]` to make the agent stop after it.

## Building a change

1. In the store, check out the change's branch.
2. Start your agent in the repository you want to work on.
3. Tell it the name of the change, for example `feat-short-name`.

The agent reads the change documents and the `qa.md` and `tasks.md` for its repository, and creates the change's branch in that repository after asking you. It then builds all tasks in order, without asking for approval before each task. After each task, it runs the tests and the checks in `qa.md` that the task names, writes their results in `tasks.md`, and commits the task when they pass. It doesn't push.

The agent stops and asks you only in the cases that its rules list for the build, such as a deviation from the plan or a check with an unexpected result, and after a task that you marked with `[pause]`. When all tasks are built, it runs every check once more, reviews its own work, and asks you before it pushes and opens the pull request. You then review the pull request.

## Updating

Run `install.sh` again with the same options. It overwrites its own files without asking. These are `config.yml`, the rules and the templates. It keeps `repositories.yml`, and only adds or updates the line for the repository that you install. To make a change that lasts, make it in the `install/` folder of mordoc-changes-workflow, not in an installed copy.

## What the install script does

The script copies its files from the `install/` folder. It doesn't copy anything from the root of mordoc-changes-workflow. The `install/` folder has two layers, and each has the same layout as an installed repository:

- `install/repository/` goes into every repository. Its `config.yml` is a template: the script fills in the store's path and the repository's name.
- `install/store/` goes on top of it in a store, which is any repository that you install without `--store`. It holds the starting `repositories.yml`.

In every repository, the script:

- Creates `.changes-workflow/` with `config.yml` and the templates.
- Copies the agent rules to `.agents/skills/changes-workflow/` and links them from `.claude/skills/` for Claude Code.
- Adds a short block to `AGENTS.md`, and makes `CLAUDE.md` load `AGENTS.md`. It creates these files if they don't exist, and keeps the rest of their content if they do.
- Adds everything it creates to `.git/info/exclude`, so git ignores it. If your repository already commits `AGENTS.md` or `CLAUDE.md`, git shows the changes that the script makes to them.

In a store, the script also:

- Creates `.changes-workflow/repositories.yml` if it doesn't exist yet, and adds the store itself to it.
- Adds each repository that you install with `--store` to that file.

## Working on mordoc-changes-workflow

The files that the install script copies are in `install/repository/` and `install/store/`. Edit them there.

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
