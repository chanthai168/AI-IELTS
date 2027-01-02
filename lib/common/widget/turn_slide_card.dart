import 'package:flutter/material.dart';

class TurnsSliderCard extends StatelessWidget {
  const TurnsSliderCard({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.min = 2,
    this.max = 8,
    this.divisions,
    this.unitLabel = 'Turns',
    this.sliderLabelBuilder,
    this.valueLabelBuilder,
  }) : assert(min < max, 'min must be less than max');

  /// Heading shown on the left side of the card.
  final String title;

  /// Current selected value.
  final int value;

  /// Called whenever the user moves the slider.
  final ValueChanged<int> onChanged;

  /// Minimum slider value.
  final int min;

  /// Maximum slider value.
  final int max;

  /// Number of divisions; defaults to (max - min).
  final int? divisions;

  /// Suffix text shown in the pill (e.g. "Turns").
  final String unitLabel;

  /// Optional custom builder for the slider's tooltip label.
  final String Function(int value)? sliderLabelBuilder;

  /// Optional custom builder for the pill label.
  final String Function(int value)? valueLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedDivisions = divisions ?? (max - min);

    return Card(
      elevation: 0,
      color: Colors.amber.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    valueLabelBuilder?.call(value) ??
                        '$value $unitLabel',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              thumbColor: Colors.red,
              activeColor: Colors.amber,
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: resolvedDivisions,
              label: sliderLabelBuilder?.call(value) ??
                  '$value ${unitLabel.toLowerCase()}',
              onChanged: (v) => onChanged(v.round()),
            ),
          ],
        ),
      ),
    );
  }
}