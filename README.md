# verified-vibe-template

A small Python template for AI-assisted ("vibe") coding where the agent is kept honest by
tests, a mutation check, CI and written rules, not by its own claims.

## File map

| File | Purpose |
|---|---|
| `CLAUDE.md` | Rules for the agent: honesty, test first, protected files, definition of done. |
| `.claude/settings.json` | Claude Code permission denies: secret files (read) and protected files (edit). |
| `src/vibe_template/stats.py` | Example function `percentile(values, q)`; rejects NaN/Inf and `q` outside [0, 1]. |
| `tests/test_percentile.py` | pytest tests: exact known values, rejection of bad input. |
| `scripts/check.sh` | Full gate: pytest + mutation check; prints `=== ALL_CHECKS_PASSED ===` only if both exit 0. |
| `scripts/mutate.sh` | Applies each listed mutation to the source, requires the tests to fail, restores byte-identically. |
| `.github/workflows/ci.yml` | Runs `scripts/check.sh` on pull requests and pushes to `main` (actions pinned by SHA). |
| `requirements-dev.txt` | Pinned pytest. |
| `pyproject.toml` | Package metadata and pytest config (`src/` on the path). |

## Use it

Click **Use this template** on GitHub, or:

```bash
git clone https://github.com/quantart61-ux/verified-vibe-template my-project
```

Replace `percentile` with your own code, keep the tests honest, and update the mutation list
in `scripts/mutate.sh` so it targets your code. A mutation whose `sed` pattern no longer
matches makes the script fail, so stale mutations cannot pass silently.

## Run the checks

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt
PATH=$PWD/.venv/bin:$PATH scripts/check.sh; echo "exit=$?"
```

## Why

A model saying "all tests pass" proves nothing; an exit code does. A test that cannot fail
proves nothing either, which is why `scripts/mutate.sh` breaks the code on purpose and
requires the tests to catch it. The rules and scripts are a small distillation of two repos
built this way:

- https://github.com/quantart61-ux/paranoid-audit-infra (Tier 1: rules, sandbox, gate, case studies)
- https://github.com/quantart61-ux/audit-control-plane (Tier 2: CI with pinned actions, boundary proofs)

The NaN rule comes from Tier 1: a function must reject non-finite input rather than return a
wrong number, and input must be validated before sorting because NaN breaks ordering.

## Not covered

`.claude/settings.json` only takes effect in Claude Code; other agents need their own config.
The mutation check is a short fixed list, not a full mutation-testing tool.
