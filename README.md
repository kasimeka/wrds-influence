# wrds-influence

Two [Agent Skills](https://agentskills.io) that teach coding agents my house style. `wrds-influence` covers structuring and writing code:

- **vertical slices:** organise by feature; a slice owns its entry points and meets other slices only through small public contracts;
- **functional core, imperative shell:** written with each language's own functional tools;
- **types that make invalid states unrepresentable;**
- **static allocation with bounded everything,** TigerBeetle-style;
- **strict, up-to-date toolchains:** optimised builds, strict linters, auto-formatting, strict type checking even for Python, Lua and Ruby.

`write-tests` covers hermetic tests: the same result alone, in any order, in parallel, and on any date and machine,
going red only when the product breaks.

The skills are [`skills/wrds-influence/SKILL.md`](skills/wrds-influence/SKILL.md) and
[`skills/write-tests/SKILL.md`](skills/write-tests/SKILL.md).

## Install

### Claude Code

```text
/plugin marketplace add kasimeka/wrds-influence
/plugin install wrds-influence@wrds-influence
```

The plugin asks the agent to load `wrds-influence` at every session start and `/clear`, and tells it to reload it after every compaction. `write-tests` loads on demand when its description matches the task.

### Grok Build

The CLI picks up the Claude Code install, or install from `/plugins`; it loads the skill on demand only. The desktop app loads the repo as an [Agent Plugin](https://agent-plugins.org) and asks the agent to load the skill at session start.

### Antigravity

`agy plugin install https://github.com/kasimeka/wrds-influence`. The agent is asked to load the skill at session start; Antigravity has no compaction hook.

### OpenCode

Clone the repo, then add one of these to `opencode.jsonc`:

```jsonc
// both skills, on demand
"skills": ["<clone>/skills"]

// wrds-influence always in effect, survives compaction
"instructions": ["<clone>/skills/wrds-influence/SKILL.md"]
```

### Other agents

Copy or symlink `skills/wrds-influence/` and `skills/write-tests/` into the agent's skills directory, for example `~/.agents/skills/`.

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
skills/wrds-influence/
  SKILL.md           # the skill
  agents/openai.yaml # Codex display metadata
skills/write-tests/
  SKILL.md           # hermetic tests
  agents/openai.yaml # Codex display metadata
LICENSE              # CC BY 4.0
```

## Validate

```sh
claude plugin validate . --strict
uvx check-jsonschema --schemafile https://agent-plugins.org/schemas/1.1.0/plugin.schema.json plugin.json
uvx check-jsonschema --schemafile https://agent-plugins.org/schemas/1.1.0/hooks.schema.json hooks.json
uvx --from 'git+https://github.com/agentskills/agentskills#subdirectory=skills-ref' skills-ref validate skills/wrds-influence
uvx --from 'git+https://github.com/agentskills/agentskills#subdirectory=skills-ref' skills-ref validate skills/write-tests
```
