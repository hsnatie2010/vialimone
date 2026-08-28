# vialimone

Flutter app for **Vialimone**, a lemonade and gelato shop. This is the project
scaffold: the homepage layout is in place with placeholder content, and the real
data, imagery and ordering flow will be added later.

## What is in here

- **Navbar** (`lib/widgets/vialimone_nav_bar.dart`) — inline links on
  tablet/desktop, hamburger + end drawer on mobile, plus a bottom
  `NavigationBar` on narrow screens. Selecting a destination scrolls to the
  matching section.
- **Four sections** (`lib/sections/`) — hero, menu, our story, visit us.
- **Four reusable widgets** (`lib/widgets/`) — `SectionHeader`, `ProductCard`,
  `HighlightTile`, `ResponsiveGrid`.
- **Placeholder content** (`lib/data/placeholder_content.dart`) — the single
  place to swap in real menu, highlight and contact data.
- **Theme** (`lib/theme/app_theme.dart`) — Material 3 lemon/pistachio palette.

## Running

```bash
flutter pub get

# web
flutter run -d chrome

# mobile
flutter run
```

## Building for web

```bash
flutter build web --release
```

Web notes: the layout is responsive down to phone widths, page content is
capped at 1180 px, `web/index.html` sets viewport/description/theme-color and
shows a lightweight loading placeholder that is removed on the first Flutter
frame.

## Checks

```bash
flutter analyze
flutter test
dart format lib test
```
