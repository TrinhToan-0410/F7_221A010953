import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:f7_ghichu/main.dart' as app;
import 'package:f7_ghichu/data/csdl.dart';
import 'package:f7_ghichu/data/cai_dat.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('SQLite ghi chú: thêm sửa ghim tìm xóa hoàn tác và mở lại', (
    t,
  ) async {
    final title = 'Kiem thu F7 ${DateTime.now().millisecondsSinceEpoch}';
    debugPrint('F7_TEST_TITLE=$title');
    await app.main();
    await t.pumpAndSettle();
    await t.tap(find.text('Ghi chú mới'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).at(0), title);
    await t.enterText(find.byType(TextFormField).at(1), 'Noi dung luu SQLite');
    await t.tap(find.byIcon(Icons.check));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, title);
    await t.pumpAndSettle();
    expect(find.widgetWithText(ListTile, title), findsOneWidget);
    await t.tap(find.widgetWithText(ListTile, title));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).at(1), 'Noi dung da sua');
    await t.tap(find.byIcon(Icons.check));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.push_pin_outlined).first);
    await t.pumpAndSettle();
    var notes = await Csdl.instance.danhSach(tuKhoa: title);
    expect(notes.single.noiDung, 'Noi dung da sua');
    expect(notes.single.ghim, isTrue);
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    await t.drag(find.byType(Dismissible).first, const Offset(-600, 0));
    for (var i = 0; i < 30 && find.text('Hoàn tác').evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('Hoàn tác'));
    await t.pumpAndSettle();
    await Csdl.instance.dong();
    notes = await Csdl.instance.danhSach(tuKhoa: title);
    expect(notes.single.noiDung, 'Noi dung da sua');
    expect(notes.single.ghim, isTrue);
    await t.tap(find.byTooltip('Chế độ tối'));
    await t.pumpAndSettle();
    expect(CaiDat.instance.cheDoToi, isTrue);
    await t.tap(find.byTooltip('Xuất ghi chú'));
    await t.pumpAndSettle();
    expect(find.textContaining('Đã lưu tại'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
