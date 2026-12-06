---
paths:
  - "**/unit-tests/**"
  - "**/tests/**"
  - "**/*.at"
  - "**/*.baseline"
---

# Autotools — testing (unit tests + Autotest)

- `make check` from the top of the build tree is the single command that runs
  everything; `make distcheck` runs the same suite from a VPATH build of the tarball. A
  test that `make check` doesn't run doesn't exist.
- **Unit tests** use the framework recorded in `project.md` and live where its
  "Component layout" says (e.g. `<component>/unit-tests/`). Each test is one program
  named in `TESTS`, with `check_PROGRAMS = $(TESTS)`, linked against the component's
  Libtool library plus the framework's libraries (e.g. `$(CPPUNIT_LIBS)`, with
  `$(CPPUNIT_CFLAGS)` in `AM_CPPFLAGS`). When the framework is optional, the whole
  block sits inside `if CPPUNIT ... else ... endif` so a build without it still
  succeeds and prints a notice from `check-local` instead.
- A CppUnit test is a `CppUnit::TestFixture` with `CPPUNIT_TEST_SUITE` / `CPPUNIT_TEST`
  / `CPPUNIT_TEST_SUITE_END`. If the project has a shared `main` driver for tests,
  `project.md` names it; use it rather than writing a new `main`.
- Unit tests find their data through a configure-generated header (e.g.
  `test_config.h` from `test_config.h.in`, listed in `BUILT_SOURCES`) that defines
  `TEST_SRC_DIR`, `TEST_BUILD_DIR`, and similar absolute paths. Tests never hardcode a
  path or assume the working directory. Read inputs from the source directory; write
  outputs only to the build directory.
- **Integration and baseline tests** use Autotest and live where "Component layout"
  says (e.g. `<component>/tests/`). The suite is `testsuite.at`, compiled by
  `autom4te --language=autotest` into a `testsuite` script, with `package.m4` generated
  from `configure.ac` and an `atlocal` produced from `atlocal.in` through
  `AC_CONFIG_FILES`. `check-local` runs `$(SHELL) '$(TESTSUITE)' $(TESTSUITEFLAGS)`;
  `installcheck-local` runs it again with `AUTOTEST_PATH='$(bindir)'` against the
  installed binaries; `clean-local` runs `testsuite --clean`. Copy this wiring from an
  existing `tests/Makefile.am` rather than inventing a new one.
- Prefer the project's shared Autotest macros (an `.m4` file of test macros, if it has
  one) over raw `AT_SETUP` / `AT_CHECK` / `AT_CLEANUP` blocks. Mark known failures with
  `AT_XFAIL_IF` (or the macro's equivalent) and a comment or ticket — don't delete or
  comment out the test.
- **Baselines** — where the output is a text artifact (serialized response, generated
  metadata, CLI output) — are checked-in `*.baseline` files next to their inputs. A
  mismatch fails the test and Autotest keeps the test's directory and diff in
  `testsuite.dir/` and `testsuite.log`. Baselines change only through the one update
  mechanism recorded in `project.md`; review the result before it replaces the old
  baseline. Never hand-edit a baseline. Update mode is off by default and never on in
  CI. Review `git diff` on baseline files like source code; a baseline change in a PR
  needs a reason.
- Output that legitimately varies between runs (dates, version strings, temp paths) is
  scrubbed before comparison by a shared macro, not by loosening the comparison or
  regenerating the baseline each run.
- Running pieces of a suite: in a `tests/` directory, `./testsuite -l` lists tests,
  `./testsuite 12 15-20` or `./testsuite -k <keyword>` runs a subset, and
  `./testsuite -v -d -x <N>` shows a failing test's commands and keeps its scratch
  directory. In a unit-test directory, `make check TESTS=fooT` runs one program.
- Commands inside `AT_CHECK` and any helper scripts are portable shell: `#!/bin/sh`,
  POSIX only. No bashisms, and no GNU-only flags (`sed -i`, `readlink -f`, `date -d`,
  `echo -e`, `grep -P`); use `printf`, and write to a temp file then `mv` instead of
  `sed -i`. Autotest already gives each test its own scratch directory under
  `testsuite.dir/`; a standalone helper script that needs scratch space uses
  `mktemp -d "${TMPDIR:-/tmp}/name.XXXXXX"`, removed by a `trap`.
- Paths and configuration reach tests through `atlocal`, `package.m4`
  (`AT_TOP_SRCDIR`), configure-generated files built from `*.in` templates
  (`@abs_top_srcdir@` / `@abs_top_builddir@` substituted), and the generated test
  header — never hardcoded. Inside a test, use `$abs_srcdir` / `$abs_builddir`, not
  relative paths that guess the working directory. Keep long logic in an `.m4` macro or
  a script file rather than a quote-heavy `AT_CHECK` line; nested m4 and shell quoting
  is fragile and hard to review.
- Tests are deterministic and independent: no reliance on test order, wall-clock time,
  network, or a shared scratch location, so `make check -j` and
  `./testsuite -j<N>` are safe. Fixed seeds only. Tests that genuinely need the network
  are kept in a separate suite or behind a configure option or keyword so the default
  `make check` doesn't need them.
- New logic isn't done without a test. A bug fix isn't done without a regression test
  that fails before the fix and passes after.
- The suite also runs clean under ASan + UBSan on Linux and macOS, using the sanitizer
  build mode recorded in `project.md`, then `make check`. LeakSanitizer isn't available
  on macOS, so leak checking is Linux-only; Valgrind is the alternative.
