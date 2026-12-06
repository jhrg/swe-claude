---
paths:
  - "**/pom.xml"
  - "**/build.gradle"
  - "**/build.gradle.kts"
  - "settings.gradle"
  - "settings.gradle.kts"
  - "gradle/**"
  - ".mvn/**"
---

# Java — build & layout

- The Java level is set in **one place** and uses `--release`, not `-source`/`-target`:
  - Maven: `<maven.compiler.release>17</maven.compiler.release>` in the parent POM.
  - Gradle: `java { toolchain { languageVersion = JavaLanguageVersion.of(17) } }` plus
    `tasks.withType(JavaCompile).configureEach { options.release = 17 }`.

  `--release 17` also rejects *library* APIs newer than 17, so building on a JDK 21
  still catches an accidental `List.getFirst()`. Don't use `-source`/`-target`; they
  don't do that.
- No preview features (`--enable-preview`) and no incubator modules, at either baseline.
- The build tool is pinned and committed: the Gradle wrapper (`gradlew`,
  `gradle/wrapper/`) or the Maven wrapper (`mvnw`, `.mvn/wrapper/`). Always invoke the
  wrapper, never a system-installed `mvn`/`gradle`. Maven projects also run the
  Enforcer plugin with `requireJavaVersion` and `requireMavenVersion`.
- Every dependency and plugin has an exact version — no ranges, `+`, `LATEST`, or
  `SNAPSHOT` of something this repo doesn't own. Versions live in one place
  (`<dependencyManagement>`/`<pluginManagement>` or a Gradle version catalog,
  `gradle/libs.versions.toml`).
- Standard layout: `src/main/java`, `src/main/resources`, `src/test/java`,
  `src/test/resources`. One top-level package root, the base package recorded in
  `project.md`. `build/` and `target/` are never committed.
- Compiler warnings: `-Xlint:all` always on (minus specific categories, each with a
  comment saying why). Move to `-Werror` once the codebase is warning-clean, as a build
  property CI turns on. Don't silence a warning with `@SuppressWarnings` on a whole class;
  put it on the narrowest declaration, with a comment.
- No reaching into JDK internals: no `sun.*` / `com.sun.*` (other than the documented
  `com.sun.net.httpserver` etc.), no `--add-opens`/`--add-exports`, no
  `setAccessible(true)` on JDK classes. These break silently on JDK upgrades.
- The formatter and analyzers recorded in `project.md` run as part of the build
  (`spotlessCheck`/`spotless:check` and the analyzer plugins), so the test command
  fails on a formatting or analysis finding.
- Raising the baseline to 21 is one change: set `release` (and the Gradle toolchain)
  to `21`, update the CI JDK matrix, and record an ADR. See **Java 21 opt-in** in
  `style.md`.
