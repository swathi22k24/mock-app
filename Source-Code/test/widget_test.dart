import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('ClassConnect renders role selection portal on launch', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    expect(find.text('ClassConnect'), findsOneWidget);
    expect(find.text('Teacher Portal'), findsOneWidget);
    expect(find.text('Parent Portal'), findsOneWidget);
  });
}
