import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_feature_test/features/visits/data/visit_store.dart';
import 'package:offline_feature_test/features/visits/domain/visit.dart';
import 'package:offline_feature_test/features/visits/presentation/visits_app.dart';
import 'package:offline_feature_test/features/visits/presentation/visits_controller.dart';

class TestStore extends VisitStore {
  @override
  Future<List<Visit>> load() async => [];
  @override
  Future<void> save(List<Visit> visits) async {}
}

void main() {
  testWidgets('shows the today list and online status', (tester) async {
    final controller = VisitsController(store: TestStore());
    await tester.pumpWidget(VisitsApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Today’s visits'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Your day starts here'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
