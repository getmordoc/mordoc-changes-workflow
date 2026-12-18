# Writing tests

Tests prove that the change works and keep proving it when the code changes later. These rules apply to the tests that a task adds. Use the test framework and folder layout that the repository already uses. Write the kinds of tests that `qa.md` asks for.

## Functional tests: does the feature work?

Use the program the way a user does. Check what the user gets, such as the output, the files that are written, or the answer. Don't depend on how the code works inside, so that the test still passes when that code is rewritten.

Write one functional test for each acceptance criterion in this repository's `qa.md`.

## Unit tests: does this function do what it should?

Call one public function, and check what it returns. Test the detailed rules and the edge cases here, such as an empty input or a maximum value. Don't test private functions, so that a test breaks only when the behavior of the public function changes.

## What to test where

Test each case only once:

- Test the acceptance criteria with functional tests.
- Test the detailed cases of one rule with unit tests.

| Functional test | Unit test |
|---|---|
| Build a test site that has a link to a missing page. Check that the build stops and prints the file and the line. | Call `findBrokenLinks` with a link to `/Guide` and a page `/guide`. Check that it returns no broken links. |

## Every test

- The name of the test says which behavior it checks. Write "a site with errors stops the build and lists every problem once", not "errors test". Together, the test names describe what the system does.
- A test for a bug fix follows the steps to reproduce the problem and fails without the fix.
- If a test sometimes fails and sometimes passes, find the cause. Don't just run it again.
