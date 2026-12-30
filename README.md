# wrds-influence

[Agent Skills](https://agentskills.io) that teach coding agents my house style. `wrds-influence` covers structuring and writing code:

- **vertical slices:** organise by feature; a slice owns its entry points and meets other slices only through small public contracts;
- **functional core, imperative shell:** written with each language's own functional tools;
- **types that make invalid states unrepresentable;**
- **static allocation with bounded everything,** TigerBeetle-style;
- **strict, up-to-date toolchains:** optimised builds, strict linters, auto-formatting, strict type checking even for Python, Lua and Ruby.

`write-tests` covers hermetic tests: the same result alone, in any order, in parallel, and on any date and machine,
going red only when the product breaks.

Three more are for some projects only:

- `mobile`: phone apps that feel native, stay fast and small, and are checked on a device, with references for Android,
  iPhone and React Native;
- `maestro`: end-to-end flows that hold on both platforms;
- `upstream`: patches, forks, mods and ports of code that someone else owns.

`/iterate [scope]` reviews code, fixes it and reviews it again, until only nitpicks are left. Only you can start it.
Without a scope it takes the session's changes.

`megaswarm-it` is for really hard or novel problems: a swarm of cheap subagents researches the web before you plan.

`transcribe` writes down a voice message or a meeting with Whisper on your own machine, in any language, Egyptian Arabic
with English in it included, and answers from it.

Each is in [`skills/`](skills), in a folder of its name.

## Install

### Claude Code

```text
/plugin marketplace add kasimeka/wrds-influence
/plugin install wrds-influence@wrds-influence
```

The plugin asks the agent to load `wrds-influence` at every session start and `/clear`, and tells it to reload it after every compaction. The others load on demand when their descriptions match the task.

### Grok Build

The CLI picks up the Claude Code install, or install from `/plugins`; it loads the skill on demand only. The desktop app loads the repo as an [Agent Plugin](https://agent-plugins.org) and asks the agent to load the skill at session start.

### Antigravity

`agy plugin install https://github.com/kasimeka/wrds-influence`. The agent is asked to load the skill at session start; Antigravity has no compaction hook.

### OpenCode

Clone the repo, then add one of these to `opencode.jsonc`:

```jsonc
// all skills, on demand
"skills": ["<clone>/skills"]

// wrds-influence always in effect, survives compaction
"instructions": ["<clone>/skills/wrds-influence/SKILL.md"]
```

### Other agents

Copy or symlink the folders in `skills/` into the agent's skills directory, for example `~/.agents/skills/`.

## Layout

```text
plugin.json          # Agent Plugins manifest
hooks.json           # Agent Plugins SessionStart: asks the agent to load the skill
.claude-plugin/
  plugin.json        # Claude Code plugin manifest
  marketplace.json   # single-plugin marketplace pointing at this repo
assets/icon.png
hooks/
  hooks.json         # SessionStart: load the skill on startup and clear, reload it after compaction
skills/<name>/
  SKILL.md           # the skill
  references/        # what only some tasks need, linked from SKILL.md
  agents/openai.yaml # Codex display metadata
LICENSE              # CC BY 4.0
```

## Validate

```sh
claude plugin validate . --strict
for f in plugin hooks; do
  curl -fsSLo "/tmp/$f.schema.json" "https://agent-plugins.org/schemas/1.1.0/$f.schema.json"
  pnpm dlx @sourcemeta/jsonschema validate "/tmp/$f.schema.json" "$f.json"
done
for skill in skills/*; do pnpm dlx skills-ref validate "$skill"; done
```
