# Platform: C++14 (Linux & macOS)

**Stack:** C++14 on Linux and macOS. C++14 is the baseline — verify each target
compiler actually builds it, and bump to C++17 only if every target compiler supports
it; check before assuming. Pair this with a build-system platform (`cmake/` or
`autotools/`), which says how code is built and tested.

Detail loads when you work on C/C++ sources and headers: `style.md` (language, style,
static analysis, documentation) and `portability.md` (Linux & macOS).

## Choices this platform needs

Record this repo's answer to each in `.claude/rules/project.md` under
"Platform choices":

- **Compilers & platforms** — e.g. GCC 9+ and Clang 12+ on Linux; Apple Clang on macOS
  (arm64 + x86_64).
- **Unit-test framework** — e.g. Catch2, GoogleTest, CppUnit.
- **Exceptions** — enabled (the default assumed in `style.md`), or the project builds
  with `-fno-exceptions` and reports errors with status codes / enums.

## Essentials

- C++17 library/language features are off-limits at the C++14 baseline: no
  `std::optional`, `std::variant`, `std::string_view`, `std::filesystem`, structured
  bindings, or `if constexpr`. Needing one is an ADR, not a quiet workaround.
- RAII and `std::unique_ptr` for owned memory; no naked `new`/`delete`; `std::string`
  over `char*`; no `strcpy` / `sprintf` / `gets`.
- `clang-format` (config committed to the repo) is the formatting source of truth.
- New logic isn't done without a test. A bug fix isn't done without a regression test
  that fails before the fix and passes after.
