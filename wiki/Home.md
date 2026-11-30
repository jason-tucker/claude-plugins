# claude-plugins

A plugin catalog (marketplace) for Claude Code. Add it once, then install plugins from it by name.

## Start here

- [[Install usage-forecast|Install-usage-forecast]]: step-by-step install, update, disable, uninstall and troubleshooting.
- [[Adding a plugin|Adding-a-plugin]]: how to list a new plugin in the catalog.

## Plugins

| Plugin | What it does |
|---|---|
| usage-forecast | Records your rate-limit usage over time and graphs the current reset window against earlier ones, with a prediction of where it will end. |

## Quick install

Run inside Claude Code, then restart it:

```
/plugin marketplace add jason-tucker/claude-plugins
/plugin install usage-forecast@jason-tucker-plugins
```

Source: https://github.com/jason-tucker/claude-plugins
