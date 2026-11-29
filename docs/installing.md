# Installing

Run these inside Claude Code.

## Add the catalog

```
/plugin marketplace add jason-tucker/claude-plugins
```

## Install a plugin

```
/plugin install usage-forecast@jason-tucker-plugins
```

Restart Claude Code afterwards.

## Update

```
/plugin marketplace update jason-tucker-plugins
```

Then update the plugin:

```
/plugin update usage-forecast@jason-tucker-plugins
```

The catalog entry has no pinned ref or commit, so installs and updates follow the main branch of the plugin's own repo.

## Disable or remove

```
/plugin disable usage-forecast@jason-tucker-plugins
/plugin uninstall usage-forecast@jason-tucker-plugins
```

To remove the catalog itself:

```
/plugin marketplace remove jason-tucker-plugins
```

## Same plugin from two marketplaces

If you already have a plugin with the same name from another marketplace (for example `usage-forecast` installed straight from its own repo), enable only one of them. Disable or uninstall the other first.
