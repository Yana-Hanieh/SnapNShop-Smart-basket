# SnapNShop Smart Basket

Flutter app for SnapNShop, the AI-powered smart supermarket basket (CMSE 405, group 13).

## Run it

Needs Flutter 3.50 or newer (stable).

```
flutter pub get
flutter run
```

## Where things go

```
lib/
  main.dart          app entry point
  core/
    theme/           team colours (AppColors) and app theme (fonts, styles)
    widgets/         shared components: buttons, cards, labels, logo
  models/            data classes (PaymentMethod, Order, ...)
  screens/
    <screen_name>/   one folder per screen
      <screen_name>_screen.dart
      widgets/       parts used only by this screen
assets/
  fonts/             Inter font files
```

### Shared components

A component is a small building block (a button, a card, a colour) made once
and reused on every screen. Use `AppColors.pistachio` instead of typing a hex
value, and `PrimaryButton` instead of building a new button, so all screens
match. If you need a change to a shared component, mention it in your pull
request so the team knows.

### What's already in `lib/core`

| File | What it gives you |
| --- | --- |
| `theme/app_colors.dart` | `AppColors`: pistachio, sage, butter, lavender, background, charcoal, plus greys and thumbnail tints |
| `theme/app_theme.dart` | `buildAppTheme()`: Inter font, app bar style, colours |
| `utils/format.dart` | `lira(486.75)` → `₺486.75`, and date helpers like `formatDayTime` |
| `widgets/app_card.dart` | `AppCard` (white card), `SectionLabel` (grey caps title), `CardDivider`, `DashedDivider` |
| `widgets/buttons.dart` | `PrimaryButton` (pistachio), `SecondaryButton` (lavender), `BottomActionBar` |
| `widgets/price_row.dart` | `PriceRow`: one bill line, with promo pill or bold total |
| `widgets/product_thumb.dart` | `ProductThumb` and `ThumbStack`: product pictures on soft tints |
| `widgets/status_tag.dart` | `StatusTag` and `BudgetTag` ("Under budget", "₺49 over") |
| `widgets/app_bottom_nav.dart` | `AppBottomNav`: Home, Lists, Orders, Profile tab bar |
| `widgets/brand_logo.dart` | `BrandLogo`: Visa, Mastercard, Apple Pay, Google Pay marks |

Example data for the demo lives in `lib/data/` (`sample_orders.dart`) and the
data classes in `lib/models/` (`Order`, `OrderItem`, `PaymentMethod`).

## Who owns which screens

| Person | Screens |
| --- | --- |
| Yana | Live cart, Shopping list, Checkout summary |
| Razan | Payment, Receipt, Order history, Past order detail |
| Mariam | Splash, Auth, Home/QR, Item detail |
| Layan | Preferences, Product management, Sales overview |

## How we work

1. Make a new branch for your work, never commit straight to `main`.
2. Only change your own screen folders (and shared files when the team agrees).
3. Open a pull request and ask a teammate to look at it before merging.
