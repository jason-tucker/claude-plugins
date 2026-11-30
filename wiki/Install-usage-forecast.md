# Install usage-forecast

Back to [[Home]].

usage-forecast records your rate-limit usage over time and graphs the current reset window against earlier ones, with a prediction of where it will end. It works for the 5-hour and the 7-day window.

Commands that start with `/` are typed inside Claude Code. The one command that starts with `claude` (in Settings) is run in a terminal. The catalog is named `jason-tucker-plugins`.

## 1. Look at the catalog on GitHub

The catalog is the repo `jason-tucker/claude-plugins`.

![The claude-plugins repository page on GitHub](images/catalog-repo.png)

*Figure 1: github.com/jason-tucker/claude-plugins, the plugin catalog.*

Its list of plugins is in `.claude-plugin/marketplace.json` on the `main` branch.

![marketplace.json on the main branch, listing usage-forecast](images/marketplace-json.png)

*Figure 2: `.claude-plugin/marketplace.json`. The catalog name is `jason-tucker-plugins`; the usage-forecast entry points at the `jason-tucker/usage-forecast` repo and has no pinned commit, so it follows that repo's `main` branch.*

The plugin itself lives in its own repo.

![The usage-forecast repository page on GitHub](images/usage-forecast-repo.png)

*Figure 3: github.com/jason-tucker/usage-forecast, where the plugin's code and README live.*

## 2. Add the catalog

```
/plugin marketplace add jason-tucker/claude-plugins
```

You should see a message that the marketplace `jason-tucker-plugins` was added.

> Screenshot to add: the `/plugin marketplace add` confirmation.

## 3. Install the plugin

```
/plugin install usage-forecast@jason-tucker-plugins
```

You should see a confirmation that `usage-forecast` was installed.

> Screenshot to add: the `/plugin install` confirmation.

## 4. Restart Claude Code

Close Claude Code and start it again. The plugin loads on start.

## 5. Check that it works

Run:

```
/usage-forecast
```

This opens the **Usage** pane. Pick the 5-hour or 7-day window.

> Screenshot to add: the Usage pane opened by `/usage-forecast`.

What you get:

- The pane shows the current percentage used, the time until reset, and pace, prediction and rate rows.
- A **Usage** button in the session footer opens the same pane (terminal and desktop app only).
- A chart of the current window against earlier ones (desktop app only).
- Rate-limit windows are reported only on a Claude subscription, after a session's first response. Off a subscription the pane says so.

> Screenshot to add: the **Usage** button in the session footer.
>
> Screenshot to add: the chart in the desktop app.

## Settings

Set these inside Claude Code in `/config` (rows named `usage-forecast.<field>`), or from a terminal with `claude plugin configure usage-forecast`. A change reloads the plugin.

| Setting | Default | Effect |
|---|---|---|
| `showButton` | `true` | Show or hide the Usage button in the session footer. |
| `defaultWindow` | `5-hour` | The window the pane opens on, `5-hour` or `7-day`. |
| `showPrediction` | `true` | `false` leaves the prediction band, centre line and limit marker off the chart. |
| `showEarlier` | `true` | `false` leaves the earlier-window lines and table out. |
| `warnAt` | `100` | The Warning row shows when the predicted usage reaches this percentage before reset (50 to 100). |

> Screenshot to add: the usage-forecast rows in `/config`.

## Update

```
/plugin marketplace update jason-tucker-plugins
```

Then update the plugin:

```
/plugin update usage-forecast@jason-tucker-plugins
```

Restart Claude Code. Updates come from the `main` branch of the plugin's repo, so a change is available only once it is merged there. Bumping `version` in the plugin's `plugin.json` (and in the catalog entry) is what marks a new release; whether an update is picked up without a version bump is not something this page promises.

## Turn it off

```
/plugin disable usage-forecast@jason-tucker-plugins
```

## Uninstall

```
/plugin uninstall usage-forecast@jason-tucker-plugins
```

To remove the catalog as well:

```
/plugin marketplace remove jason-tucker-plugins
```

## Troubleshooting

- **It does not appear after install.** Restart Claude Code. The plugin loads only on start.
- **Two copies of usage-forecast.** If the same plugin is installed from another catalog or straight from its own repo (for example `usage-forecast@usage-forecast-github`), enable only one. Disable or uninstall the other first, then restart.
- **The pane says there is no reading.** Rate-limit windows are reported only on a Claude subscription, after a session's first response. After a usage reset the host may stop sending a window; the pane then says "No 5-hour reading since <date>" until it sends one again.
- **No chart or button.** The chart is desktop app only; the footer button is terminal and desktop app only, and is controlled by `showButton`.

## Screenshots still to add

1. The `/plugin marketplace add` confirmation.
2. The `/plugin install` confirmation.
3. The Usage pane opened by `/usage-forecast`.
4. The Usage button in the session footer.
5. The chart in the desktop app.
6. The usage-forecast rows in `/config`.
