import 'package:material_ui/material_ui.dart';

void main() => runApp(const SnapNShopApp());

/// The SnapNShop app.
///
/// Each teammate adds their screens under `lib/screens/<screen_name>/`.
/// Shared colours, fonts and widgets live in `lib/core/`.
class SnapNShopApp extends StatelessWidget {
  const SnapNShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'SnapNShop',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(child: Text('SnapNShop')),
      ),
    );
  }
}
