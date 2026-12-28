---
name: upstream
description:
  Build on code that someone else owns and stay able to take their next version. Use when patching a dependency, when
  choosing between contributing, forking and patching, when adding an optional mod to an existing app or game, when
  porting a program to another platform, or when moving to a newer upstream.
license: CC-BY-4.0
---

# Upstream

Every changed line of someone else's code is paid for again at each of its updates. Change few, and keep your own code
in your own files.

## Choose how to carry a change

Take the first that fits:

1. **Use it as it is,** through its settings and public API.
2. **Contribute it.** Until it is released, carry it as a patch with the pull request's link.
3. **Fork it with its history** and merge upstream's updates in.
4. **Keep a patch series over a pinned commit,** as Chromium's forks do, only for a hostile upstream: one that takes no
   contributions or cannot be built upon.

## Patches

- **A patch is a hook.** It adds a call that asks a question with a neutral answer; the work is in your own slice.
- **One purpose each,** in a folder by kind: `port`, `features`, `mods`, `fixes`. Regenerate them with a tool.
- **Move the pin on a schedule,** in a job that applies, builds and opens a pull request. Drop what upstream adopted.

Done when: the series applies without fuzz, and no patch holds logic that could live in your tree.

## Mods

- **The original is the default.** A mod is off until picked, and a build switch leaves it out completely.
- **One contract:** its default, its settings, its rows on the settings page, and one function that applies them. The
  host has one list of mods, and mods do not know each other.
- **Build each mod left out, then all of them.** That last build is the original.

Done when: adding the mod touched its own folder, its patch and one line of the list.

## Ports

- **Run first, improve later.** Stand in for the old platform at its edge, with only what the original calls.
- **Compare with the original:** same input, same output, saves and messages readable both ways. Assert structure sizes,
  integer widths, byte order and frame rate.
- **Fix the original's bugs one patch at a time,** matching exactly the broken data or call.

Done when: the original's own data runs to the end, and each difference is a named mod or fix.

## Before publishing

Check the licence, credit upstream, and use your own name, id, icon, signing key, update address and bug tracker.
