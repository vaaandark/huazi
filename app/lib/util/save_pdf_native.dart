import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// 保存 PDF：Android/iOS 调系统分享，桌面存到文档目录并返回路径。
String _mimeOf(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  return 'application/pdf';
}

Future<String> saveFile(Uint8List bytes, String name) async {
  final dir = await getApplicationDocumentsDirectory();
  final out = Directory(p.join(dir.path, 'huazi'));
  await out.create(recursive: true);
  final file = File(p.join(out.path, name));
  await file.writeAsBytes(bytes, flush: true);

  if (Platform.isAndroid || Platform.isIOS) {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: _mimeOf(name))]),
    );
    return '已生成，可通过系统分享保存或打印';
  }
  return file.path;
}

Future<String> savePdf(Uint8List bytes, String name) => saveFile(bytes, name);
