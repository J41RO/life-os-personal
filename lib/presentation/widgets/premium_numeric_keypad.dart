import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PremiumNumericKeypad extends StatelessWidget {
  final Function(String) onDigitPressed;
  final VoidCallback onDeletePressed;
  final VoidCallback onClearPressed;
  final VoidCallback onDonePressed;

  const PremiumNumericKeypad({
    super.key,
    required this.onDigitPressed,
    required this.onDeletePressed,
    required this.onClearPressed,
    required this.onDonePressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.8),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 600 : double.infinity,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRow(['1', '2', '3'], isDesktop),
            const SizedBox(height: 12),
            _buildRow(['4', '5', '6'], isDesktop),
            const SizedBox(height: 12),
            _buildRow(['7', '8', '9'], isDesktop),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildKey(
                    child: const Icon(
                      Icons.backspace_outlined,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    onPressed: onDeletePressed,
                    onLongPress: onClearPressed,
                    color: Colors.redAccent.withValues(alpha: 0.1),
                    isDesktop: isDesktop,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildKey(
                    child: const Text(
                      '0',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    onPressed: () => onDigitPressed('0'),
                    isDesktop: isDesktop,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildKey(
                    child: const Text(
                      '.',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    onPressed: () => onDigitPressed('.'),
                    isDesktop: isDesktop,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: isDesktop ? 50 : 60,
              child: ElevatedButton(
                onPressed: onDonePressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Confirmar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<String> digits, bool isDesktop) {
    return Row(
      children: digits.asMap().entries.map((entry) {
        final index = entry.key;
        final d = entry.value;
        final isLast = index == digits.length - 1;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 12),
            child: _buildKey(
              child: Text(
                d,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              onPressed: () => onDigitPressed(d),
              isDesktop: isDesktop,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildKey({
    required Widget child,
    required VoidCallback onPressed,
    VoidCallback? onLongPress,
    Color? color,
    required bool isDesktop,
    bool expand = false,
  }) {
    final keyWidget = Material(
      color: color ?? Colors.white.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: isDesktop ? 50 : 60,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );

    return expand ? Expanded(child: keyWidget) : keyWidget;
  }
}
