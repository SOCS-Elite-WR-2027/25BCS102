import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

class BudgetSlice {
  final String label;
  final double value;
  final Color color;
  const BudgetSlice({required this.label, required this.value, required this.color});
}

/// Interactive-looking festival-themed Donut Chart for category spending breakdown.
class BudgetDonutChart extends StatelessWidget {
  final List<BudgetSlice> slices;
  final double totalSpent;
  final double totalBudget;
  final double size;

  const BudgetDonutChart({
    super.key,
    required this.slices,
    required this.totalSpent,
    required this.totalBudget,
    this.size = 176,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final positive = slices.where((s) => s.value > 0).toList();
    final sum = positive.fold(0.0, (a, b) => a + b.value);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 420;
        final chartWidget = SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _DonutPainter(
                  slices: positive,
                  total: sum,
                  trackColor: cs.outlineVariant,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TOTAL SPENT',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatInr(totalSpent),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: totalBudget > 0 && totalSpent > totalBudget
                          ? ThiruvilaColors.crimson
                          : cs.onSurface,
                    ),
                  ),
                  if (totalBudget > 0)
                    Text(
                      '${((totalSpent / totalBudget) * 100).clamp(0, 999).round()}% of budget',
                      style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
                    ),
                ],
              ),
            ],
          ),
        );

        final legendWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: slices.map((s) {
            final pct = sum > 0 ? ((s.value / sum) * 100).round() : 0;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.5),
              child: Row(
                children: [
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: s.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.label,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${formatInr(s.value)} ',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '($pct%)',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );

        if (wide) {
          return Row(
            children: [
              chartWidget,
              const SizedBox(width: 24),
              Expanded(child: legendWidget),
            ],
          );
        }
        return Column(
          children: [
            chartWidget,
            const SizedBox(height: 18),
            legendWidget,
          ],
        );
      },
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<BudgetSlice> slices;
  final double total;
  final Color trackColor;

  const _DonutPainter({
    required this.slices,
    required this.total,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 14;
    const stroke = 22.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, trackPaint);

    if (total <= 0 || slices.isEmpty) return;

    double startAngle = -math.pi / 2;
    const gap = 0.035;
    for (final slice in slices) {
      final sweep = (slice.value / total) * (2 * math.pi);
      final drawSweep = math.max(0.02, sweep - (slices.length > 1 ? gap : 0));
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        drawSweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.total != total || oldDelegate.slices != slices;
}

/// Horizontal grouped bar chart comparing Estimated vs Actual expenses per category.
class EstimatedVsActualChart extends StatelessWidget {
  final Map<ExpenseCategory, (double est, double act)> data;

  const EstimatedVsActualChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    double maxVal = 1;
    for (final pair in data.values) {
      maxVal = math.max(maxVal, math.max(pair.$1, pair.$2));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _LegendDot(color: ThiruvilaColors.gold, label: 'Estimated'),
            const SizedBox(width: 16),
            _LegendDot(color: ThiruvilaColors.maroon, label: 'Actual Spent'),
          ],
        ),
        const SizedBox(height: 14),
        ...ExpenseCategory.values.map((cat) {
          final pair = data[cat] ?? (0.0, 0.0);
          final estFrac = (pair.$1 / maxVal).clamp(0.0, 1.0);
          final actFrac = (pair.$2 / maxVal).clamp(0.0, 1.0);
          final isOver = pair.$2 > pair.$1 && pair.$1 > 0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(cat.icon, size: 15, color: cat.color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        cat.label,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${formatInr(pair.$2)} / ${formatInr(pair.$1)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: isOver ? ThiruvilaColors.crimson : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                _BarTrack(fraction: estFrac, color: ThiruvilaColors.gold, track: cs.outlineVariant),
                const SizedBox(height: 4),
                _BarTrack(
                  fraction: actFrac,
                  color: isOver ? ThiruvilaColors.crimson : ThiruvilaColors.maroon,
                  track: cs.outlineVariant,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _BarTrack extends StatelessWidget {
  final double fraction;
  final Color color;
  final Color track;

  const _BarTrack({required this.fraction, required this.color, required this.track});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      width: double.infinity,
      decoration: BoxDecoration(
        color: track.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: fraction <= 0 ? 0.0 : math.max(0.03, fraction),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
