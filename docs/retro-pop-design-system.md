# Colpad retro-pop UI

Tokens and theme palettes live in `lib/app/theme/neo_theme.dart`. Change the
palette associated with a `NeoThemeVariant` to update themed surfaces and
accents; saved theme selections still use the same four variant identifiers.
`NeoTokens` defines spacing, border widths, geometry and hard-shadow offsets.
Use high-contrast ink on bright accents and keep shadow blur and spread at zero.

`lib/shared/neo_components.dart` provides the shared widgets. Use `NeoCard`
for a bordered surface, `NeoWindowCard(title: ..., child: ...)` for a classic
window, `NeoButton` for an action, `NeoTag` for a label, and `NeoProgressBar`
for an accessible progress value between zero and one. Window dots are purely
decorative; pass `action` only for a real working action. Use the input theme
or `NeoSearchField` for forms. Use the existing navigation callbacks and real
providers instead of replacing user data with example records.

Respect reduced-motion settings for animated controls and leave sufficient
space around hard shadows. The design system is being applied incrementally;
feature-specific widgets may still need conversion and device-level visual
verification. Theme variants remain light-only until dark mode is implemented.
