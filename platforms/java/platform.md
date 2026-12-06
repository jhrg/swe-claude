# Platform: Java 17 (Maven or Gradle / JUnit 5)

**Stack:** Java 17 (LTS) on Linux and macOS, built with Maven or Gradle (recorded in
`project.md`), tested with JUnit 5 (Jupiter). Java 17 is the baseline for both the
language and the standard library. The project may move to Java 21 (LTS); where a
Java 21 feature is a clear improvement, it's listed in `style.md` under **Java 21
opt-in** together with the Java 17 way to do the same thing. Until the baseline is
actually raised, write the Java 17 form.

Detail loads when you work on build files (`build.md`), Java sources (`style.md`), or
tests (`testing.md`).

## Choices this platform needs

Record this repo's answer to each in `.claude/rules/project.md` under
"Platform choices":

- **Build tool** — Maven or Gradle.
- **JDKs & platforms** — e.g. Temurin 17 and 21 on Linux x86_64/aarch64 and macOS arm64.
- **Base package** — e.g. `org.example.project`.
- **Nullness annotations** — e.g. JSpecify `@Nullable` / `@NullMarked`, or none.
- **Logging API** — e.g. SLF4J, or `java.lang.System.Logger`.
- **Native code policy** — JNI/JNA/FFM: e.g. none.
- **Test command** — `./mvnw verify` or `./gradlew check`.
- **Assertions** — JUnit's `Assertions`, or AssertJ.
- **Mocking** — e.g. Mockito, or none.
- **Baseline update mechanism** — e.g. `-Dupdate.baselines=true`.
- **Coverage gate** — e.g. report only, or a minimum line/branch ratio.
- **Formatter** — e.g. Spotless with google-java-format, or palantir-java-format.
- **Analyzers** — e.g. Error Prone, SpotBugs, Checkstyle.

## Essentials

- Always invoke the build-tool wrapper (`./mvnw` / `./gradlew`), never a
  system-installed `mvn`/`gradle`.
- The Java level is set once, with `--release 17`; APIs newer than 17 are off-limits
  until the baseline is raised by an ADR.
- The test command builds and runs everything, including static analysis; a test the
  build doesn't run doesn't exist.
- New logic isn't done without a test. A bug fix isn't done without a regression test
  that fails before the fix and passes after.
