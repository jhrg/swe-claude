---
paths:
  - "**/*.{c,cc,cpp,cxx,h,hh,hpp,hxx,ipp,tcc}"
---

# C++14 — language, style, analysis, documentation

## Language & style

- RAII everywhere. No naked `new`/`delete`, and no `malloc`/`free` except to wrap a C
  API. Owning pointers are `std::unique_ptr` (`std::make_unique` exists in C++14);
  `std::shared_ptr` only when ownership is genuinely shared. Raw pointers and
  references are non-owning, always.
- `std::string` and standard containers over `char*` and C arrays. No `strcpy`,
  `sprintf`, or `gets`; use `snprintf` with its return value checked, or `std::string`.
- Exceptions are allowed for errors at API boundaries: derive from `std::exception`,
  throw by value, catch by `const&`. Destructors are `noexcept`. Never let an exception
  escape across a C ABI, a thread boundary, or a callback invoked from C code. Don't
  use exceptions for routine control flow (not-found, end-of-input). If `project.md`
  says this project builds with `-fno-exceptions`, use status codes / enums instead.
- `<cstdint>` fixed-width types for file formats, wire formats, and anything whose size
  is part of the contract; `std::size_t` for sizes and indices. No mixed
  signed/unsigned comparisons without an explicit, commented cast.
- Never read or write binary data by casting a struct or pointer. Serialize field by
  field with explicit endianness.
- `const` by default; `override` on every virtual override; a virtual destructor on
  every polymorphic base; `nullptr`, never `NULL` or `0`; `enum class` over plain
  `enum`; `constexpr` over `#define` for constants.
- Headers are self-contained (each compiles on its own), use include guards
  (`#pragma once` is fine), and never contain `using namespace`. Include what you use;
  forward-declare where that avoids an include.
- C++17 library/language features are off-limits at the C++14 baseline: no
  `std::optional`, `std::variant`, `std::string_view`, `std::filesystem`, structured
  bindings, or `if constexpr`. If one is truly needed, that's a decision to record as
  an ADR, not a quiet workaround.

## Static analysis & formatting

- `clang-format` (config committed to the repo) is the formatting source of truth —
  don't hand-format around it.
- `clang-tidy` with a committed `.clang-tidy` runs clean before a change is considered
  finished, or a new finding is suppressed with a `NOLINT` and a comment saying why.
  It needs a `compile_commands.json`; the build-system platform says how to get one.

## Documentation

- Every public function/class in a public or installed header gets a one-line
  Doxygen-style comment: what it does, ownership/lifetime of pointer or reference
  arguments and returns, units where relevant, whether it can throw, and
  thread-safety when it isn't obvious.
