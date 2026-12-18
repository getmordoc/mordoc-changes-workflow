# Workflow

A change goes through six steps. Start a step only when the step before it is approved.

These rules apply to every step:

- If an approved document has to change, stop and ask the user.
- Ask the user before you create a branch.
- Don't commit without permission.

## 1. Specify

Work in the store, on the branch with the change's name. If that branch doesn't exist yet, ask the user for permission to create it, and then create it from the store's default branch.

If the user didn't give the type, the short name or the goal of the change, ask for them. Don't write code in this step.

Write the documents as [writing.md](writing.md) describes. Get each document approved before you write the next one. Which documents you write depends on the type of change.

### A proposal: feat, refactor, perf, test, docs or chore

We want something new or different. Write these documents:

1. `proposal.md`: what the change is, and why it is worth doing.
2. `spec.md`: what the system must do when the change is done.

### A problem: fix

Something goes wrong, such as a bug. First find out what goes wrong, and reproduce it. Then find the cause in the code. You may add logging or make other temporary changes to find the cause, but don't fix the problem in this step. When you are done, remove all temporary changes. Nothing from this step goes into a pull request.

Write these documents:

1. `problem.md`:
   - Reproduce the problem. Write down the steps you followed and what you saw. If you can't reproduce it, stop and tell the user.
   - Find the cause in the code. Check that the cause explains every symptom you saw. If it explains only some of them, keep looking. If you can't find the cause, write down what you checked, and stop. A fix can't be planned without a cause.
   - Decide the severity and the priority, based on the symptoms and the cause.
2. `spec.md`: how the system must work when the problem is fixed.

## 2. Technical plan

Work in the store. Find the folder of each repository that the change touches as [SKILL.md](SKILL.md) describes, and read its code before you write the documents for it. Write the documents as [writing.md](writing.md) describes. Get each document approved before you write the next one.

1. `plan.md`: what must be built, and the technical decisions. Check that every repository in the plan is in the store's `repositories.yml` and has the workflow installed, which means its folder has `.changes-workflow/config.yml`. If a repository doesn't, stop and tell the user.
2. `qa.md` and `tasks.md` for each repository. Put them in `<change>/<repository>/`. Plan the tests as [testing.md](testing.md) describes, with the test framework and folders that the repository already uses.

## 3. Build

Work in the repository you were started in, on the branch with the change's name. If that branch doesn't exist yet, ask the user for permission to create it, and then create it from the repository's default branch.

Build one task at a time:

1. Read the change documents: `proposal.md` or `problem.md`, `spec.md` and `plan.md`. Also read this repository's `qa.md` and `tasks.md`.
2. Ask the user whether all documents are approved, unless they already told you. Don't build anything until they are.
3. Take the task the user gave you. If they didn't give one, take the first task in `tasks.md` that isn't ticked off. Also read the tasks that come after it.
4. Explain the change you will make, and wait for approval.
5. Build the task. Make sure it works with the existing code and with the tasks that come after it. Follow `plan.md`, [code.md](code.md) and [testing.md](testing.md). For a problem, fix the cause that `problem.md` names.
6. Run the new tests and all existing tests. Only report a test as passed if it actually ran.
7. Tick the task off in `tasks.md` in the store. Report the files you changed, the test results and any open issues.

If you can't build the task without deviating from the approved plan, stop and propose a change to the plan.

## 4. Test

When all tasks are built, run every check in `qa.md`. Ask the user before you open the pull request.

In the pull request:

- Put the test results under the **Tests** heading. Say which checks didn't run, and why.
- Describe any deviations from the plan and any remaining risks.
- Say where this repository's change documents are, such as `my-changes-store/changes/feat-short-name/web-app`. Write it as plain text, not as a link.

## 5. Review

The reviewer should preferably be someone who didn't build the change. As the reviewer, read all of the change's documents and the code on the change's branch in each repository. Check these points:

- **Coverage:** Every functional requirement is covered in the plan and has at least one task. Every task is ticked off and built. Every acceptance criterion has a check in `qa.md`. That check ran, and its result is in the pull request.
- **Plan:** The code does what the spec and the plan say, and nothing more. The decisions in the plan are followed. Every deviation from the plan was approved.
- **Code:** The new and changed code follows [code.md](code.md). Only report a problem in existing code if the change makes it worse.
- **Tests:** The tests follow [testing.md](testing.md), and they pass.
- **Documents:** The documents follow [writing.md](writing.md). Documentation and examples that the change affects are updated.

List each finding, with the most important one first. For each finding, say:

- where it is: the file and line, or the document and the ID
- what is wrong, and why

If there are no findings, say so. Don't fix anything during the review.

## 6. Sign-off

Fix each finding as described in step 3, Build. The fix is then reviewed again. The change is signed off when the review has no findings left.
