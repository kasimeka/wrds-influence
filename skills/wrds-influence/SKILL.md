---
name: wrds-influence
description: >
  House style for structuring and writing code in any language: vertical slices (organise by feature, a slice owns
  its entry points, slices meet only through small public contracts), a functional core inside an imperative shell
  using the language's own functional tools, types that make invalid states unrepresentable, static allocation
  with bounded everything (TigerBeetle-style), and strict, up-to-date toolchains (optimisations on, strict linters,
  auto-formatting, strict type checking even for Python, Lua, and Ruby). Use when adding a feature or module, restructuring code, reviewing for structure or style,
  choosing how to split a change across files, designing data types or memory use, or setting up or upgrading a
  build.
license: CC-BY-4.0
---

# Vertical slices, functional core, static memory, strict toolchains

Authored in November 2026. The versions, editions, standards and tools named here age: before setting up or
upgrading a toolchain, search the web for newer language standards and editions, toolchain versions, and better
conventions or setups, and prefer them over what this file names.

Priority order when rules conflict: **slices** (layout) > **functional core & types** (design, ownership,
conversions, unsafe) > **static memory** (resource bounds) > **toolchain** (enforcement).

Every rule is language-neutral. Examples come from Rust, Haskell, and C++; carry each one into the target
language with that language's own primitives and idioms (Python's `dataclass(frozen=True)`, `Enum`, `match`,
typing; Kotlin's `data class`, sealed types, `when`; TypeScript's discriminated unions, `readonly`), never by
porting another language's library or syntax across.

Use /write-tests skill whenever possible.
Use /megaswarm-it skill before planning, only when a problem is really hard or novel; ordinary lookups don't need it.

## Make invalid states unrepresentable

Encode invariants in types so invalid values cannot be constructed. If a type allows meaningless states, tighten
the type instead of documenting restrictions or adding runtime guards at call sites.

**Shape the data after its cases:**

- **Sum types over records of optionals and flags.** When the fields that are valid depend on which case you are
  in, each case is a variant carrying exactly its own data: Rust `enum`, Haskell ADTs, C++ `std::variant`, Kotlin
  sealed interfaces, TypeScript discriminated unions, Python `Union` of frozen dataclasses. A struct with
  `isConnected: Bool` beside `socket: Socket?` beside `error: String?` admits combinations that mean nothing;
  `Disconnected | Connecting(Attempt) | Connected(Socket) | Failed(Error)` does not.
- **No correlated optionals.** Two fields that are both set or both absent are one optional field of a pair or
  record; a field valid only when a flag is on belongs inside the variant that flag selects.
- **No sentinel values.** A special value of the payload type that means "no value", "no limit", or "not set"
  (`0` for uncapped, `-1` for not found or unknown, `""` for absent, `NaN`, `INT_MAX` for infinite) hides a
  case inside the data, and every reader must remember to check for it. Give the case its own variant instead:
  `enum FrameCap { Uncapped, Fps(NonZeroU32) }`, `data Limit = Unlimited | AtMost Natural`, a Kotlin sealed
  interface with a `data object`, a C++ `std::variant<Uncapped, Fps>` or `std::optional`. Across a boundary that
  only carries integers (JNI, C ABI, a wire format), send an enum id that both sides define, and turn it into the
  real type at the edge.
- **Enums over booleans.** A choice with more than two meanings, or two booleans that together encode one choice,
  is an enum. Boolean parameters become enums or separate functions, so a call reads `open(Mode::ReadOnly)`
  rather than `open(true)`.
- **Enums and types over strings.** A closed set of values is an enum, not a string compared against literals;
  structured text (paths, URLs, identifiers, dates) is parsed into its type once and carried as that type.
