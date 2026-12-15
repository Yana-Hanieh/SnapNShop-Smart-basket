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
