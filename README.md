# wrds-influence

An [Agent Skill](https://agentskills.io) that teaches coding agents my house style for structuring and writing code:

- **vertical slices:** organise by feature; a slice owns its entry points and meets other slices only through small public contracts;
- **functional core, imperative shell:** written with each language's own functional tools;
- **types that make invalid states unrepresentable;**
- **static allocation with bounded everything,** TigerBeetle-style;
- **strict, up-to-date toolchains:** optimised builds, strict linters, auto-formatting, strict type checking even for Python, Lua and Ruby.

The skill itself is [`skills/wrds-influence/SKILL.md`](skills/wrds-influence/SKILL.md).

## Install

The repository is private, so installing needs git access to it: an SSH key or a `gh`-authenticated HTTPS credential.

### Claude Code

The repo is a plugin and its own marketplace:

```text
/plugin marketplace add kasimeka/wrds-influence
/plugin install wrds-influence@wrds-influence
```

From a shell: `claude plugin marketplace add kasimeka/wrds-influence`, then `claude plugin install wrds-influence@wrds-influence`.

### Grok Build

The CLI reads Claude Code marketplaces and plugins without extra setup, so a Claude Code install is picked up. You can also install it from Grok's own marketplace, at `/plugins`. The desktop app loads the repo as an [Agent Plugin](https://agent-plugins.org) through the root `plugin.json`.

### OpenCode

OpenCode plugins are code packages, so this repo installs in OpenCode as a skill source, not as a plugin. Clone the repo and add its `skills/` directory to `opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "skills": ["~/work/wrds-influence/skills"]
}
```

### Other agents

Any agent that reads the Agent Skills format can use the skill directory as it is. Copy or symlink `skills/wrds-influence/` into the agent's skills directory, for example `~/.agents/skills/wrds-influence`. OpenCode, Grok Build and Codex all read that directory. `agents/openai.yaml` carries the display name and invocation policy for Codex.

## Layout

```text
plugin.json          # Agent Plugins manifest (portable: Grok Build, other clients)
.claude-plugin/
  plugin.json        # Claude Code plugin manifest
  marketplace.json   # single-plugin marketplace pointing at this repo
assets/
  icon.png
skills/
  wrds-influence/
    SKILL.md         # the skill (Agent Skills format)
    agents/openai.yaml
LICENSE              # CC BY 4.0
```

## License

[CC BY 4.0](LICENSE).

## Validate

```sh
claude plugin validate . --strict
uvx check-jsonschema --schemafile https://agent-plugins.org/schemas/1.1.0/plugin.schema.json plugin.json
uvx --from 'git+https://github.com/agentskills/agentskills#subdirectory=skills-ref' skills-ref validate skills/wrds-influence
```
