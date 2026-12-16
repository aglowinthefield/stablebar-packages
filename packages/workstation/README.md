# Workstation

A desktop from a 90s office workstation. Gray keys have a light top edge, a dark
bottom edge and a 1-point shadow, so they look beveled; opening a popup presses
the key in. The focused workspace is navy, and the strip is the teal desktop.
Dark mode keeps the bevels in graphite.

Text is set in Tahoma, which ships with macOS.

## Sunken clock

The preview shows a clock with the **Time** presentation role, which gives it a
sunken field like a status area. To get it, select the clock in **Settings →
Widgets**, open **More** and set **Presentation role → Time**. In JSON, add
`"role": "time"` to the clock widget. Without the role, the clock looks like the
other keys.
