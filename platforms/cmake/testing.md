---
paths:
  - "tests/**"
  - "**/*.baseline"
---

# CMake / CTest — testing

- Every test is registered with CTest (`enable_testing()` / `add_test`).
  `ctest --output-on-failure` is the single command that runs everything; a test CTest
  doesn't know about doesn't exist.
- Unit tests live in `tests/` and use the unit-test framework recorded in
  `project.md`, linked against the library target.
- **Baseline tests** — where the output is a text artifact (serialized response,
  generated metadata, CLI output) — compare actual output to a checked-in `*.baseline`
  file with `diff -u`, fail on any difference, and print the diff. Baselines change
  only through the one deliberate update mode recorded in `project.md`, which rewrites
  them instead of comparing. Never hand-edit a baseline. Update mode is off by default
  and never on in CI. Review `git diff` on baseline files like source code; a baseline
  change in a PR needs a reason.
- Test drivers are portable shell scripts in `tests/`: `#!/bin/sh`, `set -eu`, POSIX
  only. No bashisms, and no GNU-only flags (`sed -i`, `readlink -f`, `date -d`,
  `echo -e`, `grep -P`); use `printf`, and write to a temp file then `mv` instead of
  `sed -i`. Scratch space is `mktemp -d "${TMPDIR:-/tmp}/name.XXXXXX"`, removed by a
  `trap`.
- CMake passes the script everything it needs as arguments (`add_test(NAME x COMMAND
  ${CMAKE_CURRENT_SOURCE_DIR}/x.sh $<TARGET_FILE:tool> <baseline-dir>)`); scripts don't
  hardcode paths or guess the working directory. Prefer a script file over a
  quote-heavy `sh -c "..."` inline in `CMakeLists.txt` — nested quoting there is
  fragile and hard to review.
- Tests are deterministic and independent: no reliance on test order, wall-clock time,
  network, or a shared scratch location, so `ctest -j` is always safe. Fixed seeds only.
- New logic isn't done without a test. A bug fix isn't done without a regression test
  that fails before the fix and passes after.
- The suite also runs clean under ASan + UBSan on Linux and macOS (a CI job or a
  documented local build type). LeakSanitizer isn't available on macOS, so leak
  checking is Linux-only.
