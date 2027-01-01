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

- Each round, a fresh subagent loads the /wrds-influence skill and reviews the scope as it is now. Tell it nothing of
  earlier rounds: not what they found, and not what they looked at.
- Ask it for everything at once. It goes through the skill section by section, follows each piece of state to all that
  write and read it, and walks each path through failure, concurrency, a restart and old data. A few findings are no
  reason to stop, and it reports only once nothing in scope is left unread.
- Ask it to step back as well and judge the whole, where there is something to say: whether the parts are cut in the
  right places, which state or rule has too many owners, and which simpler shape would make several findings impossible.
- Split a scope that one subagent cannot read whole, by feature, and run the parts together. Every round covers all of
  them.
- Before fixing a finding, prove it with a failing test or a concrete input that goes wrong. Drop it if you can't.
- Fix the whole class: look for the same mistake in the rest of the scope, then review your own fix before the next
  round starts.
- Keep behaviour and looks as they are, unless the finding is about them.

Done when: a whole round finds only nitpicks, every check passes, and the reply lists what each round fixed and which
nitpicks were left.
