import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:math/core/local_storage/local_storage_service.dart';
import 'package:math/core/providers/user_provider.dart';
import 'package:math/main.dart';

void main() {
  testWidgets('MathSupremeApp smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorageService(prefs);

    // Build app inside ProviderScope with overridden localStorageServiceProvider
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
        ],
        child: const MathSupremeApp(),
      ),
    );
    expect(find.byType(MathSupremeApp), findsOneWidget);
  });
}
