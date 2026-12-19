# Flutter POS Teh Solo - Engineering Rules

## Architecture (Clean Architecture - Feature First)
- Follow the existing Feature-First Clean Architecture structure (`lib/core/...` and `lib/features/<feature_name>/{data,domain,presentation}`).
- UI widgets and screens MUST ONLY live inside `lib/features/<feature_name>/presentation/pages/` or `presentation/widgets/` (or `lib/core/widgets/` for shared components).
- NEVER put business logic, API/database calls, or data mapping inside UI widgets. Keep presentation widgets as dumb/presentational components receiving state and callbacks.

## Safe UI Polish Mode (App is Near Release)
- DO NOT modify existing business logic, state management (BLoC/Cubit/Riverpod/Provider), models, entities, or existing callback wiring (`onPressed`, `onChanged`, etc.) unless explicitly instructed.
- When refactoring existing screens (e.g., `cashier_screen.dart`), preserve all functional behavior and state bindings; only improve visual styling, layout, spacing, typography, icons, and responsiveness.
- Check existing files in `lib/core/` and `lib/features/` first to match naming conventions and existing state management patterns.

## UI & Clean Code Standards
- ALWAYS extract UI components into separate `StatelessWidget` classes (never use `Widget _buildSomething()` helper methods).
- Use `const` constructors wherever possible.
- ALWAYS use `LucideIcons` (from `lucide_icons_flutter`) for icons. NEVER use Material `Icons`. (If `lucide_icons_flutter` or `google_fonts` is not in `pubspec.yaml`, add them first).
- NEVER use `withOpacity()`; use `color.withValues(alpha: ...)` instead.
- Use `Theme.of(context).colorScheme` and `Theme.of(context).textTheme` instead of hardcoded colors/font styles.
- Keep `Card` and `AppBar` flat (`elevation: 0`, `surfaceTintColor: Colors.transparent`) to match modern Tailwind styling.

## Responsive & POS Usability
- NEVER set fixed `height` on containers holding text. Let content + padding define height.
- Use `LayoutBuilder` and `MediaQuery.sizeOf(context)` (never `MediaQuery.of(context)`).
- Ensure interactive POS buttons (+ / - qty, menu cards, checkout button) have a minimum touch target of 48x48dp.
- Make POS screens responsive: single column + sticky bottom cart bar for mobile (< 600px), and 2-column split view (menu grid on left, cart summary on right) for tablet (>= 600px).
- Prevent text overflow with `maxLines` and `TextOverflow.ellipsis`.