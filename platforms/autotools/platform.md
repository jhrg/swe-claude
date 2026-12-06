# Platform: Autoconf / Automake / Libtool, Autotest

**Stack:** built with Autoconf, Automake, and Libtool; unit tests are programs run by
`make check` (usually CppUnit), integration and baseline tests are Autotest suites,
all driven by `make check`. Use with a language platform (e.g. `cpp/`). Detail loads
when you work on build files (`build.md`) or tests (`testing.md`).

## Choices this platform needs

Record this repo's answer to each in `.claude/rules/project.md` under
"Platform choices":

- **Oldest Autoconf / Automake** — what `AC_PREREQ` and `AM_INIT_AUTOMAKE` state, and
  CI bootstraps with.
- **Unit-test framework** — e.g. CppUnit 1.12+ (and the shared test driver, if any).
- **Build modes** — the configure options that select developer, sanitizer, and
  coverage builds (e.g. `--enable-developer`, `--enable-asan`, `--enable-coverage`)
  and what each sets.
- **Baseline update mechanism** — the one deliberate way baselines are regenerated,
  e.g. `./testsuite --baselines=yes`.
- **Component layout** — where sources, unit tests, and Autotest suites live (e.g.
  `<component>/unit-tests/` and `<component>/tests/`).

## Essentials

- `make check` from the top of the build tree runs every test; `make distcheck` must
  pass before a release. A test that `make check` doesn't run doesn't exist.
- Never commit generated files (`configure`, `Makefile.in`, `config.h`, `testsuite`,
  `package.m4`, `atlocal`, ...); regenerate with `autoreconf -fiv`.
- The `-std=` flag and build modes come from configure. Don't hardcode `-std=` or
  assign `CPPFLAGS` / `CXXFLAGS` / `LDFLAGS` in a `Makefile.am`.
- Never hand-edit a `*.baseline` file; regenerate it with the update mechanism and
  review the diff.