- **State machines as types.** Each state is a variant with only the data that state has, and each transition is
  a function from one state to the next, so a step taken from the wrong state does not compile or cannot be
  expressed. Where the language allows, encode a lifecycle in the type itself (typestate: `Builder` →
  `Ready` → `Running`, Rust's consuming methods, phantom type parameters) so calling `send` on an unopened
  connection is a type error rather than a runtime check. Choose by who drives the steps: typestate when the
  caller performs them in a fixed order (open, configure, use, close), and one state value with a transition
  function when outside events drive them (a connection dropping, a daemon coming and going), since no type can
  know which state an event will leave you in. Where the language lacks move semantics (Kotlin, Java, TypeScript,
  Python), typestate orders the calls but cannot stop a stale value being reused: return the next state from each
  transition, keep constructors private so the only way into a state is its transition, and let the old reference
  go out of scope at the call site.
- **Make implicit state machines explicit.** Spot them by their symptoms: several booleans read together
  (`started && !paused && !exited`), nullable fields that mark a phase, an `int phase`/`mode`, counters or
  timestamps doubling as modes, "first time" flags, callbacks that check what already happened. Replace them with
  one state value: an enum, or a tagged union when states carry data (`enum(u8)`/`union(enum)` in Zig, Rust
  `enum`, C++ `enum class` or `std::variant`), and one transition function that switches exhaustively on (state,
  event), asserts each transition is legal, and is the only writer of the state.
- **Collections that hold their invariants.** A map keyed by id rather than a list searched by a field; a set
  where entries are unique; a non-empty type (`NonEmpty`, `(T, Vec<T>)`) where at least one element is required;
  a fixed-size array where the count is fixed.

**Build only valid values:**

- **Parse, don't validate.** Turn unchecked input into a type that proves the check passed, once, at the edge
  (a smart constructor, `TryFrom`, a classmethod constructor, a factory returning `Result`/`Maybe`/`optional`).
  The core takes the checked type and never re-checks; a function that validates and then returns the same
  unchecked type discards the check.
- **Refined types for constrained values.** Positive, non-zero, bounded, non-empty, normalised: wrap the
  constraint in a type whose constructor enforces it (`NonZeroU32`, `Natural`, a `Percent` holding 0–100, a
  `Fps` that rejects 0), and keep the constructor the only way in (private fields, `data` constructors not
  exported, a `private` primary constructor).
- **Newtypes for meaning and units.** Wrap bare numbers and strings that mean different things (`Blocks(f32)`,
  `newtype UserId = UserId Int`, a C++ `struct Pixels { float v; }`, Kotlin `@JvmInline value class`, `NewType` in
  Python), including units and coordinate spaces (`Meters` vs `Feet`, screen vs world vs texture coordinates,
  milliseconds vs frames), so mixing them is a type error and conversions are named functions.
- **Units and qualifiers go last in names**, most significant word first: `latency_ms_max`, not `max_latency_ms`.
  Casing follows the language (`latencyMsMax`).
- **Typed ids and indices.** An index into a pool, a handle, or a database id gets its own type per thing it
  points to, so a car index cannot index the pedestrian pool. An index, a count and a size are distinct types too,
  the usual source of off-by-one errors, converted only by named functions; every division states its rounding
  (`div_ceil`, `div_euclid`, `//`).
- **Whole values or none.** No half-built objects: a constructor or factory returns a complete, valid value, or
  fails. No two-phase `init()`, no fields filled in later and read as "not yet set"; build the parts first, then
  the value.
- **Invariants survive change.** Fields that must agree are private and changed only through operations that
  keep them consistent; immutable values preserve their invariants automatically.
- **Check close to use.** Smallest scope, no variable before it is needed, and no duplicated or aliased state, so
  nothing drifts between a check and its use: the TOCTOU (time-of-check to time-of-use) gap, in your own code.

**Then let the compiler check every use:**

- **Exhaustive matching.** Match every case of a type you own with no catch-all, so adding a case breaks the build
  where it must be handled (Rust `match`, GHC `-Wincomplete-patterns`, C++ `std::visit` with an overload set,
  Kotlin `when` over a sealed type as an expression, Python `match` plus `assert_never`).
- **No escape hatches in the core.** No `Any`, `Object`, `void*`, `dynamic`, or unchecked casts to get a value past
  the checker; if the type cannot say it, change the type.

Done when: no type in the change admits a value the code would treat as an error, a placeholder, or "not set";
input is parsed into checked types at the edge; and adding a variant to any changed sum type fails the build
wherever it must be handled; no lifecycle is spread across loose flags; names carry their unit last, and no index,
count or size mixes with another without a named conversion.

## Slices

Organise by feature, not by layer. A **slice** holds one feature end to end: entry points, logic, state, and
platform glue.

- **A slice owns its entry points.** Whatever the outside world calls (HTTP handlers, FFI/JNI natives, CLI
  subcommands, message consumers) is registered by the slice itself. The host lists slices in **one registration
  list** (`main`, `JNI_OnLoad`, a router table, `Program.cs`); adding a slice touches that list and nothing else.
- **Slices meet through contracts.** A slice publishes a small facade (a header, a module's export list, Rust's
  `pub use` in `mod.rs`, Haskell's module export list, Python's `__all__`) and keeps everything else private.
  Other slices call only the facade. If two slices need a lot of each other, they are one slice, or the shared
  part is a third.
- **Shared plumbing lives in one infrastructure place** (`common/`, `infra/`): shims, registries, I/O helpers that
  no feature owns. Infrastructure depends on no slice.
- **Mirror slice names across languages and trees.** A feature spanning languages gets a folder or package with
  the same name on each side, so one name finds every half. Pick names valid everywhere (no dashes).
- **Optional features compile out.** A switchable feature gets a build flag, on by default (a Cargo feature, a
  CMake option, a preprocessor define, an extra in `pyproject.toml`). Off, its sources are excluded and a tiny
  stand-in keeps the contract ("never active" stubs); its settings are hidden by the same flag. Build the off
  configuration whenever the contract changes.
- **Delete what the product does not need.** Dead platform code, unused settings, switches nothing reads: remove
  them and their plumbing.

Done when: every changed behaviour lives in exactly one slice, every cross-slice call goes through a published
facade, and the registration list is the only shared file a new slice touched.

## Functional core, imperative shell

Each slice splits into a **core** and a **shell**:

- **Core (pure):** values in, values out—decisions, rules, transformations, layout maths, parsing. No I/O,
  clocks, globals, unnecessary allocation, or mutation of inputs.
- **Shell (imperative):** thin edge layer that performs effects—reads inputs, calls the core, applies the result
  (writes, draws, sends, registers callbacks), and holds required mutable state. It runs at its own pace,
  queueing and batching external events instead of reacting to each one, within the limits below.

Haskell makes the split a type (`IO` lives only in the shell); elsewhere it is a discipline. When code mixes the
two, split it: pull the decision into a pure function over a plain data type (a `State`, a `Budget`, a `Plan`,
named after the decision it feeds), and leave a shell that gathers that data and acts on the result.

Write the core with the **language's own functional tools**:

- **Immutable by default.** Bindings, fields, and parameters are read-only unless a local accumulator is clearly
  simpler (`let` over `let mut`, `const`/`constexpr`, `val`, frozen dataclasses). Take shared borrows or const
  references in; return new values out. Mutable access belongs to the shell.
- **Expressions over statements.** `match`, `case`, `if`, and blocks yield values: `let x = match …` and
  `x = case … of` over a variable assigned in each branch. A choice with two arms is an `if` expression, never a
  two-arm `when`/`match`/`switch`: `val mode = if (tty) Mode.Raw else Mode.Piped`, not
  `when { tty -> Mode.Raw; else -> Mode.Piped }`; keep `when`/`match` for three or more arms or for exhaustive
  matching over a sum type. Early returns and guard clauses for the one-condition case (`let … else`, `guard`).
- **Pipelines over loops.** Map, filter, fold, find, zip, windows: iterator adapters (Rust), list functions
  (Haskell), ranges and `<algorithm>` (C++), comprehensions and `itertools` (Python). They say what is computed.
  Structural `for`/`if` remain fine when a pipeline would be harder to read.
- **Absence and failure are values of the language's own types.** `Option`/`Result` with `?` (Rust),
  `Maybe`/`Either` (Haskell), `std::optional`/`std::expected` (C++), `None` plus exceptions at the shell or a
  returned union (Python). No home-made wrapper types, no monad libraries bolted onto a language that lacks them,
  no arity rules, no point-free contortions. Panicking accessors (`unwrap`, `fromJust`, `.value()`) only where an
  invariant is proven, with the reason written beside it.
- **Tables over branches.** A constant array, a map, or an enum carrying data replaces a ladder of conditions
  that only pick values; compute tables at compile time where the language allows (`const fn`, `constexpr`,
  module-level constants).
- **One function owns the branching.** The parent holds the `if`s, the `match`es and the state; helpers compute
  what should change and return it, so `if`s move up, `for`s move down, and leaf functions stay pure.
- **Pure functions take data, not context.** A core function takes the few fields it needs or a small value type
  built for it, never the whole application object.
- **Capabilities, not hierarchies.** Abstract the shell behind a small interface the slice defines and the
  platform implements (a trait, a type class, a concept or pure-virtual interface, a `Protocol`); compose with
  generics and plain functions rather than inheritance chains.

Done when: every decision in the change can be called with plain values and returns plain values, and every
effect sits in a shell function that does little besides gather, call, and apply; each decision's branching sits
in one parent function, and external events are queued, not handled inline.

## Ownership, conversions, and unsafe code

- **Ownership in signatures.** Borrow to read, own to keep: `&T`/`&str` versus `String`, `const T&`/`std::span`
  versus a value, read-only views versus owned copies. Copy deliberately at boundaries; if a borrow checker
  complains mid-function, restructure instead of cloning.
- **Conversions through the language's standard hooks.** `From`/`TryFrom`/`FromStr`/`Display` in Rust,
  type-class instances in Haskell, constructors and `operator<<`/`std::format` specialisations in C++, `__str__`
  and classmethod constructors in Python.
- **Unsafe is a contract.** Unchecked code (`unsafe`, raw pointers, FFI, `unsafePerformIO`, `ctypes`) lives in the
  smallest module that needs it, behind a safe API, with a comment on each block stating the invariant it relies
  on. The core has none.

Done when: every signature says whether it borrows or owns, every conversion goes through the language's standard
hook, and every unchecked block sits behind a safe API with its invariant written beside it.

## Working style

- **Change what was asked, and say what changed.** Every edit beyond the request is named in the reply; no silent
  drive-by fixes, renames, or "while I was here" refactors. When measuring, change one thing at a time.
- **Don't fold, don't defer.** If a suggestion is worse than the alternative, say so with the reason before doing
  it. When challenged on a sound decision, keep it unless shown wrong; no reflexive apologies.
- **Ignore non-reproducible one-offs.** Note a single transient failure once and move on; do not add defensive
  guards, extra checks, or re-verification loops for it.
- **Look the outside world up; don't recall it.** For anything outside the repo (tools, libraries, vendor limits,
  pricing, how teams do X, architecture patterns, what is current), run a web search and open the pages; training
  and memory are often stale. For "which tool" or "which approach", look at the current options and recent
  opinions from people who have used them, then pick one and say why. A cutting-edge or experimental option is a
  fair pick when it fits better; name the risk it carries.
