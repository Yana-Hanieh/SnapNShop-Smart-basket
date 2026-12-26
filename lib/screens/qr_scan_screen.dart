import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

enum ScanStatus { scanning, invalid, connected }

/// Screen 04 - QR scan (FR-02, FR-03).
/// The PHONE camera scans the QR code that is printed on the BASKET.
/// Three states, like the three Figma frames: scanning / invalid / connected.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController _controller = MobileScannerController();
  ScanStatus _status = ScanStatus.scanning;
  String? _code;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// FR-03: verify the Basket ID, show an error if it fails.
  void _handleCode(String code) {
    if (_status != ScanStatus.scanning) return;
    if (AppState.isValidBasketId(code)) {
      AppState.basketId.value = code.trim();
      setState(() {
        _code = code.trim();
        _status = ScanStatus.connected;
      });
    } else {
      setState(() => _status = ScanStatus.invalid);
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (capture.barcodes.isEmpty) return;
    final value = capture.barcodes.first.rawValue;
    if (value != null) _handleCode(value);
  }

  Color get _frameColor {
    switch (_status) {
      case ScanStatus.scanning:
        return Colors.white;
      case ScanStatus.invalid:
        return SnColors.pink;
      case ScanStatus.connected:
        return SnColors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SnColors.charcoal,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // header: close button + title
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 20),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Scan basket QR code',
                          textAlign: TextAlign.center,
                          style: snText(18, weight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                const Spacer(flex: 2),
                // viewfinder
                SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_status == ScanStatus.scanning)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: MobileScanner(
                            controller: _controller,
                            onDetect: _onDetect,
                            errorBuilder: (context, error, child) => const Center(
                              child: Icon(Icons.no_photography_outlined,
                                  color: Colors.white38, size: 48),
                            ),
                          ),
                        ),
                      CustomPaint(painter: _BracketPainter(_frameColor)),
                      if (_status == ScanStatus.scanning)
                        Center(
                          child: Container(
                            width: 220,
                            height: 3,
                            decoration: BoxDecoration(
                              color: SnColors.green,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: Text(
                    'Point your camera at the QR code on your basket',
                    textAlign: TextAlign.center,
                    style: snText(15, color: Colors.white, opacity: 0.8),
                  ),
                ),
                const Spacer(flex: 3),
              ],
            ),
            if (_status == ScanStatus.invalid)
              Positioned(
                left: 24,
                right: 24,
                bottom: 24,
                child: _StatusCard(
                  isError: true,
                  title: 'Invalid basket code',
                  message:
                      'This QR code does not belong to a SnapNShop basket. Please try again.',
                  buttonLabel: 'Scan again',
                  onPressed: () => setState(() => _status = ScanStatus.scanning),
                ),
              ),
            if (_status == ScanStatus.connected)
              Positioned(
                left: 24,
                right: 24,
                bottom: 24,
                child: _StatusCard(
                  isError: false,
                  title: 'Basket ${AppState.basketLabel(_code ?? '')} connected',
                  message: 'Your phone is linked to this basket. You can start shopping.',
                  buttonLabel: 'Start shopping',
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  ),
                ),
              ),
            // Demo buttons: only visible while developing (debug mode), so the
            // flow can be tested without a real basket QR code.
            if (kDebugMode && _status == ScanStatus.scanning)
              Positioned(
                left: 24,
                right: 24,
                bottom: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => _handleCode('SNS-BASKET-07'),
                      child: Text('Demo: valid code',
                          style: snText(13, color: Colors.white, opacity: 0.7)),
                    ),
                    TextButton(
                      onPressed: () => _handleCode('HELLO-123'),
                      child: Text('Demo: invalid code',
                          style: snText(13, color: Colors.white, opacity: 0.7)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final bool isError;
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _StatusCard({
    required this.isError,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isError ? SnColors.pink : SnColors.green;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SnColors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accent, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                child: Icon(isError ? Icons.priority_high : Icons.check,
                    size: 20, color: isError ? Colors.white : SnColors.charcoal),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: snText(18, weight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 12),
          Text(message, style: snText(14, opacity: 0.7)),
          const SizedBox(height: 16),
          PrimaryButton(label: buttonLabel, onPressed: onPressed),
        ],
      ),
    );
  }
}

/// Draws the four rounded corner brackets of the viewfinder.
class _BracketPainter extends CustomPainter {
  final Color color;

  _BracketPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const len = 44.0;
    const r = 24.0;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, len)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(len, 0)
      ..moveTo(w - len, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, len)
      ..moveTo(w, h - len)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(w - len, h)
      ..moveTo(len, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, h - len);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BracketPainter oldDelegate) => oldDelegate.color != color;
}
