---
paths:
  - "**/unit-tests/**"
  - "**/tests/**"
  - "**/*.at"
  - "**/*.baseline"
  - "modules/common/handler_tests_macros.m4"
  - "modules/common/run_tests_cppunit.h"
---

# BES testing specifics (on top of the autotools platform)

- Unit-test programs are added under `if CPPUNIT ... else ... endif`; tests that only
  make sense in developer builds go under `if BES_DEVELOPER`.
- A CppUnit test's `main` is the shared driver from
  `modules/common/run_tests_cppunit.h`:
  `int main(int argc, char *argv[]) { return bes_run_tests<FooTest>(argc, argv, "bes,foo") ? 0 : 1; }`.
  That gives every test the same `-d` / `-D` / `-b` (debug, verbose debug, BESDEBUG
  contexts) and `-h` options, and lets you run a single test method by name:
  `./fooT -d <method>`.
- Autotest suites use the shared macros in `modules/common/handler_tests_macros.m4`
  (`AT_BESCMD_RESPONSE_TEST`, `AT_BESCMD_BINARYDATA_RESPONSE_TEST`,
  `AT_BESCMD_ERROR_RESPONSE_TEST`, `AT_BESCMD_BESCONF_RESPONSE_TEST`, ...) instead of
  raw `AT_SETUP` / `AT_CHECK` / `AT_CLEANUP` blocks. Each takes a `.bescmd` input, runs
  `besstandalone`, and compares against `<input>.baseline`. Mark known failures with
  the macro's `xfail` argument (which uses `AT_XFAIL_IF`).
- Baselines are DAP responses, DMR/DDS/DAS, generated metadata, and CLI output.
  `./testsuite --baselines=yes` writes `<input>.baseline.tmp` instead of comparing;
  review it and move it over the old baseline.
- Output that varies between runs is scrubbed with the existing macros
  (`REMOVE_VERSIONS`, the `*_SCRUB_DATES_*` variants) or a new one added to
  `handler_tests_macros.m4`.
- Tests get their configuration from generated `bes.conf` files, built from
  `bes.conf.in` with `@abs_top_srcdir@` / `@abs_top_builddir@` substituted.
- Tests that need the network (remote-resource or AWS tests) stay out of the default
  `make check`, in a separate suite or behind a configure option or keyword.
- Sanitizers: configure with `--enable-asan` (add `--enable-developer` for usable stack
  traces) and run `make check`. On macOS, use Valgrind with the checked-in
  suppression files (`vg-*-supp.txt`, see `README-VALGRIND.md`) for leak checking.
