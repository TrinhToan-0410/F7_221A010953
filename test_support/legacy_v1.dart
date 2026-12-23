// APK thử schema v1 tái dựng, KHÔNG phải APK lịch sử đã phát hành.
// Chỉ dùng trong package .upgrade do scripts/prepare-upgrade.cjs tạo.
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dbPath = p.join(await getDatabasesPath(), 'ghi_chu.db');
  if (!dbPath.contains('/vn.edu.vhu.ltdd.f7_ghichu.upgrade/')) {
    throw StateError('Legacy fixture chỉ được chạy trên package .upgrade');
  }
  final db = await openDatabase(dbPath, version: 1, onCreate: (db, _) async {
    await db.execute('CREATE TABLE ghi_chu (id INTEGER PRIMARY KEY AUTOINCREMENT, '
        "tieu_de TEXT NOT NULL, noi_dung TEXT NOT NULL DEFAULT '', cap_nhat_luc INTEGER NOT NULL)");
    await db.execute('CREATE INDEX idx_cap_nhat ON ghi_chu(cap_nhat_luc DESC)');
  });
  final pref = await SharedPreferences.getInstance();
  await pref.setBool('che_do_toi', true);
  await pref.setInt('sap_xep', 1);
  runApp(MaterialApp(home: LegacyForm(db: db)));
}

class LegacyForm extends StatefulWidget {
  const LegacyForm({super.key, required this.db});
  final Database db;
  @override
  State<LegacyForm> createState() => _LegacyFormState();
}

class _LegacyFormState extends State<LegacyForm> {
  final title = TextEditingController(), body = TextEditingController();
  int? saved;
  @override
  void dispose() { title.dispose(); body.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('F7 schema v1 fixture')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      TextField(controller: title, decoration: const InputDecoration(labelText: 'Title v1')),
      TextField(controller: body, decoration: const InputDecoration(labelText: 'Body v1')),
      FilledButton(onPressed: () async {
        if (title.text.trim().isEmpty) return;
        final id = await widget.db.insert('ghi_chu', {'tieu_de': title.text,
          'noi_dung': body.text, 'cap_nhat_luc': DateTime.now().millisecondsSinceEpoch});
        if (mounted) setState(() { saved=id; title.clear(); body.clear(); });
      }, child: const Text('Save v1')),
      if(saved!=null) Text('Saved id=$saved'),
    ]),
  );
}
