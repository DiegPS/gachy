import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/ui/components/app_button.dart';
import 'package:wish_tracker/ui/components/app_card.dart';
import 'package:wish_tracker/ui/components/app_chip.dart';
import 'package:wish_tracker/ui/components/app_icon_button.dart';
import 'package:wish_tracker/ui/components/app_navigation_item.dart';
import 'package:wish_tracker/ui/theme/app_theme.dart';

void main() {
  testWidgets('shared interactive components do not stage hover animations', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Column(
            children: [
              AppNavigationItem(
                icon: Icons.home,
                label: 'Overview',
                isSelected: false,
                onTap: () {},
              ),
              AppButton(label: 'Wish History', onPressed: () {}),
              AppIconButton(icon: const Icon(Icons.search), onPressed: () {}),
              AppChip(label: 'Five only', onSelected: (_) {}),
              AppCard(isInteractive: true, child: const Text('Card')),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(AnimatedContainer), findsNothing);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Overview')));
    await tester.pump();

    expect(find.byType(AnimatedContainer), findsNothing);
  });
}
