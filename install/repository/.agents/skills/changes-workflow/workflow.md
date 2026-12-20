# Workflow

A change goes through five stages. The user reviews the change three times: the specification before stage 2, the technical plan before stage 3, and the pull request in stage 4. Stages 2 and 3 start only when the user has approved the documents of the stage before. Between these reviews, you work without asking, except in the cases that the stages describe.

These rules apply to every stage:

- If an approved document has to change, stop and ask the user. A factual mistake that doesn't change what the system must do, such as a wrong list of files, is the exception: fix it and report it.
- Ask the user before you create a branch, push a branch or open a pull request.
- Don't commit without permission. The commits of stage 3 are the exception: the user's approval in stage 2 allows them.

## 1. Specification

Work in the store, on the branch with the change's name. If that branch doesn't exist yet, ask the user for permission to create it, and then create it from the store's default branch.

If the user didn't give the type, the short name or the goal of the change, ask for them. Don't write code in this stage.

Write the documents as [writing.md](writing.md) describes. Which documents you write depends on the type of change. When both documents are written, ask the user to review them together. If the user's answer changes one of them, also update the other one before you ask again. Start stage 2 only when the user has approved both.

### A proposal: feat, refactor, perf, test, docs or chore

We want something new or different. Write these documents:

1. `proposal.md`: what the change is, and why it is worth doing.
2. `spec.md`: what the system must do when the change is done.

### A problem: fix

Something goes wrong, such as a bug. First find out what goes wrong, and reproduce it. Then find the cause in the code. You may add logging or make other temporary changes to find the cause, but don't fix the problem in this stage. When you are done, remove all temporary changes. Nothing from this stage goes into a pull request.

Write these documents:

1. `problem.md`:
   - Reproduce the problem. Write down the steps you followed and what you saw. If you can't reproduce it, stop and tell the user.
   - Find the cause in the code. Check that the cause explains every symptom you saw. If it explains only some of them, keep looking. If you can't find the cause, write down what you checked, and stop. A fix can't be planned without a cause.
   - Decide the severity and the priority, based on the symptoms and the cause.
2. `spec.md`: how the system must work when the problem is fixed.

## 2. Technical plan

Work in the store. Find the folder of each repository that the change touches as [SKILL.md](SKILL.md) describes, and read its code before you write the documents for it. Write the documents as [writing.md](writing.md) describes.

1. `plan.md`: an overview of how the change is built, for people to read, with a section for each repository and the decisions that set the direction. Check that every repository in the plan is in the store's `repositories.yml` and has the workflow installed, which means its folder has `.changes-workflow/config.yml`. If a repository doesn't, stop and tell the user.
2. `qa.md` and `tasks.md` for each repository. Put them in `<change>/<repository>/`. Plan the tests as [testing.md](testing.md) describes, with the test framework and folders that the repository already uses. Propose the tasks as [writing.md](writing.md) describes. If the user already said how to split the change, such as into one task or into certain layers in a certain order, follow that.

When all documents are written, ask the user to review them together. In this review, the user decides on the number and the order of the tasks, and can mark a task with `[pause]`. If the user's answer changes one document, also update the documents that depend on it before you ask again. For example, a new decision in `plan.md` can change a task. Start stage 3 only when the user has approved all documents of this stage.

## 3. Build

Work in the repository you were started in, on the branch with the change's name. If that branch doesn't exist yet, ask the user for permission to create it, and then create it from the repository's default branch.

Before you build:

1. Read the change documents: `proposal.md` or `problem.md`, `spec.md` and `plan.md`. Also read this repository's `qa.md` and `tasks.md`.
2. Ask the user whether all documents are approved, unless they already told you. Don't build anything until they are.

Then build all tasks in the order of `tasks.md`, starting with the first task that isn't ticked off. If the user named one task, build only that task. Don't explain a task or ask for approval before you build it: the user approved what to build in stage 2. For each task:

