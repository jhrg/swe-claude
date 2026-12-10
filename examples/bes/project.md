# Project: bes

**What this project is:** the Back End Server for Hyrax, an OPeNDAP data server.

1. **OLFS** (front end, Java, separate repo: github.com/opendap/olfs). Implements the
   DAP2/DAP4 web API and talks to the BES over PPT.
2. **BES framework** (this repo). A Unix daemon (`besdaemon` → `beslistener`) that
   parses BES XML requests, dispatches them to plugin modules, and streams responses
   back.
3. **BES modules** (this repo, `modules/`). Data handlers (netCDF, HDF4/5, DMR++, GDAL,
   FITS, CSV, FreeForm, NcML, ...) and response builders (fileout_netcdf,
   fileout_json, fileout_covjson, asciival, ...).

Most DAP2/DAP4 protocol code comes from **libdap4** (github.com/opendap/libdap4), an
external dependency. Third-party libraries come from **hyrax-dependencies**.

**Where the code lives:** each component (`dispatch/`, `http/`, `dap/`, and each
handler under `modules/<name>/`) holds its sources and headers together, with CppUnit
tests in `<component>/unit-tests/` and Autotest suites in `<component>/tests/`.
Shared test helpers are in `modules/common/`.

**Issue tracker:** TBD — where the BES collects bug reports and proposed features
(e.g. `github OPENDAP/bes`) and which new entries to mirror there hasn't been
recorded yet.

**Branch names:** `jhrg/<slug>`, e.g. `jhrg/sd-debug-log`.

## Platform choices

### cpp
- Compilers & platforms: GCC 9+ and Clang 12+ on Linux; Apple Clang on macOS
  (arm64 + x86_64).
- Unit-test framework: CppUnit.
- Exceptions: enabled (see the BES error classes under Repo quirks).

### autotools
- Oldest Autoconf / Automake: TBD.
- Unit-test framework: CppUnit 1.12 or later, with the shared driver
  `modules/common/run_tests_cppunit.h`.
- Build modes: `--enable-developer` (`-g3 -O0 -Wall`, defines `DEVELOPER`, sets the
  `BES_DEVELOPER` conditional; without it the build is optimized with `-DNDEBUG`),
  `--enable-asan` (ASan + UBSan), `--enable-coverage` (gcov).
- Baseline update mechanism: `./testsuite --baselines=yes [test numbers or -k keyword]`.
- Component layout: see "Where the code lives".

## Repo quirks

- Errors: BES code throws the `BESError` subclasses (`BESInternalError`,
  `BESSyntaxUserError`, `BESNotFoundError`, `BESForbiddenError`, ...; `BESError`
  derives from `std::exception`); libdap code throws `libdap::Error`. Never let an
  exception escape a callback invoked from C (libcurl, libxml2, HDF5, ...) or a thread.
- Existing code and libdap APIs (e.g. `add_var_nocopy`) pass ownership through raw
  pointers: follow the API's ownership contract and don't rewrite surrounding
  ownership patterns in passing — that's a `TASK-###`. New code still uses RAII and
  `std::unique_ptr`.
- `clang-format` uses the `.clang-format` at the repo root.
- **Goals, not yet enforced:** `-Wextra` in developer builds and an opt-in
  `--enable-werror`; a committed `.clang-tidy` that runs clean; a Doxygen comment on
  every public function in an installed header. None of these is in place yet — don't
  enforce them or add the tooling unless asked, even where a platform rule says
  otherwise.
