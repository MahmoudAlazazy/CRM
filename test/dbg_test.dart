import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('capture offset', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: Size(390, 844), devicePixelRatio: 1),
          child: Scaffold(
            backgroundColor: Colors.white,
            body: Stack(fit: StackFit.expand, children: <Widget>[
              Positioned(left: 0, top: 0, child: SizedBox(width: 20, height: 20, child: ColoredBox(color: Colors.red))),
              Positioned(left: 185, top: 0, child: SizedBox(width: 20, height: 20, child: ColoredBox(color: Colors.blue))),
              Positioned(left: 370, top: 0, child: SizedBox(width: 20, height: 20, child: ColoredBox(color: Colors.green))),
            ]),
          ),
        ),
      ),
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/dbg.png'));
  });
}
