# Platform: CMake / CTest

**Stack:** built with CMake, tested with CTest. Use with a language platform (e.g.
`cpp/`). Detail loads when you work on CMake files (`build.md`) or tests
(`testing.md`).

## Choices this platform needs

Record this repo's answer to each in `.claude/rules/project.md` under
"Platform choices":

- **Minimum CMake version** — the `cmake_minimum_required(VERSION x.y)` value, which
  should match the oldest CMake CI builds with.
- **Baseline update mechanism** — the one deliberate way baseline files are
  regenerated, e.g. `-DUPDATE_BASELINES=ON` or `UPDATE_BASELINES=1 ctest`.

## Essentials

- `ctest --output-on-failure` is the single command that runs every test; a test CTest
  doesn't know about doesn't exist.
- Target-based CMake only, out-of-source builds only, and the language standard is set
  with `CMAKE_CXX_STANDARD` — never a hardcoded `-std=`.
- Never hand-edit a `*.baseline` file; regenerate it with the update mechanism and
  review the diff.
