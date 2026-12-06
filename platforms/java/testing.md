---
paths:
  - "src/test/**"
  - "**/src/test/**"
---

# Java — testing (JUnit 5)

- The test command recorded in `project.md` (`./mvnw verify` or `./gradlew check`) is
  the single command that builds and runs everything, including the static-analysis
  checks. A test the build doesn't run doesn't exist.
- Unit tests use JUnit 5 (Jupiter) in `src/test/java`, mirroring the package of the
  class under test. Assertions: the library recorded in `project.md`; pick one and use
  it everywhere. Mocking (the library recorded in `project.md`, if any) is for
  collaborators the test can't run for real — not for value objects or the class
  under test.
- **Baseline tests** — where the output is a text artifact (serialized response,
  generated metadata, CLI output) — compare actual output to a checked-in `*.baseline`
  file under `src/test/resources`, fail on any difference, and print a unified diff.
  Baselines are read and written as UTF-8 with `\n` line endings. They change only
  through the one deliberate update mechanism recorded in `project.md`, which writes to
  the source tree, not to `target/`/`build/`. Never hand-edit a baseline. Update mode
  is off by default and never on in CI. Review `git diff` on baseline files like source
  code; a baseline change in a PR needs a reason.
- Integration tests that need real files use JUnit's `@TempDir`, never a fixed path or
  the working directory. Tests that start servers bind to port `0` and read back the
  port.
- Tests are deterministic and independent: no reliance on test order
  (`@TestMethodOrder` only with a comment saying why), wall-clock time (inject a fixed
  `Clock`), network, default locale/charset/time zone, or shared static state — so
  JUnit's parallel execution is always safe. Fixed seeds only.
- New logic isn't done without a test. A bug fix isn't done without a regression test
  that fails before the fix and passes after.
- Coverage is measured with JaCoCo in CI, with the gate recorded in `project.md`. A
  gate is a floor, not a goal; don't write tests that only execute lines.
