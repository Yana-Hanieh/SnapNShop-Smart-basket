# SnapNShop Smart Basket

Flutter frontend for SnapNShop, the AI-powered smart supermarket basket
(CMSE 405, group 13). It has two parts, picked on the first screen:

- **Customer App:** Splash → Log in → Home (connect a basket with its QR code) →
  Live cart → Checkout summary → Payment → Receipt, plus Shopping list,
  Order history, Past order detail and Item detail.
- **Store Dashboard:** Products, Sales, Basket activity, Preferences, Settings.

## Run it

Needs Flutter 3.50 or newer (stable).

```
flutter pub get
flutter run
flutter test      # runs all the tests
```

### Demo without a real basket

In debug mode the QR screen shows two small buttons: "Demo: valid code"
(SNS-BASKET-07) and "Demo: invalid code". A valid code looks like SNS-BASKET-07.
The camera permission is already set up for Android and iOS.

## Where things go

```
lib/
  main.dart            app entry, Customer App tabs and screen links
  app_state.dart       which basket is connected
  theme.dart           SnColors + snText (used by Splash, Login, Home, QR, Item detail)
  widgets/             PrimaryButton, SoftCard ... and SnTabBar for those screens
  core/
    theme/             AppColors, app theme, DM Sans helper
    utils/             money/date format, CSV
    widgets/           shared components (buttons, cards, tags, tab bars ...)
  models/              data classes (Order, Product, Sales ...)
  data/                example data until the backend exists
  screens/             one file or folder per screen
assets/
  fonts/               Inter, DM Sans, Manrope
  icons/               SVG icons
```

## Who owns which screens

| Person | Screens |
| --- | --- |
| Yana | Live cart, Shopping list, Checkout summary |
| Razan | Payment, Receipt, Order history, Past order detail |
| Mariam | Splash, Auth, Home/QR, Item detail |
| Layan | Preferences, Product management, Sales overview, Basket activity, Basket settings |

## How we work

1. Make a new branch for your work, never commit straight to `main`.
2. Only change your own screens (and shared files when the team agrees).
3. Before pushing, run `flutter analyze` and `flutter test`: both should be clean.
4. Open a pull request and ask a teammate to look at it before merging.