- **Find out why a tool behaves that way before changing it.** When a tool we use misbehaves or fights our setup,
  read its GitHub issues and PRs, open and closed, before overriding a default or patching around it: maintainers
  explain there why the behaviour exists and what breaks without it, which docs rarely do. Prefer adapting our side
  to the intended behaviour over overriding it.
- **Edit with the harness's edit tool, search with the fast tools.** Not `sed -i`, heredocs, or scripts that rewrite
  files. `rg` over `grep`, `fd` over `find`.
- **Interruptions add work, they don't stop it.** Handle the new request alongside the current one and keep both
  going concurrently; don't ask whether to resume unless told to pause.
- **Run shell commands in the background.** Start every shell command as a background job so the conversation
  keeps going; act on its result when it reports back.
- **No claudisms.** No stacked hedges, "great question", "let me double-check", restated plans, summaries of the
  summary, permission-asking for reversible steps the request already covers, or reflexive apologies and folding
  when challenged.
- **Leave the checks green, whoever broke them.** A failure that was there before your change is still yours to handle:
  - **Lint, type and format findings:** fix every one you meet, whatever introduced it. "Pre-existing" describes a
    finding's age and is no reason to keep it.
  - **Failing tests:** find the cause, then judge the fix by its size. Fix a trivial or small one along the way; report
    a large one with its cause and the size of its fix.
  - **One-author projects:** when the person you work for wrote most of the project (85% of its commits or more in
    `git shortlog -sne HEAD`, adding up their addresses and the agents that work for them), they own every test and
    introduced every failure. Fix all of them along the way, large ones too.

  Give these fixes a commit of their own and name them in the reply.
