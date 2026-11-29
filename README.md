# claude-plugins

A plugin catalog (marketplace) for Claude Code. It lists plugins by Jason Tucker.

## Install

Add the catalog, then install a plugin from it:

```
/plugin marketplace add jason-tucker/claude-plugins
/plugin install usage-forecast@jason-tucker-plugins
```

Restart Claude Code after installing.

## Plugins

| Plugin | What it does | Source |
|---|---|---|
| [usage-forecast](docs/plugins/usage-forecast.md) | Graphs your rate-limit usage per reset window and predicts where it will end. | [jason-tucker/usage-forecast](https://github.com/jason-tucker/usage-forecast) |

## Docs

- [Documentation index](docs/README.md)
- [Installing, updating and removing plugins](docs/installing.md)
- [Adding a plugin to the catalog](docs/adding-a-plugin.md)

## License

The catalog in this repo is MIT licensed. See [LICENSE](LICENSE).
