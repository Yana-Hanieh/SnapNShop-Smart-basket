import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sn_tab_bar.dart';

/// Screen 03 - Home. Two states:
///  - no basket connected  -> "Connect your basket" card (FR-02)
///  - basket connected     -> "Basket #07 connected" card with "View live cart"
/// The state comes from AppState.basketId, which the QR screen sets.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onViewCart, this.onNavigationTap, this.onOpenPreferences});

  /// Opens the shopping profile (Budget and Dietary cards).
  final VoidCallback? onOpenPreferences;

  /// Opens the Live cart once a basket is connected.
  final VoidCallback? onViewCart;

  /// Called when a bottom tab is tapped (0 Home, 1 Lists, 2 Orders, 3 Profile).
  final ValueChanged<int>? onNavigationTap;

  void _soon(BuildContext context, String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name screen is built by a teammate'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: AppState.basketId,
      builder: (context, basket, _) {
        final connected = basket != null;
        return Scaffold(
          bottomNavigationBar: SnTabBar(current: 0, onTap: onNavigationTap),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              children: [
                Text('Good morning!', style: snText(24, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Ready to start shopping?', style: snText(14, opacity: 0.7)),
                const SizedBox(height: 24),
                connected
                    ? _ConnectedCard(
                        basketLabel: AppState.basketLabel(basket),
                        onViewCart: onViewCart ?? () => _soon(context, 'Live Cart'),
                        onDisconnect: () => AppState.basketId.value = null,
                      )
                    : _ConnectCard(onScan: () => Navigator.pushNamed(context, '/scan')),
                const SizedBox(height: 28),
                Text('Your preferences', style: snText(18, weight: FontWeight.w700)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _PrefCard(
                        color: SnColors.butterLight,
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'Budget',
                        subtitle: 'Not set yet',
                        onTap: onOpenPreferences ?? () => _soon(context, 'Preferences'),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _PrefCard(
                        color: SnColors.lavenderLight,
                        icon: Icons.eco_outlined,
                        title: 'Dietary',
                        subtitle: 'Optional',
                        onTap: onOpenPreferences ?? () => _soon(context, 'Preferences'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text('How it works', style: snText(18, weight: FontWeight.w700)),
                const SizedBox(height: 12),
                SoftCard(
                  child: Column(
                    children: [
                      _Step(
                        number: 1,
                        text: connected ? 'Basket connected' : 'Scan the QR code on your basket',
                        done: connected,
                      ),
                      const SizedBox(height: 16),
                      const _Step(number: 2, text: 'Place products in the basket'),
                      const SizedBox(height: 16),
                      const _Step(number: 3, text: 'Review your total and check out'),
                    ],
                  ),
                ),
                if (connected) ...[
                  const SizedBox(height: 12),
                  // Demo shortcut: Item Detail is opened from the Live Cart in the
                  // real design. Remove this button once Live Cart is linked.
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/item'),
                    child: Text(
                      'Preview item detail (demo)',
                      style: snText(13, opacity: 0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ConnectCard extends StatelessWidget {
  final VoidCallback onScan;

  const _ConnectCard({required this.onScan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SnColors.greenLight,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Connect your basket', style: snText(22, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  'Scan the QR code on your basket to start shopping',
                  style: snText(14),
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: 'Scan QR code', onPressed: onScan, width: 160, height: 48),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: SnColors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.qr_code_scanner, size: 48, color: SnColors.charcoal),
          ),
        ],
      ),
    );
  }
}

class _ConnectedCard extends StatelessWidget {
  final String basketLabel;
  final VoidCallback onViewCart;
  final VoidCallback onDisconnect;

  const _ConnectedCard({
    required this.basketLabel,
    required this.onViewCart,
    required this.onDisconnect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SnColors.greenLight,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Basket $basketLabel connected',
                    style: snText(22, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('Your items appear here as you shop', style: snText(14)),
                const SizedBox(height: 20),
                PrimaryButton(label: 'View live cart', onPressed: onViewCart, width: 170, height: 48),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: onDisconnect,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
                  child: Text('Disconnect basket', style: snText(13, opacity: 0.7)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: SnColors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.shopping_basket_outlined, size: 44, color: SnColors.charcoal),
          ),
        ],
      ),
    );
  }
}

class _PrefCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PrefCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: SnColors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: SnColors.charcoal),
                ),
                const Icon(Icons.chevron_right, size: 20, color: SnColors.charcoal),
              ],
            ),
            const Spacer(),
            Text(title, style: snText(16, weight: FontWeight.w700)),
            Text(subtitle, style: snText(12, opacity: 0.7)),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final int number;
  final String text;
  final bool done;

  const _Step({required this.number, required this.text, this.done = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? SnColors.green : SnColors.greenLight,
            shape: BoxShape.circle,
          ),
          child: done
              ? const Icon(Icons.check, size: 16, color: SnColors.charcoal)
              : Text('$number', style: snText(13, weight: FontWeight.w700)),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: snText(14))),
      ],
    );
  }
}
