# Adding a plugin

Back to [[Home]]. The catalog lives in `.claude-plugin/marketplace.json` in the claude-plugins repo.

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
5. Check the catalog from the repo root: `claude plugin validate --strict .`
6. Add a page under `docs/plugins/` and a row in the README table.
7. Add a row to the plugin table on the wiki [[Home]] page, and an install page like [[Install usage-forecast|Install-usage-forecast]] with a link in `_Sidebar`.

## Small plugin in the catalog repo

A small modification can live in `plugins/<name>/` instead. Use a relative source:

```json
{
  "name": "my-mod",
  "description": "One line on what it does.",
  "version": "1.0.0",
  "source": "./plugins/my-mod"
}
```

See [plugins/README.md](https://github.com/jason-tucker/claude-plugins/blob/main/plugins/README.md).

## After merging

Installs follow the main branch, so the plugin shows up for users once the change is merged. Users then run `/plugin marketplace update jason-tucker-plugins`; see [[Install usage-forecast|Install-usage-forecast]] for the update steps.
