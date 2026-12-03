# CLAUDE.md

Rules for any AI agent working in this repo. If a rule blocks the task, stop and ask the owner.

1. Honesty: state only what you ran in this session or can cite. If you did not run it, say
   "not run". Label guesses "hypothesis". If you were wrong earlier, say so and fix it.
2. Every behaviour change has a test that failed first. Show it red, then green.
3. Never weaken, skip or xfail a test, and never special-case test inputs.
4. Protected without the owner's approval: existing files in `tests/` (new test files are
   allowed), `CLAUDE.md`, `.claude/`, `.github/`, `scripts/check.sh`.
5. Done = `scripts/check.sh` prints `=== ALL_CHECKS_PASSED ===` (exit 0) and CI is green.
   Show the output. Also list what is NOT verified.
6. Small commits, one logical change each, message `type: what` (feat, fix, test, docs).
7. Never push to `main`; changes go through a pull request.
