# Pocket 4-Shades

Four shades of olive green, like the screens of early handheld consoles. Each
widget sits on a square key with a 2-point outline and a hard shadow. Light mode
is the pale screen; dark mode is the screen with the backlight off. App icons
take the text color, so the bar stays in four shades. Hovering lifts a key and
opening a popup presses it flat.

Text is set in Silom, which ships with macOS.

## Inverted clock

The preview shows a clock with the **Time** presentation role, which gives it a
dark key with light digits in light mode, and the reverse in dark mode. To get
it, select the clock in **Settings → Widgets**, open **More** and set
**Presentation role → Time**. In JSON, add `"role": "time"` to the clock widget.
Without the role, the clock looks like the other keys.
