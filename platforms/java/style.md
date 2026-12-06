---
paths:
  - "**/*.java"
---

# Java — language, style, portability, analysis, documentation

## Language & style

- Immutability by default: fields are `final` unless there's a reason; collections
  returned from a public API are unmodifiable (`List.of`, `List.copyOf`,
  `Collections.unmodifiableList`) or defensively copied.
- **Records** for plain value carriers. Validate and defensively copy in the compact
  constructor (`items = List.copyOf(items);`). A record holding an array or mutable
  object breaks value semantics — don't.
- **Sealed** interfaces/classes for closed hierarchies, with the permitted subtypes in
  the same package (or same file as nested types).
- Switch **expressions** (`case X -> ...`) over statement `switch` with fall-through.
  At Java 17, `switch` takes only enums, strings, and primitives/boxes — not type
  patterns. To dispatch on a sealed hierarchy, use an `instanceof` pattern chain
  (`if (s instanceof Circle c) ... else if ...`) ending in a `throw new
  AssertionError(s)` for the unreachable case, or a visitor. See Java 21 opt-in.
- Pattern matching for `instanceof` (`if (o instanceof Foo f)`) rather than test-then-cast.
- Text blocks (`"""`) for multi-line literals (SQL, JSON, expected output in tests).
- `var` only when the type is obvious from the right-hand side
  (`var list = new ArrayList<String>()`), never for a method call whose return type
  the reader must look up, and never for numeric literals.
- Null handling: public methods validate non-null parameters with
  `Objects.requireNonNull(x, "x")`. `Optional` is for return values that may be
  absent — never a field, parameter, or collection element, and never `null` itself.
  Return empty collections, not `null`. Use the nullness annotations recorded in
  `project.md`, if any.
- `equals` and `hashCode` are overridden together, or not at all (records do both).
  `compareTo` is consistent with `equals`, or the Javadoc says it isn't.
