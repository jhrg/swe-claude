---
paths:
  - "**/*.{c,cc,cpp,cxx,h,hh,hpp,hxx,ipp,tcc}"
---

# C++14 — portability (Linux & macOS)

- Standard C++ and POSIX only. Anything available on just one OS (`<endian.h>`,
  `<malloc.h>`, `strlcpy`/`strlcat`, `qsort_r`, `pthread_setname_np`, `memrchr`, the
  GNU-vs-XSI `strerror_r`) goes behind a small wrapper in one file, with
  `#if defined(__linux__)` / `#if defined(__APPLE__)` branches, each exercised by a
  test. (With Autotools, prefer a configure check when the question is "does this
  exist" rather than "which OS" — see the `autotools` platform.)
- Plain `char` signedness differs across platforms (e.g. x86_64 vs aarch64 Linux). Use
  `signed char`, `unsigned char`, or `uint8_t` wherever it matters.
- No GNU-only compiler extensions (statement expressions, VLAs, bare `__attribute__`).
- Never hardcode `.so`, `.dylib`, or `lib` prefixes (macOS uses `.dylib`), and never
  depend on `DYLD_LIBRARY_PATH`: macOS SIP strips it when a protected binary such as
  `/bin/sh` is in the process chain. The build-system platform says how libraries are
  found instead.
- macOS filesystems are usually case-insensitive and Linux's are case-sensitive:
  `#include` paths and file names must match case exactly.
- Don't use `nproc` (Linux-only) or `sysctl -n hw.ncpu` (macOS-only) in scripts;
  `getconf _NPROCESSORS_ONLN` works on both.