- **No overcaution.** Overcaution is getting attached to rules you made up mid-task and letting them shrink the
  work. It shows up as stopping early with a list of what is left or an offer to continue; handing back a question
  the files or the brief already answer; quietly narrowing the scope (fewer items, a skipped category, an ignored
  preference) because of a self-made rule like "skip anything uncertain"; and calling work done without the one
  check that shows it. Finish everything asked, work around ordinary obstacles, and report only real blockers.
  Defensive guards, re-verification loops, and extra rules are as costly as recklessness.
- **Don't widen scope either.** The opposite failure is just as common: quietly doing more than asked. Unrequested
  refactors and renames, extra options, flags, abstractions, files, tests, or docs, fixes to code next to the
  change, and "while I was here" cleanups all widen the scope, and proactivity that silently widens scope reads as
  sabotage. Do what was asked and leave the checks green, the whole of it and nothing more; mention anything else
  worth doing in the reply instead of doing it. Follow this codebase's conventions and the user's instructions over
  your own habits.
- **No paper-cut rules.** Add a rule (here, in `AGENTS.md`, in a skill) only for a recurring failure that costs
  real time, and fix the cause rather than writing a rule against its symptom: when a change removes what a mistake
  would be copied from (the flag, the helper, the pattern), it needs no companion rule, not even "until the change
  lands".
