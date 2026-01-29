import 'package:flutter/material.dart';

class NumericKeypad extends StatelessWidget {
  final Function(String) onDigitPressed;
  final VoidCallback onDeletePressed;
  final Color? color;

  const NumericKeypad({
    super.key,
    required this.onDigitPressed,
    required this.onDeletePressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRow(['1', '2', '3']),
        _buildRow(['4', '5', '6']),
        _buildRow(['7', '8', '9']),
        _buildLastRow(),
      ],
    );
  }

  Widget _buildRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: digits
          .map(
            (d) => _KeyButton(
              text: d,
              onPressed: () => onDigitPressed(d),
              color: color,
            ),
          )
          .toList(),
    );
  }

  Widget _buildLastRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 86,
          height: 86,
        ), // Spacer for circular button + padding
        _KeyButton(
          text: '0',
          onPressed: () => onDigitPressed('0'),
          color: color,
        ),
        _KeyButton(
          icon: Icons.backspace_outlined,
          onPressed: onDeletePressed,
          color: color,
        ),
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String? text;
  final IconData? icon;
  final VoidCallback onPressed;
  final Color? color;

  const _KeyButton({this.text, this.icon, required this.onPressed, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(40),
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: (color ?? theme.colorScheme.primary).withValues(
                  alpha: 0.3,
                ),
                width: 1,
              ),
            ),
            child: Center(
              child: text != null
                  ? Text(
                      text!,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: color ?? theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w300,
                      ),
                    )
                  : Icon(
                      icon,
                      color: color ?? theme.colorScheme.onSurface,
                      size: 28,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
