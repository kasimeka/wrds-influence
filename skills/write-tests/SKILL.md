---
name: write-tests
description: Write hermetic tests in any language or framework, ones that give the same result alone, in any order, in parallel, on any date and machine, and go red only when the product breaks. Use when adding, changing or reviewing tests, fixtures, factories, mocks or seed data, or when a test is flaky, slow, order-dependent, or passes locally but fails in CI.
license: CC-BY-4.0
---

# Hermetic tests

A **hermetic** test decides its own result. Nothing outside it can change the outcome: the tests that ran before, the
worker it landed on, today's date, the machine's load, a local config value, a service on the internet. When it goes
red, the product broke.

Two sources run through this file. Quotes marked **[TS]** are from
[TigerStyle](https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/TIGER_STYLE.md). The incidents are real ones,
from a large web backend's suite run in parallel against several databases. Take the principle from each and apply it
with your own stack's tools. The repo's testing docs win on commands, fixtures, file layout and time limits: read them
first.

Priority order when rules conflict: **proves something** > **hermetic** > **fast** > **short**. A fast, stable test that
cannot fail is worth nothing.

## Make it able to fail

- **See it red.** Break the line under test, run, watch the test fail for the reason you expect, restore the line.
- **Prove the branch was reached.** A "failing tracker never breaks signup" test passed because its setup meant nothing
  was ever sent. Something *not* happening can be true for the wrong reason, so also assert a sign that the code
  got there: the call was attempted, the counter moved, the log line appeared.
- **Put the failure first.** To prove one bad item does not stop a batch, place it before the good one.
- **Fail the way the real thing fails.** A mocked database error leaves the transaction healthy, so it cannot prove a
  savepoint works; running `SELECT 1/0` can. Raise the library's own error type.
- **Check the result by a second route.** "For every property you want to enforce, try to find at least two different code
  paths where an assertion can be added." [TS] Write through the API and read from storage; encode, then decode; compare
  the fast version with a naive one. Copying the implementation's formula into the test is the same route twice.
- **One home per behaviour.** Delete a test that repeats coverage held elsewhere.

Done when: you have seen each new test fail, and each would catch a bug no other test catches.

## Test features, through one narrow door

- **Pass the neural network test.** The suite should still be usable if the whole implementation were swapped for an
  opaque neural network. Call the public boundary and assert what a caller can see. A test tied to a private helper
  breaks on a rename that changes nothing.
- **Wrap the call in a `check` function.** It takes input and expected output, makes the call and compares. When the
  signature changes, one function changes instead of fifty tests, and a new case costs one line. Table tests (Go),
  `parametrize` (pytest) and `it.each` (Jest) are the same idea.
- **Keep logic free of I/O.** A decision that takes values and returns values needs no database, mock or clock. If the
  setup is longer than the test, split the code before adding another mock.
- **Snapshot large output.** When the result is text, JSON or a rendered tree, compare it with a stored value the tool can
  rewrite (`insta` in Rust, `syrupy` in Python, Jest snapshots). Mask volatile fields such as timestamps, keep it small
  enough to review, and read every line of an updated snapshot: accepting it unread approves the bug.
- **Say what and how at the top.** "When writing a test, think of writing a description at the top to explain the goal and
  methodology of the test" [TS]. The name covers a simple test; a race test needs the paragraph.

Done when: an internal rewrite that keeps behaviour would leave every test untouched.

## Own all the state

Most flakes are one test reading what another left behind. List what the test touches, and ask of each: who else shares
it, and what puts it back?

| State | The trap | What you do |
| --- | --- | --- |
| Database rows | A rollback covers one store only: not ClickHouse, Redis, files, or code that commits | Reset the others in the fixture; assert on rows you created |
| Generated ids | Sequences survive a rollback, so ids depend on what ran before | Treat ids as arbitrary numbers |
| Caches, queues, buckets | Keys built from ids collide between tests and workers | One namespace per worker; clear before and after |
| Singletons, memoised functions, globals | Last for the whole process | Replace through a tool that restores them |
| Env, settings, locale, working directory | Same, and different on each machine | Set explicitly, inside a scope |
| Threads, timers, servers | Outlive the test and disturb the next one | Stop and join before the test returns |

- **Undo is structural.** Cleanup belongs to whatever made the change: `with`, `defer`, RAII, a fixture's teardown,
  `t.Cleanup`. It then runs when the test fails too. A hand-assigned mock of a process-wide database client once broke
  dozens of tests in unrelated features, with nothing in the tracebacks pointing back.
- **Assert on your rows, not the table.** `live_accounts() == {a}` fails on any leftover row. Filter to what you created.
- **Never mix generated ids with hand-written ones.** A seed used `200 + parent.id` beside a literal `300`. Once the
  sequence reached 100, two rows merged, on some workers, some of the time.
