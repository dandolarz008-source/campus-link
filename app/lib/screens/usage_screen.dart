import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../design/tokens.dart';
import '../widgets/common.dart';

class UsageScreen extends StatelessWidget {
  const UsageScreen({super.key});
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final used = mockDailyUsageMb.fold(0, (a, b) => a + b);
    return ClPage(
      title: 'Usage',
      children: [
        ClCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClRow(
                'Sample: $used MB of $mockCapMb MB',
                'Invented figures. The 3 GB cap is only proposed.',
              ),
              const SizedBox(height: ClSpace.md),
              LinearProgressIndicator(
                value: used / mockCapMb,
                minHeight: 8,
                semanticsLabel: 'Sample usage',
              ),
            ],
          ),
        ),
        ClCard(
          child: Column(
            children: [
              const ClRow('Sample week', 'Not your real data'),
              const SizedBox(height: ClSpace.md),
              for (var i = 0; i < _days.length; i++)
                _bar(context, _days[i], mockDailyUsageMb[i]),
            ],
          ),
        ),
      ],
    );
  }

  // Horizontal bars stay readable at large text sizes.
  Widget _bar(BuildContext context, String day, int mb) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ClSpace.xs),
    child: Row(
      children: [
        Text(day, style: ClType.caption),
        const SizedBox(width: ClSpace.sm),
        Expanded(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: mb / 450),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : ClMotion.base * 3,
            curve: ClMotion.curve,
            builder: (_, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 10,
              color: ClColors.purple,
              backgroundColor: ClColors.navy,
            ),
          ),
        ),
        const SizedBox(width: ClSpace.sm),
        Text('$mb MB', style: ClType.caption),
      ],
    ),
  );
}
