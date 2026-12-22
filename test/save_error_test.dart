import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:f7_ghichu/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.tekartik.sqflite');
  testWidgets('Lỗi SQLite giữ nội dung và cho phép lưu lại', (t) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async {
      throw PlatformException(code: 'sqlite_error', message: 'disk full');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await t.pumpWidget(const MaterialApp(home: ManSoan()));
    await t.enterText(find.byType(TextFormField).at(0), 'Ghi chú cần giữ');
    await t.enterText(find.byType(TextFormField).at(1), 'Nội dung chưa lưu');
    await t.tap(find.byIcon(Icons.check));
    await t.pumpAndSettle();
    expect(
      find.text('Không thể lưu ghi chú. Vui lòng thử lại.'),
      findsOneWidget,
    );
    expect(find.text('Nội dung chưa lưu'), findsOneWidget);
    expect(
      t
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.check))
          .onPressed,
      isNotNull,
    );
    expect(t.takeException(), isNull);
  });
}