- Exceptions:
  - Checked exceptions for recoverable conditions the caller is expected to handle
    (I/O, malformed input); unchecked for programming errors (bad arguments, broken
    invariants). Don't use exceptions for routine control flow (not-found,
    end-of-input).
  - Never catch `Exception`/`Throwable` except at a top-level boundary (`main`, a
    request handler, a thread's run loop), and there, log it with the stack trace.
  - Never swallow an exception. When wrapping, pass the cause (`new FooException(msg, e)`).
  - Catching `InterruptedException` means re-asserting
    `Thread.currentThread().interrupt()` or re-throwing — never ignoring it.
  - Every `Closeable`/`AutoCloseable` that the code opens is closed by
    try-with-resources. That includes `Files.lines`, `Files.list`, `Files.walk`
    streams.
- `java.time` only for dates and times: no `java.util.Date`, `Calendar`, or
  `SimpleDateFormat`. Use `Instant` for timestamps, and pass a `Clock` into code that
  reads the time so tests can fix it.
- `BigDecimal` (constructed from a `String`, not a `double`) for money or any decimal
  value that must be exact.
- Concurrency uses `java.util.concurrent` (executors, `CompletableFuture`, concurrent
  collections, atomics) rather than raw `Thread`, `wait`/`notify`. Every
  `ExecutorService` the code creates is shut down in a `finally` (at Java 17 it isn't
  `AutoCloseable`). Shared mutable state is documented with the lock or mechanism that
  guards it.
- Off-limits: Java serialization (`Serializable`, `ObjectInputStream`) for anything
  new; `finalize()`; `Thread.stop`/`suspend`; the Security Manager (deprecated for
  removal in 17); raw types; `System.exit` outside `main`.
- Logging through the logging API recorded in `project.md`. Library code never writes
  to `System.out`/`System.err` and never calls `printStackTrace()`. Use parameterized
  messages (`log.debug("x={}", x)`), not string concatenation.
- APIs newer than Java 17 are off-limits at the 17 baseline (the compiler enforces this
  via `--release`; don't route around it with reflection or a multi-release JAR). If
  one is truly needed before the baseline moves, that's a decision to record as an
  ADR, not a quiet workaround.

## Java 21 opt-in

Raising the baseline is one change (see `build.md`) plus an ADR. Nothing below is
allowed until that's done. After it is, prefer the right-hand column in new code;
existing Java 17 code is converted only when touched for another reason, or as a
`TASK-###`.

| Need | Java 17 (baseline) | Java 21 option |
|---|---|---|
| Dispatch on a sealed type | `instanceof` pattern chain ending in `throw new AssertionError(x)`, or a visitor | Pattern-matching `switch` with **no `default`**, so adding a subtype is a compile error at every switch |
| Destructure a record | Accessor calls after an `instanceof` pattern | Record patterns: `if (p instanceof Point(var x, var y))`, and nested in `case` labels |
| Guarded cases | `if`/`else` inside the branch | `case Shape s when s.area() > 0 ->` |
| `null` in a switch | Check for `null` before the `switch` | `case null ->` (otherwise `switch` still throws `NullPointerException`) |
| First/last/reversed element | `list.get(0)`, `list.get(list.size() - 1)`, `deque.peekFirst()`, `new ArrayList<>(l)` + `Collections.reverse` | `SequencedCollection`: `getFirst()`, `getLast()`, `reversed()` (also `SequencedMap.firstEntry()` etc.) |
| Many blocking I/O tasks | Bounded `Executors.newFixedThreadPool(n)`, shut down in `finally` | `try (var ex = Executors.newVirtualThreadPerTaskExecutor()) { ... }` — `ExecutorService` is `AutoCloseable` in 21. Don't pool virtual threads, and avoid holding a `synchronized` monitor across blocking calls on them (it pins the carrier thread in 21); use `ReentrantLock` there |
| Clamp a number | `Math.max(lo, Math.min(hi, v))` | `Math.clamp(v, lo, hi)` |
| Repeat into a builder | `sb.append(s.repeat(n))` | `sb.repeat(s, n)` |

Still off-limits at 21: preview features (string templates, unnamed patterns `_`,
unnamed classes, scoped values, structured concurrency).

## Portability (Linux & macOS)

- Always name the charset: `StandardCharsets.UTF_8` on every `String`↔`byte[]`
  conversion, `Reader`/`Writer`, `Files.readString`/`newBufferedReader`, etc. The
  default charset is platform-dependent in Java 17 (it becomes UTF-8 in 18+), so code
  that relies on it behaves differently on different machines and JDKs.
- Always name the locale for anything machine-readable: `toLowerCase(Locale.ROOT)`,
  `String.format(Locale.ROOT, ...)`. With the default locale, `"I".toLowerCase()` is
  not `"i"` in Turkish, and `%.2f` prints a comma in much of Europe.
- Paths via `java.nio.file.Path`/`Files`, built with `resolve`, never by concatenating
  `"/"`. Don't use `java.io.File` in new code.
- macOS filesystems are usually case-insensitive and Linux's are case-sensitive: class,
  package, resource, and file names must match case exactly. A resource that loads on
  a Mac can be missing on Linux.
- Write `\n` explicitly in machine-readable output; `%n` and `println` emit the
  platform line separator. Baseline comparisons must not depend on either.
- Shelling out goes through `ProcessBuilder` with an argument list, never a single
  command string through `sh -c`. Don't assume GNU tools are what's on the `PATH`.
- Native code (JNI/JNA/FFM) follows the policy recorded in `project.md`. If any is
  added, each OS/arch's library is loaded through one class, exercised by a test.

## Static analysis & formatting

- The formatter recorded in `project.md` is the formatting source of truth, enforced by
  the build (`spotlessCheck`/`spotless:check`). Don't hand-format around it.
- The analyzers recorded in `project.md` run clean as part of the build before a
  change is considered finished, or a new finding is suppressed at the narrowest scope
  with a comment saying why.

## Documentation

- Every public type and public/protected method gets a Javadoc comment: what it does,
  `@param`/`@return` including whether `null` is accepted or returned, `@throws` for
  every checked exception and any unchecked one a caller should expect, units where
  relevant, and thread-safety when it isn't obvious. Javadoc builds with
  `-Xdoclint:all` (minus `missing` for non-public code) without warnings.
