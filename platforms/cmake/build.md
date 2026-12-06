---
paths:
  - "**/CMakeLists.txt"
  - "**/*.cmake"
  - "CMakePresets.json"
---

# CMake — build & layout

- Set `CMAKE_CXX_STANDARD 14`, `CMAKE_CXX_STANDARD_REQUIRED ON`, and
  `CMAKE_CXX_EXTENSIONS OFF`. Don't hardcode `-std=` in flags. Turning extensions off
  means code that only compiles under `gnu++14` fails for everyone, not just on
  someone else's machine.
- State `cmake_minimum_required(VERSION x.y)` with the minimum version recorded in
  `project.md`, and don't use CMake features newer than the oldest CMake version CI
  builds with.
- Target-based CMake only: `target_include_directories`, `target_link_libraries`,
  `target_compile_options` with explicit `PUBLIC`/`PRIVATE`. No global
  `include_directories`, `add_definitions`, or `link_directories`.
- Out-of-source builds only; the build directory is never committed.
- Build the code as library target(s) that the executables **and** the tests link
  against — tests never recompile the sources. Layout: public headers in
  `include/<project>/`, implementation in `src/`, tests in `tests/`.
- Warnings: `-Wall -Wextra` always on. Move to `-Werror` once the codebase is
  warning-clean, as an opt-in CMake option that CI turns on. Don't silence a warning
  with a pragma without a comment saying why.
- Set `CMAKE_EXPORT_COMPILE_COMMANDS ON` so clang-tidy and editors see the real flags.
- Libraries: use `$<TARGET_FILE:...>` and CMake's RPATH handling, not
  `LD_LIBRARY_PATH` or a hardcoded `.so`/`.dylib` name.
- Parallelism: `cmake --build . -j` and `ctest -j`.
