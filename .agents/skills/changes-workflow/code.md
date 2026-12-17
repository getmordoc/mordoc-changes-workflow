# Writing code

These rules are for the code the task adds or changes. They aren't a reason to change other code. Where the repository does something differently, follow the repository.

- Fix the cause of a problem, not only the symptom.
- Don't use workarounds, and don't hide problems or errors.
- If the problem also occurs elsewhere, say where. Don't fix it there.
- If you're not sure how to fix something properly, ask first.
- If it's unclear what the code should do, ask instead of guessing.
- Build only what was asked. Propose anything extra separately.
- Reuse code that already does the job. Don't copy it: share one function.
- Name things in code with the words the spec uses.
- Write comments that explain why the code is this way, not what it does.

| Instead of | Write |
|---|---|
| `check()` prints a problem and returns `false` | `findBrokenLinks()` returns the broken links, and the caller adds them to the report |
| `if (path.includes(' '))` in two files | `isValidPagePath(path)`, in one module, used by both |
