---
name: mobile
description:
  Build and tune iPhone and Android apps in any framework, so that they feel native, are seen working on a device, and
  cost little battery. Use when building or restyling a mobile screen, component or gesture, when porting a web feature
  or a design to a phone, when driving a phone, emulator or simulator, when an app is slow, large, or busy while idle,
  or when setting up its build, checks or shared libraries.
license: CC-BY-4.0
---

# Mobile

Four parts; a task needs the ones it touches. End-to-end flows have their own skill, `maestro`, and code that you take
from another project has `upstream`.

Read the reference of what you work on before you change its build, checks or native code, or measure it:

- Android: [references/android.md](references/android.md)
- iPhone: [references/ios.md](references/ios.md)
- React Native: [references/react-native.md](references/react-native.md), then the platform's

## Native

- **Docs first.** Before building a component or a gesture, open its page in Apple's Human Interface Guidelines or in
  the Compose and Material docs. Where sources disagree, the platform decides behaviour and components, and the design
  decides content, wording, colour and type. Name each place where you left the design.
- **Use the system's own component.** Call the real one: `UINavigationBar`, Compose's `Badge`, the system's sheet. A
  drawing that resembles it misses its motion, accessibility and next redesign. Draw your own only when the system has
  none or the library cannot reach it, and say which.
- **Restyling keeps every function.** List the controls and gestures before the change and find each one after it.
- **Each platform gets its own look over shared logic.** Decisions live in shared code, looks in platform files.
- **Lay out for a hand.** The most used controls sit in reach of a thumb. What is a side panel on a desktop is a full
  screen here. Touch targets are at least 44 pt on iOS and 48 dp on Android.
- **Every gesture has one owner.** The innermost area under the finger takes the swipe and keeps it at its ends, so that
  the page around it stays still. A drag shows progress from its first pixels, and a button does the same thing.
- **Quick work shows no spinner.** Hold a loading indicator back for about 200 ms; a shorter wait would only flash it.
- **Look at the hard states:** dark and light, largest text, longest name, one row, no rows, failure, offline, keyboard
  open, reduced motion, page scrolled.

Done when: each component is the system's or is named with the reason it is not, no earlier function is missing, and
every hard state that applies was looked at on both platforms.

## Devices

- **An emulator or simulator is the default.** Someone's own phone is for what they allowed, for as long as they said.
- **On a person's phone, check before every tap** that the right app is in front and that no call or other window covers
  the target; otherwise stop. Keep the screen unlocked, other apps alone, and put back every setting you changed.
- **Judge the release build.** Debug builds are slower and hide what minifying breaks. For testing by hand, make a
  release build with every assertion on, so that a broken rule stops the app instead of passing by.
- **Seen, then said.** Something works once you saw its effect on the screen. A setting that was written is not yet a
  setting that is applied: type on the keyboard, reopen the app, restart the device.
- **Record what is short.** For a flash, a jump or an animation, record the screen and step through the frames.
- **Run one heavy job at a time.** A native build beside an emulator starves both, and timings taken then mean nothing.
- **Leave nothing behind.** Remove your files, stop what you started. Shut an emulator down from inside
  (`sync; reboot -p`), because killing it loses its last writes.

Done when: the report says what was seen, on which device and build, and what was not looked at.

## Speed, size and battery

- **Measure first and last, the same way:** release build, same device, same data, same script, one change at a time.
  Report both numbers. A gain too small to measure is not a gain.
- **Start with idle.** Leave the app open and untouched, then in the background: both should be near zero. For each
  thread that wakes, find the timer and replace it with an event. What cannot be an event gets a limit.
- **Keep the meter out of the reading.** Dumping the screen's hierarchy costs the app CPU, so read counters around the
  action and look at the screen afterwards. Per-thread CPU time tells more than a percentage from `top`.
- **Decide what a frame may cost, as data.** One value holds the frame rate, effects and quality allowed now, worked out
  from the screen shown and the battery saver, and the drawing code only reads it. A still menu needs fewer frames than
  a moving scene, and an unchanged picture needs none.
- **Let a build prove that a hot path allocates nothing.** It stops the app with a stack trace when a frame or an audio
  callback allocates after warming up. Reading the code does not prove it.
- **Count time on a clock that cannot be set.** Timeouts and grants use the monotonic clock, and the boot id when they
  outlive a restart.
- **Do only the work that is seen.** Draw the visible rows, prepare a detail when it is opened, load one page without
  decoding the whole list, and join a burst of updates into a few redraws a second.
- **Compile the start ahead.** When launch is slow, ship a profile of it, recorded on a device from the real first
  screens.
- **Size: list what ships, largest first.** Then shrink code and resources, cut fonts to the weights in use, and
  download large models or media after install.
- **Support every processor type the platform builds by default,** and let the store give each phone only its own. A
  feature that one type cannot run is hidden there, and that was seen on such a device.

Done when: before and after stand side by side, taken the same way, and idle was measured in front and in background.

## Setup and reuse

- **One command runs every check,** locally and in CI, in the pinned toolchain. It stops at the first failure and names
  it.
- **Turn a convention into a check.** When a rule of this codebase was broken once and can be seen in the source, write
  the lint rule: every button has a label, every stored file is declared, platform code stays in its folder, every
  method called by name from native code has a keep rule.
- **Put screen behaviour in pure functions** (where a sheet settles, which tab a swipe lands on, what a drag reorders)
  and test them without a device. The view only measures and draws.
- **Test a contract once, against each implementation.** The in-memory store that tests use passes the same tests as the
  real one.
- **Declare what is stored.** One list names each file, setting and database, and says whether a backup has it. Backup,
  restore, migration and deletion read that list.
- **Give shared code its own repository when a second app needs it.** Apps pin a released version, and a local setting
  points to the working copy while you change both. Until then it is a slice.
- **Your repositories share one setup:** the same toolchain pin, formatter settings and check script, moved together.

Done when: a fresh clone builds and passes with one command, and each rule that this change relies on fails a check when
it is broken.