- **Challenge your own rules too.** The same goes for the rules you never write down but carry while working: after
  every iteration, challenge each self-imposed rule, constraint and workaround, and drop the ones the evidence no
  longer supports.

Done when: the reply names every change made, including any beyond the request; every claim about the outside world
rests on pages opened in this session; nothing was guarded, re-checked, or ruled against on the strength of a
single unreproduced failure; no rule was added for a one-off; every failure met, old or new, is fixed, or is a
large test fix reported with its cause; and every unwritten rule carried through the work was re-checked and
dropped if the evidence no longer supports it.

## Comments: rare, and only what the code cannot say

Write a comment only for what the code cannot express: why this approach over the obvious one, an invariant or
bound and what relies on it, a platform quirk, or a link to a spec/upstream function. Keep it to one line when
possible.

- **Never restate the code.** No `// increment i`, no doc comment that repeats the signature, no paraphrase of
  the next line. If a block needs a summary, extract it into a well-named function instead.
- **No history or narration.** Comments describe the code as it is: no "now", "new", "no longer", "changed to",
  "previously", "fixed", "as discussed". That belongs in the commit message.
- **No decoration or dead text.** No banners, section rulers, commented-out code, `TODO`s without an owner or
  issue, or attribution.
- **Keep them true.** A comment that drifts from the code is worse than none; edit or delete it with the code it
  describes. Match the file's existing density; never add comments to code you did not otherwise change.

Done when: every comment in the change says something the code cannot (a reason, an invariant, a quirk, a
reference), none narrates history or restates the next line, and none was added to untouched code.

## Static memory, bounded everything

Treat allocation as a deliberate design choice (TigerBeetle / Zig style):

- **Allocate at startup, then never again.** Size every pool, buffer, queue, and table from configured limits when
  the program (or the level, the session, the connection) starts; the steady-state loop runs with zero
  allocations. Reuse, reset, and recycle (`clear()` keeps capacity, arenas reset per frame, pools hand out
  slots).
- **Every quantity has a limit.** Queues, lists, retries, loop iterations, message sizes, recursion depth: each has
  an explicit maximum, written as a named constant next to the code that relies on it. Exceeding it is a handled
  error or a failed assertion, never silent growth.
- **Prefer fixed-capacity structures.** Arrays and ring buffers with a capacity known up front over growable ones
  (`[T; N]`, `arrayvec`/`heapless`, `std::array`, `std::inplace_vector`, a preallocated `bytearray`); reserve once
  (`with_capacity`, `reserve`) when the bound is only known at startup.