- **State every precondition.** Create what must exist and delete what must not. Databases built from migrations hold rows
  that databases built from models lack.
- **Share a big fixture only with readers.** Any test that writes takes its own copy. Check the order too: wider-scoped
  fixtures usually run before the per-test stubs, and reach the real service.

Done when: for each row of the table the test touches, you can point at the line that resets or scopes it.

## Control time, order and chance

TigerBeetle's simulator is the standard to aim at: "all non-deterministic parts of the system are stubbed out. This
includes the clock, network, and disk operations." ([VOPR](https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/internals/vopr.md))

- **One clock.** Pass the time in, or freeze it. A fixed date compared with the real clock passes until a "last 5 days"
  window moves past it, then fails with no code change. Freeze both or derive both.
- **Wait for the event, never for a duration.** Use a barrier, latch, channel or join. A sleep is too short on a loaded
  machine and wasted on a fast one. To prove two things overlap, make each wait until both have started.
- **Force the interleaving.** A race test that relies on luck also passes without the lock. Hold each side at the critical
  point, then remove the lock and see it go red.
- **Bound every wait.** "Put a limit on everything" [TS]: waits, retries, loops and generated sizes. A deadlock then fails
  in seconds instead of hanging CI.
- **Order is promised or it is noise.** If the API promises an order, assert the sequence; if not, compare as a set. When
  only the order fails, look for a missing tiebreaker in the product before sorting in the test.
- **Randomness has a seed, and the failure prints it.** A random test is hermetic when its seed is an input you can replay.

Done when: moving the date a year, shuffling the suite and running it on a loaded machine leave the result unchanged, and
any random failure replays from its output.

## Double the edge, run the middle

- **Double what you do not own.** Payments, email, LLMs and other companies' APIs are replaced. Your own database, cache,
  serializers and authorization run for real.
- **Block the internet in the test process.** Make a refused connection fail the test even when the code swallows the
  error. One suite that added this found tests quietly calling a payment provider, a search API and an internal service.
- **Replace the name the caller uses.** In Python, `from x import load` copies the name, so patch `caller.load`. ES modules
  and static linking have their own version of this trap. Assert that the double was called.
- **Follow the whole path.** The leaking call is often in a commit hook, signal or background job. Error paths need the
  double too: an unpatched client retries with real backoff.
- **Keep the seam small.** A double is a claim about how the real thing behaves, and a wide one is often wrong. Prefer one
  in-memory fake behind a narrow interface to ten mocks of its methods.

Done when: every outside call on the path has a double, each double is shown to be used, and nothing of yours is mocked
only to make setup easier.

## Keep it fast by doing less

I/O, waiting and repeated setup make tests slow; the amount of code under test rarely does.

- **Batch.** "Amortize network, disk, memory and CPU costs by batching accesses." [TS] Create all rows, then write once. One
  fixture went from 252 single inserts to 2.
- **Do one-time work once.** Schema builds, repo scans and slow imports go in process-wide setup and are read-only after.
- **Shrink the numbers, keep the proportions.** A 0.4s deadline against a 3.4s trickle proves what the production values
  would.
- **Measure alone.** In a parallel run, a slow test may only have busy neighbours.

Done when: the test meets the repo's time limit when run alone.

## When a test is already broken

Find the cause before changing anything. Rerunning until green, adding a retry or sleep, raising the timeout, loosening
the assertion and skipping the test all hide it.

| Symptom | Look for |
| --- | --- |
| Passes alone, fails in the suite | Leaked global, cache or row; an id collision |
| Fails alone, passes in the suite | It relies on state another test created |
| Fails on some runs only | Id collision, unordered results, a real race, a sleep, an unprinted seed |
| Started failing with no code change | A fixed date crossed a window; an unpinned dependency or outside service |
| Passes locally, fails in CI | Missing secret, placeholder config, fewer cores, a differently built database, file-name case |
| Slow only when it runs first | One-time work inside the test body |
| Hangs | An unbounded wait, or a thread that was never joined |

To find a leaker, run the failing order and halve the tests before it until one is left. A flake can also be a true
product race: prove it is the test's fault before editing the test. Fix the cause where it lives. The id collision above
was first patched in one test, then came back in others until the shared helper was fixed.

Done when: one sentence states the cause and explains every symptom seen.

## Before you finish

1. Run the new tests alone, then with their neighbours in parallel, then the full suite.
2. Run a new concurrent, timed or random test many times over.
3. Report what ran and what it printed, including anything skipped.

Done when: every run is green on the first try. A rerun that turned green is a flake you just found.
