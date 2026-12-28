# iPhone: tools and build

Look up current versions; the settings below are what matters.

## Build

- **Release:** whole-module compilation, link-time optimisation of your own C and C++, dead code stripped, symbols
  stripped into a dSYM that you keep for crash reports.
- **Processor types:** `arm64` for phones, `arm64` and `x86_64` for the simulator while Xcode offers both.
  `ONLY_ACTIVE_ARCH` belongs in debug builds alone. The App Store thins the rest.
- **Profiling:** the scheme's Profile action uses the release configuration. Apple lets Instruments attach to a build
  signed for development, not to one from TestFlight or the App Store.
- **Fast builds:** `COMPILATION_CACHE_ENABLE_CACHING`, one derived-data folder kept between CI runs, and libraries as
  prebuilt XCFrameworks where their authors ship them.
- **Your libraries:** Swift packages pinned to a tag, overridden by a local path while you change both.
- **Optional slices:** a target or package trait each, with its own resources. A flag set in an `.xcconfig` file can be
  read in a review; one set in the project file cannot.
- **Signing identities belong to people.** Take the app id and team from the environment, so that a personal account
  never registers the company's id.

## Checks

- **Swift:** language mode 6, `SWIFT_STRICT_CONCURRENCY = complete`, `SWIFT_STRICT_MEMORY_SAFETY` for code with unsafe
  pointers, warnings as errors in your own targets.
- **Style:** `swift-format lint --strict`, and SwiftLint with every rule on and its exceptions in one file with reasons.
- **Static analysis:** `xcodebuild analyze` on the release configuration, in deep mode. Third-party warnings are
  filtered by path, yours fail.
- **Unused code:** Periphery.
- **Sanitizers:** Thread and Address Sanitizer in their own test runs, never together.
- **Files the system reads:** `plutil -lint` on property lists, and the privacy manifest against what the app really
  uses.
- **Texts:** the double-length and right-to-left pseudo-languages, set in the scheme.

## Measuring

- **On a real phone.** The simulator runs on the Mac's processor: fine for looks and behaviour, worthless for numbers.
- **CPU, from the shell:**
  `xcrun xctrace record --instrument 'CPU Profiler' --attach <app> --time-limit 10s --output run.trace`, then
  `xcrun xctrace export --input run.trace --toc` and `--xpath` for the table you need.
- **Regressions:** `XCTApplicationLaunchMetric`, `XCTCPUMetric`, `XCTMemoryMetric` and `XCTHitchMetric` in performance
  tests; `OSSignposter` around your own work gives it a row in Instruments.
- **Power:** the Power Profiler instrument, iOS 26 or later. It reads zero while the phone charges, so record on the
  phone (Settings > Developer > Performance Trace) and open the file afterwards.
- **From users:** MetricKit's daily reports, on devices only.
- **Size:** export the archive with `thinning` set to `<thin-for-all-variants>` and read `App Thinning Size Report.txt`.
- **120 Hz on iPhone** needs `CADisableMinimumFrameDurationOnPhone` in `Info.plist` for what you animate yourself. Ask
  for a range with `preferredFrameRateRange`, and for the top of it only while something moves fast.

## Screen edges

- Lay out inside the safe area and draw to the edges. Look at it with the Dynamic Island, with the keyboard open, and on
  a phone with a home button if you support one.
- Bars and sheets of the system bring glass, scroll edges and large titles with them. A custom title view loses these.
- On iOS 26 and later, glass is for controls that float over content, never for the content. Look at the version before
  it too: there the same control needs a solid surface.