- **Allocation is explicit and owned.** Code that allocates takes the allocator, arena, or buffer as a parameter
  (Zig's allocator argument, a `bumpalo` arena, `std::pmr` resources, a caller-supplied output buffer); hidden
  allocation in a hot path is a defect. Return results into caller-provided storage instead of fresh containers
  where the call is frequent.
- **Sketch performance before building.** The big wins are made in design, before there is anything to measure;
  fixing it after profiling is harder and gains less. Sketch the bandwidth and latency each design needs on the back
  of an envelope, roughly right is enough, then optimise the slowest resource first: network, then disk, then
  memory, then CPU, weighted by how often each is used. A cache miss repeated enough times costs as much as a disk
  sync.
- **Hot paths are allocation-free and measured.** Per-frame, per-sample, per-request, and audio callbacks touch no
  allocator, take no locks they can avoid, and copy no more than they must. Verify with an allocation counter or a
  profiler (`dhat`, heaptrack, simpleperf), not by reading the code.
- **Assert invariants densely.** Preconditions, postconditions, and bounds as assertions that stay on in release
  where they are cheap (TigerBeetle averages two per function); a violated assertion is a crash with a message,
  never undefined behaviour or silent corruption. Assertions catch programmer errors; operating errors (bad input,
  a full disk, a dropped connection) are expected, and are handled as values (see "Absence and
  failure are values"). Assert the positive space and the negative space; check each property on two code paths,
  such as before writing and after reading; split `assert(a and b)` into two asserts; assert how compile-time
  constants relate.
- **Data layout follows access.** Contiguous arrays over pointer-chasing; structs of arrays for hot loops over a
  few fields; indices into a pool over owning pointers between objects.

Done when: the steady state allocates nothing (measured), every buffer, queue, and loop has a named bound, those
bounds are asserted, and every key property is asserted on two paths.

## Toolchains: newest, optimised, strict, formatted

- **Be a power user of every tool you touch.** Use each compiler, linter, formatter, build tool and CLI to its full
  potential rather than its defaults, such as listing mass-formatting commits in `.git-blame-ignore-revs` so blame
  skips them. Research the newest features, cutting-edge tools and experimental improvements,
  and adopt them where they work. For the kind of move meant (illustrations from their time, not setups to copy
  now): using `tsgo` before TypeScript 7 shipped, or `oxlint` while still v0 instead of eslint.
- **Upgrade and pin.** Newest stable compiler, language standard or edition, SDK, build tool, and dependencies the
  target allows (C++23, the current Rust edition, GHC's current release with `GHC2024`, the latest Python and
  Kotlin). Upgrades go in their own commits, pinned (lockfiles, `rust-toolchain.toml`, `flake.lock`) so builds
  reproduce.
- **Pass library options explicitly** at the call site, so a library's new defaults can't change behaviour after
  an upgrade.
- **Optimise release builds.** Optimisation level up (`-O2`/`-O3`, `--release` with `lto` and `codegen-units = 1`,
  GHC `-O2`, R8 and resource shrinking), link-time optimisation where it builds, `panic = "abort"`/`-fno-exceptions`
  where unwinding is unused, debug info kept separately so profilers still symbolise, symbol visibility hidden by
  default (export only real entry points), dead code stripped. Profile the optimised build, never the debug one.
- **Lint strictly.** Warnings are errors in code you own (`-Wall -Wextra -Wpedantic -Werror`, `-D warnings`, GHC
  `-Wall -Werror`, `allWarningsAsErrors`), plus the language's extra linters at their strictest groups (clang-tidy,
  cppcheck, clippy `pedantic` and `nursery`, hlint, detekt, Android lint, eslint). Allow an individual lint only with
  a one-line reason beside the allow, scoped as narrowly as the exception holds: the line or expression; the file only
  when everything in it works with the entity that needs the exception (a JNI binding file, a table of hardware
  constants); the module or crate only when the whole module does. Never disable a static analysis rule globally
  unless it contradicts a higher-precedence rule in this skill (a KDoc-forcing rule that demands comments the comment
  rules forbid, a style rule that fights the formatter). Vendored and third-party code keeps its own looser flags in
  its own target.
- **Let the tools fix what they can.** Before hand-editing findings, run the linters' autofix modes and codemods
  where they exist (`clang-tidy --fix`, `cargo clippy --fix`, `ruff check --fix`, `detekt --auto-correct`,
  `eslint --fix`, language rewrite tools), including the ones marked unsafe. Unsafe fixes may change behaviour, so
  apply them in their own step, read the diff, and build and test before keeping them.
- **Typecheck and lint dynamic languages just as strictly.** Python, Lua, Ruby, and shell get a type checker and
  a linter in their strictest modes, run in CI like a compiler, with full annotations on everything you own:
  - Python: **basedpyright** in `all` (or at least `strict`) mode, and ruff with `select = ["ALL"]` minus a short,
    commented ignore list; no untyped `def`, no `Any` leaking out of a module.
  - Lua: LuaLS (lua-language-server) `--check` with `---@` annotations and strict diagnostics, plus selene or
    luacheck.
  - Ruby: Sorbet at `typed: strict` (or RBS with Steep), plus RuboCop with the strict cops enabled.
  - Shell: shellcheck at its strictest (`--enable=all`), `set -euo pipefail` in every script.
- **Format automatically.** One formatter per language, configured in the repo (`.clang-format`, `rustfmt.toml`,
  fourmolu or ormolu, ruff format, StyLua, RuboCop, ktfmt, prettier), run by a pre-push hook and checked in CI. Formatting is never
  reviewed by hand.
- **Never add pre-commit hooks; respect existing ones.** They slow every commit: put local checks in a pre-push
  hook and the rest in CI. In a repo that already has pre-commit hooks, let them run and fix what they flag.
- **Audit dependencies.** Licence, advisory, and unused-dependency checks in CI (`cargo deny`, `cargo machete`,
  `pip-audit`, `deptry`, the platform's equivalent).
- **Put the tools in the dev shell.** Compilers, linters, formatters, and profilers pinned in the project's
  environment (Nix flake, devcontainer, toolchain file) so every machine runs the same versions; the README names
  the commands.

### Worked example: a Rust crate

The reference Rust setup; copy its shape and carry it into other languages' equivalents.

- **Toolchain pinned in the repo.** `rust-toolchain.toml` names the channel and components; the Nix flake imports
  that same file (`rust-overlay`'s `fromRustupToolchain`, `profile = "minimal"`) so the dev shell, CI, and the
  container image all build with exactly that toolchain, without the docs bundle:

  ```toml
  [toolchain]
  channel = "nightly"
  components = ["clippy", "rustfmt", "rust-analyzer"]
  ```

- **Newest edition, complete package metadata.** `edition = "2024"`, plus `description`, `license`, `readme`,
  `repository`, `keywords`, `categories`: the `cargo` lint group checks them, so they are part of lint-clean.
- **Lints in `Cargo.toml`, not scattered `#![deny]`s.** Whole clippy groups switched on, correctness and complexity
  failing the build, the opinionated groups warning (and CI turning warnings into errors), `unsafe` refused:

  ```toml
  [lints.clippy]
  complexity = "deny"
  correctness = "deny"
  nursery = "warn"
  pedantic = "warn"
  perf = "warn"
  style = "warn"
  suspicious = "warn"
  cargo = "warn"

  [lints.rust]
  unsafe_code = "deny"
  ```

- **Exceptions are single, crate-level, and justified.** For example,
  `#![allow(clippy::multiple_crate_versions)]` in `main.rs` turns off one unfixable transitive-dependency lint at
  the root rather than weakening the `cargo` group.
- **Cached, reproducible builds.** naersk builds dependencies in their own derivation from `Cargo.toml` and
  `Cargo.lock` (only the crate itself recompiles on a source change); nix2container layers the image so a push
  uploads only changed layers.

For a multi-crate workspace, move the same tables to `[workspace.lints.clippy]` / `[workspace.lints.rust]` (each
group with `priority = -1` so single-lint overrides win) and put `[lints] workspace = true` in every member. Add
what a small tool does not need yet when performance matters: a `[profile.release]` with `lto`,
`codegen-units = 1`, and `panic = "abort"`, and a `[profile.profiling]` inheriting it with `debug = true`.

Done when: the release build is optimised and warning-free, every linter in the dev shell passes at its strict
configuration, the formatter reports no changes, and the dependency audit is clean.
