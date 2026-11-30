# usage-forecast

Records your account's rate-limit usage over time and graphs the current reset window against earlier ones, with a prediction of where it will end. It works for both the 5-hour and the 7-day window.

usage-forecast is MIT licensed.

Source and full details: [jason-tucker/usage-forecast](https://github.com/jason-tucker/usage-forecast).

## Install

```
/plugin marketplace add jason-tucker/claude-plugins
/plugin install usage-forecast@jason-tucker-plugins
```

Restart Claude Code afterwards.

## Use

Run `/usage-forecast`, or press the Usage button in the session footer, to open the Usage pane. Pick the 5-hour or 7-day window. The footer button appears only in the terminal and the desktop app. The chart shows only in the desktop app. The pane shows the current percentage used, time to reset, pace against the last window, a prediction with a range, and a table of earlier windows. Rate-limit windows are reported only on a Claude subscription.

## Settings

Set these in `/config` (rows named `usage-forecast.<field>`).

| Setting | Default | Effect |
|---|---|---|
| `showButton` | `true` | Show the Usage button in the session footer. |
| `defaultWindow` | `5-hour` | Window the pane opens on, `5-hour` or `7-day`. |
| `showPrediction` | `true` | Draw the prediction band and line on the chart. |
| `showEarlier` | `true` | Show earlier windows on the chart and in the table. |
| `warnAt` | `100` | Show a warning when the prediction reaches this percentage (50 to 100). |

## Privacy

The plugin has no network access and writes no files outside its own store.
