---
name: maestro
description:
  Write and repair Maestro end-to-end flows that pass on iPhone and Android and go red only when the app breaks. Use
  when adding or changing a flow, when a change to a screen makes a flow untrue, when a flow is flaky, slow or fails on
  one platform, or when setting up flows in CI.
license: CC-BY-4.0
---

# Maestro flows

What makes any test trustworthy is in `write-tests`; driving devices is in `mobile`.

- **The flow changes in the commit that changes the screen.**
- **Wait for the state you need**, with a limit: visible, then at rest. A tap on a page that still glides lands
  elsewhere.
- **Pick what both platforms expose.** Text usually is; "selected" and roles differ, so look at the hierarchy on each.
- **Assert on the app, not on the account's data:** the shape of a value, never today's number.
- **Clean up.** Test accounts are for tests alone. A flow deletes what it made, and two flows that change the same
  account never overlap. Sign in once per device: sign-in services limit attempts by address and by account.
- **Keep secrets out of recordings.** The tool writes down what it types; delete those files before they are uploaded.
- **Open the recording before changing a red flow.** A retry or a longer wait without a cause hides the bug.
- **Rebuild only what changed.** Fingerprint the native part and swap in new JavaScript while it is the same. Split
  flows over devices by measured seconds.

Done when: the flow passes on both platforms from a fresh start, and failed before the change it covers.

## Recipes

Open from a known state, in every flow:

```yaml
appId: ${MAESTRO_APP_ID}
onFlowStart:
  - runFlow: ../steps/open.yaml
```

Wait, instead of sleeping:

```yaml
- extendedWaitUntil: { visible: "General", timeout: 20000 }
```

Tap something further down. Centred, because a floating bar takes a tap at the edge:

```yaml
- scrollUntilVisible: { element: "See ranking", direction: DOWN, timeout: 40000, centerElement: true }
- waitForAnimationToEnd
- tapOn: "See ranking"
```

Swipe from an element, so that it works on any screen size. Use percentages only for a swipe over the whole page:

```yaml
- swipe: { from: "1st: .*", direction: RIGHT, duration: 250 }
```

Match a value's shape, then see it change:

```yaml
- assertVisible: "1st: .*%"
- tapOn: "Avg Position"
- extendedWaitUntil: { visible: "1st: [^%]*", timeout: 30000 }
```

Check what is selected, which each platform exposes in its own way:

```yaml
- runFlow:
    when: { platform: iOS }
    commands: [assertVisible: { text: "radio button, checked.*", rightOf: "30 days" }]
- runFlow:
    when: { platform: Android }
    commands: [assertVisible: { checked: true, containsChild: "90 days" }]
```

Leave a page. Android has Back, and its keyboard has to go first:

```yaml
- runFlow: { when: { platform: iOS }, commands: [tapOn: "Close.*"] }
- runFlow: { when: { platform: Android }, commands: [hideKeyboard, back] }
```

Name what you make after the platform, delete it, and see that it is gone:

```yaml
- extendedWaitUntil: { notVisible: "endtoend-${maestro.platform}", timeout: 30000 }
```
