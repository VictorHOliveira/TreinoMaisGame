import 'package:flutter_test/flutter_test.dart';
import 'package:treino_mais/main.dart';

void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    await tester.pumpWidget(const TreinoMaisApp());
  });
}
