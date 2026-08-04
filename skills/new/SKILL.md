---
name: new
description: Scaffold a new Browsertrix crawl config (config/<name>.yaml) in the current directory. Part of the btrix crawl console.
argument-hint: <name> <seed-url>
allowed-tools: Bash(mkdir:*), Bash(cp:*), Bash(ls:*), Bash(cat:*)
disable-model-invocation: true
---
Create a new Browsertrix crawl config in the **current working directory**.

Arguments: `$ARGUMENTS` — first token is the config name, the rest is the seed URL.

1. `mkdir -p config`. Refuse if `config/<name>.yaml` already exists.
2. Start from this plugin's template:
   `cp "${CLAUDE_PLUGIN_ROOT}/templates/example.yaml" config/<name>.yaml`
3. Set `collection: <name>` and the seed `url:` to the given URL. If no URL was
   given, ask for it.
4. Ask what kind of site this is and set scope accordingly:
   - Static / simple pages → keep `scopeType: prefix`.
   - Content behind "Load More" / infinite scroll / clicking → a custom behavior is
     needed. Use the **browsertrix-behaviors** skill to write one into
     `config/behaviors/<name>.js`, and set `scopeType: page`, `extraHops: 0`,
     `alwaysAddBehaviorLinks: true`, and
     `customBehaviors: ["/crawls/config/behaviors/<name>.js"]` (the crawler mounts
     the current dir at `/crawls/`).
5. Show the final YAML and confirm with the user. Keep it minimal (house style).

Do NOT launch the crawl — that's `/btrix:run <name>`.
