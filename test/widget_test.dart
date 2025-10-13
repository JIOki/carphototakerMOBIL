import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myapp/main.dart';

void main() {
  testWidgets('Camera App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp(cameras: <CameraDescription>[]));

    // Verify that the title is displayed.
    expect(find.text('Auto Cámara Local'), findsOneWidget);
  });
}
