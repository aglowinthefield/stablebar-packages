# Cosmic Ranger

Each widget sits on a raised key. Light mode uses pearl-white keys and a violet
highlight for the focused workspace. In dark mode the keys glow mint green.
Hovering lifts the key, and opening a popup presses it down.

## Violet clock

The preview shows a clock with the **Time** presentation role. To give the
whole clock a violet key, select the clock in **Settings → Widgets**, open
**More** and set **Presentation role → Time**. In JSON, add `"role": "time"`
to the clock widget.

For a violet time next to a plain date, leave the widget role unset and choose
**Date and time apart** under **Display**. With **One text** and no role,
the clock looks like the other keys.
