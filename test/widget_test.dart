import 'package:flutter_test/flutter_test.dart';

import 'package:stalkwise/main.dart';

void main() {
  testWidgets('intro then dashboard', (tester) async {
    await tester.pumpWidget(const StalkwiseApp());

    expect(find.text('StalkWise'), findsOneWidget);
    expect(
      find.text("India's first one-stop savings platform"),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Total balance'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Recent'), findsOneWidget);
  });
}
