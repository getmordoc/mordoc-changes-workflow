# Writing tests

Tests prove that the change works, and keep proving it when the code changes later. These rules are for the tests the task adds. Use the repository's test framework and layout, and write the kinds of tests that `qa.md` names.

## Functional tests: does the feature work?

Use the program the way a user does, and check what the user gets, such as the output, the written files or the answer. Don't depend on how the code works inside, so the test keeps passing when that code is rewritten. Write one for each acceptance criterion in this repository's `qa.md`.

## Unit tests: does this function do what it should?

Call one exported function or module, and check what it returns. Test the rules and edge cases here, such as an empty input or a limit. Unit tests reach them quickly. Don't test private functions, so the test breaks only when the function's behavior changes.

Test each case once: acceptance criteria with functional tests, the detailed cases of a rule with unit tests.

| Functional test | Unit test |
|---|---|
| Build a test site with a link to a missing page, and check that the build stops and prints the file and line. | `findBrokenLinks` with a link to `/Guide` and a page `/guide` returns no broken links. |

## Every test

- Its name says the behavior it checks, such as "a site with errors stops the build and lists every problem once", not "errors test". Together, the names describe what the system does.
- For a fix, the test follows the steps to reproduce the problem, and fails without the fix.
- If a test fails only sometimes, find the cause. Don't just run it again.
