# Android: tools and build

Look up current versions; the settings below are what matters.

## Build

- **Release:** R8 in full mode, resource shrinking and the optimising default rules. Keep line numbers for stack traces.
- **Processor types:** `arm64-v8a`, `armeabi-v7a`, `x86_64` and `x86`, in an app bundle, so that each phone downloads
  one. An APK sent by hand holds them all. While you work, build only the type of the device in front of you.
- **Profiling:** a build type equal to release, plus `isProfileable = true`. It is what every measurement uses.
- **Keep rules:** R8 removes what only native code or reflection calls, and the app then fails on the phone alone. Each
  such name has a rule and a check that finds the missing ones.
- **Fast builds:** configuration cache, build cache and parallel projects on; `ccache` for C and C++, with its base
  folder at the checkout; one copy of fetched native sources for all variants.
- **Your libraries:** `includeBuild` with a dependency substitution, fetched at a tag. A key in `local.properties` swaps
  in the working copy.
- **Optional slices:** one list in the build file gives each its Gradle property, `BuildConfig` flag, native switch,
  sources and resources. A switch is defined or absent, never 0.

## Checks

- **Kotlin:** `allWarningsAsErrors` and `progressiveMode`; `detekt --all-rules --build-upon-default-config`; `ktfmt`.
- **Android lint:** `checkAllWarnings`, `warningsAsErrors`, and your own rules in a `lint-rules` module. Exceptions
  stand at the line, or in `lint.xml` for a file that cannot hold one, with the reason.
- **Native code:** `clang-tidy` and `cppcheck`, or Clippy for each processor type, and a check of the libraries it
  links.
- **Dependencies:** `gradle/verification-metadata.xml` for checksums, `osv-scanner` for advisories and licences, and
  dependency-analysis for the unused.
- **Texts:** pseudo-locales in debug builds show cut-off and untranslated text.

## Measuring

- **CPU by thread:** two readings of `/proc/<pid>/task/*/stat` around the action.
- **Where the time goes:** `simpleperf record --app <id> -g --duration 25`, then `binary_cache_builder.py` and
  `report_html.py` for a flame graph of each thread.
- **Frames and wake-ups:** a Perfetto trace. Read it with SQL in `trace_processor`.
- **Memory:** Perfetto's `heapprofd` for native memory, LeakCanary in debug builds for screens that stay.
- **Turn the battery saver off** while measuring frames: many phones cap the display at 60 Hz with it.
- **Frame pacing:** Swappy for your own renderer. Compose and views have it already.

## Screen edges

- Draw under the camera cutout and the system bars, and inset only what is read or touched. Look at it with the cutout,
  with the keyboard open, and with three-button navigation.
- Someone's keyboard may be Cyrillic, Dvorak or Japanese: take characters from the input connection, not key codes.
