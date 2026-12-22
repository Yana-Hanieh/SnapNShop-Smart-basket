import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'screens/home/home_shell.dart';

void main() => runApp(const SnapNShopApp());

/// The SnapNShop app.
///
/// Each teammate adds their screens under `lib/screens/<screen_name>/`.
/// Shared colours, fonts and widgets live in `lib/core/`.
class SnapNShopApp extends StatelessWidget {
  const SnapNShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapNShop',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeShell(),
    );
  }
}
