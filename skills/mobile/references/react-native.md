# React Native

Native code, builds and measuring follow [android.md](android.md) and [ios.md](ios.md). This is what React Native adds.

## Native, from JavaScript

- **Look for the system's component first:** the platform's own through Expo UI (SwiftUI, Compose), then
  `react-native-screens` for bars, tabs and sheets, then a small local Expo module. A drawing in JavaScript comes last.
- **Split by file, not by `if`:** `card.tsx`, `card.android.tsx`, `card.ios.tsx`. All of them have the same props, and
  the decisions are in a file they share.
- **A view of your own has one owner for each value.** Text and scroll position live on the native side; JavaScript
  sends a value only when it differs from the last one it heard, or typing jumps.
- **Gestures and what follows the finger run on the UI thread** (Reanimated, Gesture Handler). JavaScript hears the end.
- **Animate `transform` and `opacity`.** Changing width, height or margins lays the page out again for each frame.

## Speed

- **Judge a release build,** without `console` calls. A development build says nothing about speed.
- **Lists hold only the rows on screen:** a recycling list, stable keys, rows that take plain values.
- **Turn the React Compiler on** and drop hand-written `memo`, `useMemo` and `useCallback`. Fix what it reports instead
  of skipping the file.
- **Subscribe to the smallest value.** A component that reads a whole store renders for every change in it. While text
  streams in, join the pieces to a few updates a second, and render only the last block.
- **Screens that are covered stop working:** freeze them, and end their timers, polls and animations.
- **Start:** load only the first screen's code, inline `require`s, and keep the splash until the first real frame.
- **JavaScript's profile in a release build** needs a sampling profiler built in, such as
  `react-native-release-profiler`. React Native DevTools is for development builds. Native threads show in simpleperf
  and Instruments.

## Size and builds

- **Read the bundle** with Expo Atlas, largest module first. Its file contains your source: treat it so.
- **What is unused goes only when the bundler can see it:** ES modules, `Platform` imported straight from
  `react-native`, `__DEV__` for development code. Code for the browser is in files that only the browser's build reads.
- **Rebuild native code only when it changed.** Compare Expo's fingerprint, and repack the last build with new
  JavaScript for tests and reviews. A release is always built whole.
- **Generated `android/` and `ios/` are not edited.** A change goes in a config plugin, with a check that the generated
  project contains it.
- **Patch a package by platform folder,** with the upstream issue's link, and look at the patch at each upgrade.

## Tests

- Test whole screens with only the network and native modules replaced. Replace a native module by one stand-in next to
  its contract, shared by all tests.
- Lint what the platform cannot tell you: a label for each control, text outside the code, no text beside a `<Text>`.
- What only shows in the native view (a badge, the keyboard, a sheet's height) is looked at on a device. Say so in the
  summary.
