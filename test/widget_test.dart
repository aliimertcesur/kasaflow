import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasaflow/main.dart';

void main() {
  testWidgets('renders KasaFlow home title', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KasaFlowApp()));

    expect(find.text('KasaFlow'), findsOneWidget);
    expect(find.text('Offline-First Personal Finance Tracker'), findsOneWidget);
  });
}
