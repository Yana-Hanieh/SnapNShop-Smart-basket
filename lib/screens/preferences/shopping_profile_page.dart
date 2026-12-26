import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/widgets/app_bottom_nav.dart';
import 'package:snapnshop/data/profile_storage.dart';
import 'package:snapnshop/data/sample_preferences.dart';
import 'package:snapnshop/models/shopping_profile.dart';
import 'package:snapnshop/screens/preferences/preferences_screen.dart';

/// The customer's Profile tab: "My Shopping Profile" (allergies, diet, budget).
///
/// Reads the profile saved on this phone and shows [PreferencesScreen] with
/// the customer app's bottom tab bar.
class ShoppingProfilePage extends StatefulWidget {
  const ShoppingProfilePage({super.key, this.onNavigationTap});

  /// Called when a bottom tab is tapped (0 Home, 1 Lists, 2 Orders, 3 Profile).
  final ValueChanged<int>? onNavigationTap;

  @override
  State<ShoppingProfilePage> createState() => _ShoppingProfilePageState();
}

class _ShoppingProfilePageState extends State<ShoppingProfilePage> {
  /// Null for the moment it takes to read it from the device.
  ShoppingProfile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await loadShoppingProfile();
    if (mounted) setState(() => _profile = saved ?? sampleShoppingProfile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (_profile) {
        final profile? => PreferencesScreen(
          options: samplePreferenceOptions,
          profile: profile,
          onSave: saveShoppingProfile,
        ),
        null => const Center(child: CircularProgressIndicator()),
      },
      bottomNavigationBar: AppBottomNav(currentIndex: 3, onTap: widget.onNavigationTap ?? (_) {}),
    );
  }
}
