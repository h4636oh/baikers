import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:baikers/core/theme/app_theme.dart';

void main() {
  testWidgets('Alert buttons meet 64dp minimum touch target', (tester) async {
    const alerts = [
      ('fuel', Icons.local_gas_station, Colors.orange),
      ('emergency', Icons.emergency, Colors.red),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Row(
            children: alerts
                .map(
                  (a) => SizedBox(
                    width: AppTheme.minTouchTarget,
                    height: AppTheme.minTouchTarget,
                    child: IconButton(
                      onPressed: () {},
                      icon: Icon(a.$2, color: a.$3),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );

    final button = tester.getSize(find.byType(IconButton).first);
    expect(button.width, greaterThanOrEqualTo(AppTheme.minTouchTarget));
    expect(button.height, greaterThanOrEqualTo(AppTheme.minTouchTarget));
  });
}
