# Code style — Dart & Flutter

Conventions this repo already follows. Match the file you are editing; when in
doubt, copy the nearest neighbour rather than inventing a new pattern.

## Formatting

- **Do not run `dart format` on the repo.** Most files predate any formatter
  run; reformatting them would bury the real change. Format only the lines you
  write, by hand, in the surrounding style.
- Soft line limit ~100 chars. Trailing commas on multi-line argument lists so
  the layout stays stable.
- Import order, blank-line separated: `dart:*`, then `package:*`, then relative.
  Relative imports inside `lib/`; `package:fresh_start/...` in `test/`.

## Layering

```
lib/features/<feature>/
  domain/        # types + pure rules. No Flutter, no I/O.
  application/   # Riverpod controllers/providers. No widgets.
  presentation/  # screens, sheets, buttons. No business rules.
  data/          # repositories talking to Supabase / lookups.
```

- Pure engines live in `lib/logic/` and start with a `library;` doc comment
  stating the contract — e.g. `verdict.dart`: *"Pure functions only — no
  Flutter, no I/O."* Keep them importable from a plain Dart test.
- A presentation file must not compute business rules, and a domain file must
  not import `package:flutter/*`.

## State (Riverpod 3)

- Controllers are `Notifier<T>` subclasses exposed as
  `NotifierProvider<C, T>(C.new)`; provider names end in `Provider`.

  ```dart
  class VerdictController extends Notifier<Verdict> {
    @override
    Verdict build() {
      final random = ref.read(randomProvider);
      return random.nextBool() ? Verdict.yes : Verdict.no;
    }
  }

  final verdictControllerProvider =
      NotifierProvider<VerdictController, Verdict>(VerdictController.new);
  ```

- **Inject non-determinism.** Anything random, time-based, or network-backed
  goes behind its own provider (`randomProvider`) so tests can override it.
- Immutable state + `copyWith`. Model "clear this field" explicitly
  (`clearDueDate: true`) instead of relying on nullable-means-unset, and make a
  reset atomic with the write that caused it — see `OnboardingController`.
- Widgets read state via `ConsumerWidget` / `ref.watch`. To force a fresh
  computation before pushing a route, use
  `ProviderScope.containerOf(context, listen: false).invalidate(someProvider)`.

## Theme tokens

Never hardcode colors, spacing, or text styles in a widget. Use
`AppColors`, `AppSpacing`, `AppTextStyles` from `lib/theme/`
(`AppColors.primary`, `AppColors.joy`, `AppColors.success`, `AppColors.danger`,
`AppColors.ink`, `AppSpacing.xl`, …). Token classes are `abstract`-by-convention
holders with a private constructor (`AppColors._();`) and `static const` fields.
A new token is a Design-System decision: add it in Notion first, then here.

## Widgets

- `StatelessWidget` / `ConsumerWidget` by default; add state only when needed.
- `const` constructors, `super.key`, `final` fields, `required` named params.
- Private helpers as `_LeadingUnderscore` classes/methods in the same file.
- Shared chrome goes to `lib/widgets/` (`OnboardingScaffold`, `EmptyState`).
- Navigation helpers are top-level functions next to the screen they open:
  `showVerdict(context)`, `showCanISheet(context)`, `showLogSheet(context)`.
- Never use a `BuildContext` after an `await` without checking `mounted`.

## Naming

| Thing | Convention |
|---|---|
| files | `snake_case.dart` |
| classes / enums | `UpperCamelCase` |
| screens | `<Name>Screen` |
| sheets / dialogs | `show<Name>Sheet` / `show<Name>` |
| providers | `<thing>Provider` |
| private | `_prefixed` |
| constants | `_kcalPerfectTolerance` style `const` at file top |

## Comments

- `///` doc comments on public classes, functions, and non-obvious tokens; use
  `[Brackets]` to link symbols so the reference resolves in the IDE.
- Comments explain **why**, not what. The good examples in this repo say what
  would break otherwise, e.g. *"`No` is a deliberate negative answer — clear
  dueDate at the same time so we never persist a stale date."*
- Document tolerances / thresholds / business rules where the numbers live.
- No commented-out code, no TODOs without a Notion task reference.

## Lints

- `flutter_lints` via `analysis_options.yaml`. `flutter analyze` must be clean
  before a task is done.
- No `print` — use `debugPrint`, and only for dev-only surfaces.
- `// ignore:` needs a one-line reason on the same or preceding line.
