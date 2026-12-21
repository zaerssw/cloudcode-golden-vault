# Localized labels and text overflow

Use when translating dynamic UI, fitting long labels or preventing a counter from moving its neighbors.

## Bind meaning to layout
- Use a complete message with named placeholders. Give ambiguous verbs a context. Placeholders can move with grammar. Concatenating a translated noun after an English verb fixes the order incorrectly.
- Keep the raw amount separate from the formatted string. Give the sign, numeric value and unit enough width for the largest valid display. Reserve space using the destination font.
- For a multi-line explanation, constrain width first and let height grow. Avoid a parent sized by a child's height when that same child takes its height as a fraction of the parent.
- For a critical action, allow a wider button or a second line. Move secondary controls to another row before reducing type. Never truncate a cost, warning or confirmation into ambiguity.

## Update without losing state
Store the message key and its parameters alongside the displayed text. Reformat live values after a locale change. Handle a missing translation with readable source text. Keep user text separate from trusted rich text markup. Recheck focus and scroll position after reflow.

## Test cases
Render English, Turkish, Cyrillic and Chinese examples with the same underlying values, plus a long synthetic string. Exercise both zero and the maximum amount. Inspect clipping at the edges of strokes, fallback glyphs, two-line buttons and scroll reachability. Test a right-to-left locale when supported, with numeric values and directional icons checked separately. Record actual locale, screen size and the first control that failed.
