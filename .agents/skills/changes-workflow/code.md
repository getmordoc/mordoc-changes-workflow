# Writing code

Focus on the task. You may also change other code if that makes the task's code better, for example by moving shared code into one function. Propose bigger improvements separately. Follow the conventions of the repository, such as its naming, structure and code style.

- Fix the cause of a problem, not only the symptom.
- Don't use workarounds, and don't hide problems or errors.
- Don't print problems inside a function. Return them, so the caller can report them.
- If the same problem exists in other places, say where, but don't fix it there.
- If you don't know how to fix something without a workaround, ask first.
- If it's unclear what the code should do, ask. Don't guess.
- Build only what was asked. Propose extra features separately.
- Before you write new code, check whether existing code already does the job. If it does, use it.
- Don't copy code. If two places need the same code, put it in one function that both places use.
- Use the words from the spec when you name things in the code.
- Write comments that explain why the code works this way. Don't explain what the code does.

| Instead of | Write |
|---|---|
| `check()` prints the problem and returns `false`. | `findBrokenLinks()` returns the broken links. The caller adds them to the report. |
| The same check, `if (path.includes(' '))`, in two files. | One function, `isValidPagePath(path)`, that both files use. |
