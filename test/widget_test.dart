import 'package:flutter_test/flutter_test.dart';
import 'package:amperewise_app/main.dart';

void main() {
  testWidgets('AmpereWise loads home screen and navigates to ControlPage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AmpereWise());

    expect(find.text('AmpereWise ⚡'), findsOneWidget);
    expect(find.text('Welcome Home!'), findsOneWidget);

    final manageButton = find.text('Manage Appliances');
    expect(manageButton, findsOneWidget);

    await tester.ensureVisible(manageButton);
    await tester.pumpAndSettle();
    await tester.tap(manageButton);
    await tester.pumpAndSettle();

    expect(find.text('Energy Control'), findsOneWidget);
    expect(find.text('Add Custom Appliance'), findsOneWidget);
  });
}
