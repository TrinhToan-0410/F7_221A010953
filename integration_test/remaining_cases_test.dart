import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:f7_ghichu/main.dart' as app;
import 'package:f7_ghichu/data/csdl.dart';
import 'package:f7_ghichu/data/cai_dat.dart';
import 'package:f7_ghichu/models/ghi_chu.dart';
import 'package:path_provider/path_provider.dart';

// Chỉ chạy trên bản thử có namespace/applicationId riêng; xóa dữ liệu fixture.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Validator, hai kiểu sort, nhớ sort và xóa hết', (t) async {
    final dir = await getApplicationDocumentsDirectory();
    if (!dir.path.contains('/vn.edu.vhu.ltdd.f7_ghichu.remaining/')) {
      throw StateError('Ca xóa hết chỉ chạy trên package .remaining riêng');
    }
    final db = Csdl.instance;
    await CaiDat.instance.khoiTao();
    await CaiDat.instance.datSapXep(KieuSapXep.moiNhat);
    await db.xoaHet();
    await db.them(
      GhiChu(
        tieuDe: 'Alpha cũ',
        noiDung: 'Cũ',
        capNhatLuc: DateTime(2026, 1, 1),
      ),
    );
    await db.them(
      GhiChu(
        tieuDe: 'Zulu mới',
        noiDung: 'Mới',
        capNhatLuc: DateTime(2026, 2, 1),
      ),
    );
    await app.main();
    await t.pumpAndSettle();
    expect(
      (t.widget<ListTile>(find.byType(ListTile).first).title! as Text).data,
      'Zulu mới',
    );
    await t.tap(find.byTooltip('Sắp xếp'));
    await t.pumpAndSettle();
    await t.tap(find.text('Theo tiêu đề A→Z'));
    await t.pumpAndSettle();
    expect(
      (t.widget<ListTile>(find.byType(ListTile).first).title! as Text).data,
      'Alpha cũ',
    );
    expect(CaiDat.instance.sapXep, KieuSapXep.tieuDe);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
    await db.dong();
    await app.main();
    await t.pumpAndSettle();
    expect(
      (t.widget<ListTile>(find.byType(ListTile).first).title! as Text).data,
      'Alpha cũ',
    );
    await t.tap(find.text('Ghi chú mới'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.check));
    await t.pumpAndSettle();
    expect(find.text('Chưa nhập tiêu đề'), findsOneWidget);
    expect(await db.dem(), 2);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Xóa hết'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hủy'));
    await t.pumpAndSettle();
    expect(await db.dem(), 2);
    await t.tap(find.byTooltip('Xóa hết'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Xóa hết'));
    await t.pumpAndSettle();
    expect(await db.dem(), 0);
    expect(find.textContaining('Chưa có ghi chú nào'), findsOneWidget);
    await db.dong();
    expect(await db.dem(), 0);
    expect(t.takeException(), isNull);
  });
}
