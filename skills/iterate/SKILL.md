---
name: iterate
description: Review code against wrds-influence, fix what is found, and repeat until only nitpicks are left.
argument-hint: "[scope]"
disable-model-invocation: true
license: CC-BY-4.0
---

# Iterate

> review against /wrds-influence and fix all findings then review again and fix again until all findings are nitpicky/trash

**Scope:** what the user names after the command. With nothing named, the code changed in this session, not the whole
codebase.

- Each round, a fresh subagent reviews the scope as it is now. It gets the code and the rules, not the earlier findings.
- Before fixing a finding, prove it with a failing test or a concrete input that goes wrong. Drop it if you can't.
- Keep behaviour and looks as they are, unless the finding is about them.

Done when: a whole round finds only nitpicks, every check passes, and the reply lists what each round fixed and which
nitpicks were left.