1. Build the task. Make sure it works with the existing code and with the tasks that come after it. Follow `plan.md`, the decisions in `tasks.md`, [code.md](code.md) and [testing.md](testing.md). For a problem, fix the cause that `problem.md` names. You may change code of an earlier task when this task shows that it must change.
2. Run the new tests and all existing tests. Only report a test as passed if it actually ran.
3. Run the checks in `qa.md` for the acceptance criteria that the task names. If the task names none, such as in a `tasks.md` written before tasks named their checks, choose the checks in `qa.md` that belong to the task's functional requirements, and say which ones you chose.
4. If a test or a check fails and the fix fits the task and the plan, fix it and run the tests and checks again.
5. Write the result of each check under the task in `tasks.md` in the store. Also write which checks didn't run, and why.
6. When the tests and the checks pass, tick the task off and commit, without asking:
   - In the repository, commit the task on the change's branch, with the task's title as the message, such as "Check the content of each file".
   - In the store, commit the ticked-off task and its results on the change's branch.
   - Never commit a task whose tests or checks fail. A fix to the code of an earlier task is a new commit: don't change commits that already exist. Don't push.
7. If the task is marked `[pause]`, report the results of its checks and wait until the user tells you to continue. Otherwise, start the next task without waiting.

You may merge tasks or change their order when the plan stays the same. Report it, and update the sentence about the order in `plan.md` so that it matches `tasks.md`.

While you build, stop and ask the user only in these cases:

- You can't build a task without deviating from the plan. Propose a change to the plan.
- A check gives a different result than `qa.md` expects.
- A decision comes up that neither `plan.md` nor `tasks.md` makes, and that changes what is built, such as adding a dependency that they don't name.
- A test fails, and you can't find the cause or can't fix it within the task.
- An approved document contains a factual mistake that changes what the system must do.

### When all tasks are built

When all tasks of the repository are built, check the whole change before you ask to open the pull request:

1. Run every check in `qa.md` once more, including the checks of the earlier tasks.
2. Review your own work with the points of stage 4, Review. Fix a finding when the fix fits the plan, and test, check and commit the fix in the same way as a task. Otherwise, stop and ask the user.
3. Report the changed files, the results of the tests and checks of each task, the deviations from the plan, the mistakes you fixed in the documents, and the findings of your own review that remain. Then ask the user before you push and open the pull request.

When the pull request is open, run the checks that need it, such as a check that runs on the pull request, and add their results to `tasks.md` and the pull request.

In the pull request:

- Put the results of the tests and checks of each task under the **Tests** heading. Say which checks didn't run, and why.
- Describe any deviations from the plan, the mistakes you fixed in the documents, the findings of your own review that remain, and any remaining risks.
- Say where this repository's change documents are, such as `my-changes-store/changes/feat-short-name/web-app`. Write it as plain text, not as a link.

## 4. Review

The reviewer should preferably be someone who didn't build the change. As the reviewer, read all of the change's documents and the code on the change's branch in each repository. Check these points:

- **Coverage:** Together, the tasks implement every functional requirement, non-functional requirement and acceptance criterion. Every task is ticked off and built. Every acceptance criterion has a check in `qa.md`. That check ran, and its result is in the pull request.
- **Plan:** The code does what the spec and the plan say, and nothing more. The decisions in `plan.md` and `tasks.md` are followed. Every deviation from the plan was approved.
- **Code:** The new and changed code follows [code.md](code.md). Only report a problem in existing code if the change makes it worse.
- **Tests:** The tests follow [testing.md](testing.md), and they pass.
- **Documents:** The documents follow [writing.md](writing.md). Documentation and examples that the change affects are updated.

List each finding, with the most important one first. For each finding, say:

- where it is: the file and line, or the document and the ID
- what is wrong, and why

If there are no findings, say so. Don't fix anything during the review.

## 5. Sign-off

Fix each finding as described in stage 3, Build. The fix is then reviewed again. The change is signed off when the review has no findings left.
