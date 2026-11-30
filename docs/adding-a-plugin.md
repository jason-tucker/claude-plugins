# Adding a plugin

## Plugin in its own repo (preferred)

1. Publish the plugin in its own GitHub repo, with `.claude-plugin/plugin.json`.
2. Set a `version` in `plugin.json` and bump it for every release.
3. Add an entry to `.claude-plugin/marketplace.json`:

```json
{
  "name": "my-plugin",
  "description": "One line on what it does.",
  "version": "1.0.0",
  "source": { "source": "github", "repo": "owner/my-plugin" }
}
```

4. Keep the catalog `version` equal to the plugin's version.
5. Check the catalog: `claude plugin validate --strict .`
6. Add a page under `docs/plugins/` and a row in the README table.

Wiki pages live in `wiki/` and sync to the GitHub wiki when `main` changes.

## Small plugin in this repo

A small modification can live in `plugins/<name>/` instead. Use a relative source:

```json
{
  "name": "my-mod",
  "description": "One line on what it does.",
  "version": "1.0.0",
  "source": "./plugins/my-mod"
}
```

See [plugins/README.md](../plugins/README.md).
