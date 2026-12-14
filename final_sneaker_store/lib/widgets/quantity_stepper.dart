import 'package:flutter/material.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.outlined(
        tooltip: 'Decrease',
        visualDensity: VisualDensity.compact,
        onPressed: onDecrement,
        icon: const Icon(Icons.remove, size: 18),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 32),
        child: Text(
          '$quantity',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      IconButton.outlined(
        tooltip: 'Increase',
        visualDensity: VisualDensity.compact,
        onPressed: onIncrement,
        icon: const Icon(Icons.add, size: 18),
      ),
    ],
  );
}
