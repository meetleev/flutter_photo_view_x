import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Gallery page renders title and grid items', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Gallery Page'), findsOneWidget);
    expect(find.byType(PhotoGalleryDemo), findsOneWidget);
  });
}
