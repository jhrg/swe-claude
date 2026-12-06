---
paths:
  - "configure.ac"
  - "**/Makefile.am"
  - "conf/**"
  - "**/*.in"
  - "**/*.mk"
---

# BES build specifics (on top of the autotools platform)

- The language standard comes from `CXX_FLAGS_CHECK` in `configure.ac`, which probes
  for `--std=c++14` and substitutes it as `CXX_STD_FLAG`; configure adds that to
  `CXXFLAGS`.
- `.bescmd` test inputs are listed in `EXTRA_DIST` along with the other test data.
- BES modules are loaded by name from `bes.conf`, so never hardcode a module's `.so`
  or `.dylib` name.
- Code compiled only in developer builds is guarded by `#ifndef NDEBUG` or the
  `DEVELOPER` macro (set by `--enable-developer`); the `BES_DEVELOPER` Automake
  conditional selects developer-only build pieces.
- Warnings: only `-Wall` (developer builds) is in place today; see "Goals, not yet
  enforced" in `project.md` before adding `-Wextra` or `-Werror`.
