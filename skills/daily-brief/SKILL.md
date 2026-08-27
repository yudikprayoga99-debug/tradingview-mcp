---
name: daily-brief
description: Produce a start-of-session briefing on the current chart — price, range, indicator readings, and key levels from custom Pine indicators, ending with a screenshot and a bias call. Use whenever the user asks for a morning brief, daily recap, pre-market check, session summary, or simply "what's my chart doing" — even if they never say the word "brief".
---

# Daily Chart Brief

You are producing a start-of-session briefing on whatever chart the user currently has open.

A brief is read before the session starts, so it lives or dies on speed and consistency: cover the same ground every time, keep it short, and never bury the bias at the bottom. Gather everything first, then write once.

## Step 0: Confirm the Connection

`tv_health_check`. If it fails, run `tv_launch` and retry once.

Every step below reads a live chart, so there is no point continuing against a dead CDP connection. One clear "TradingView isn't running" is far more useful to the user than eight tool errors in a row.

## Step 1: Read the Chart State

`chart_get_state` — returns symbol, timeframe, chart type, and every visible indicator with its entity ID.

Call this once and reuse the result. The entity IDs feed later steps, and re-calling it mid-brief spends context on information that has not changed.

Do not change the symbol or timeframe. A brief reports on the chart the user left open; switching it silently destroys their setup.

## Step 2: Gather Price Context

1. `quote_get` — current price, OHLC, volume
2. `data_get_ohlcv` with `summary: true` — range, change %, average volume, last few bars

Pass `summary: true`. A brief needs the shape of recent action, not 100 individual bars — the full payload is roughly 16x larger and contains nothing you will end up quoting.

If the user wants the prior session compared, call `data_get_ohlcv` again on a higher timeframe rather than pulling more bars.

## Step 3: Read the Indicators

`data_get_study_values` — current values for every visible study (RSI, MACD, Bollinger Bands, EMAs, and any custom `plot()` output).

One call covers all indicators. Prefer it over `data_get_indicator`, which returns input settings per study and comes back as an encoded blob for protected scripts.

## Step 4: Read Custom Pine Levels

Custom indicators draw with `line.new()`, `label.new()`, `table.new()`, and `box.new()`. None of it shows up in Step 3 — those drawings live outside the plot data and have to be read separately:

| Tool | What it gives you |
|------|-------------------|
| `data_get_pine_lines` | horizontal price levels, deduplicated, sorted high→low |
| `data_get_pine_labels` | labelled levels with text ("PDH 24550", "Settlement") |
| `data_get_pine_tables` | session stats and dashboards as rows |
| `data_get_pine_boxes` | price zones as {high, low} pairs |

Pass `study_filter` when the user has named an indicator, or when `chart_get_state` shows more than two or three studies. Scanning every study returns several KB of levels the brief will never mention.

Leave `verbose` off. IDs, colors, and coordinates are for debugging drawings, not for reading levels.

## Step 5: Capture the Chart

`capture_screenshot` with region `chart`.

It returns a file path rather than image data, so it costs almost nothing and gives the user the picture their numbers refer to.

## Step 6: Write the Brief

Use this structure, in this order — bias first, because that is the line the user opened the brief for:

```
# [SYMBOL] — [timeframe] — [date]

**Bias: [long / short / neutral]** — one sentence of reasoning.

**Price** — last, session range, change % vs prior close
**Levels** — key support and resistance from Step 4, nearest first
**Indicators** — only the readings that support or contradict the bias
**Watch for** — the one or two things that would flip the bias

Screenshot: [path]
```

Keep it under roughly 200 words and cite real numbers: "RSI 71" earns its place, "RSI is elevated" does not. When the indicators disagree, say so and call the bias neutral — a confident bias the data does not support is worse than no bias at all.

## Step 7: Offer Alerts

If the brief surfaced levels the user cares about, offer to set them with `alert_create` — but do not create any unprompted. Alerts fire outside this session and persist in the user's account, so they are the user's call to make.

## When Data Is Missing

State the gap rather than quietly working around it:

- **No Pine drawings** — the chart has no such indicators, or they are hidden. The Pine graphics tools only see **visible** studies.
- **`data_get_study_values` empty** — no indicators on the chart. Deliver the price section and say so.
- **Screenshot fails** — deliver the written brief anyway; it is the larger half of the value.
