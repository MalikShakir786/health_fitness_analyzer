import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_fitness_analyzer/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const HealthFitnessApp());
    // Verify the splash screen or app loads
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
