import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// صوت الوالد: بابا أو ماما يسجّلون القصة صفحة صفحة، والطفل يسمعها بصوتهم بدل الصوت الآلي.
/// التسجيل يبقى على هذا الجهاز فقط (ما يُرفع لأي مكان).
class ParentVoice {
  static Map<String, dynamic> _idx = {}; // key → {'p': [صفحات], 'w': 'بابا'}
  static String? _dir;
  static AudioRecorder? _rec;
  static String? _recPath;

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _idx = Map<String, dynamic>.from(jsonDecode(p.getString('siraj-pvoice') ?? '{}') as Map);
    } catch (_) {}
  }

  static Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('siraj-pvoice', jsonEncode(_idx));
    } catch (_) {}
  }

  static Future<String> _base() async {
    if (_dir != null) return _dir!;
    final d = Directory('${(await getApplicationDocumentsDirectory()).path}/pvoice');
    if (!await d.exists()) await d.create(recursive: true);
    return _dir = d.path;
  }

  static List<int> pages(String key) => (((_idx[key] as Map?)?['p'] as List?) ?? []).map((e) => (e as num).toInt()).toList();
  static bool has(String key) => pages(key).isNotEmpty;
  static bool hasPage(String key, int i) => pages(key).contains(i);
  static String who(String key) => ((_idx[key] as Map?)?['w'] ?? '').toString();
  static int get count => _idx.values.where((v) => v is Map && ((v['p'] as List?) ?? []).isNotEmpty).length;

  static String _safe(String key) => key.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

  /// ملف الصفحة لو مسجّلة
  static Future<String?> file(String key, int i) async {
    if (!hasPage(key, i)) return null;
    final f = File('${await _base()}/${_safe(key)}_$i.m4a');
    return await f.exists() ? f.path : null;
  }

  static Future<bool> canRecord() async {
    try {
      return await (_rec ??= AudioRecorder()).hasPermission();
    } catch (_) {
      return false;
    }
  }

  static bool get recording => _recPath != null;

  static Future<bool> start(String key, int i) async {
    try {
      final r = _rec ??= AudioRecorder();
      if (!await r.hasPermission()) return false;
      final path = '${await _base()}/${_safe(key)}_$i.m4a';
      final f = File(path);
      if (await f.exists()) await f.delete();
      await r.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 96000, sampleRate: 44100, numChannels: 1), path: path);
      _recPath = path;
      return true;
    } catch (_) {
      _recPath = null;
      return false;
    }
  }

  /// يوقف التسجيل ويحفظ الصفحة
  static Future<void> stop(String key, int i, String w) async {
    try {
      final p = await _rec?.stop();
      _recPath = null;
      if (p == null || !await File(p).exists()) return;
      final m = Map<String, dynamic>.from((_idx[key] as Map?) ?? {});
      final ps = {...pages(key), i}.toList()..sort();
      m['p'] = ps;
      m['w'] = w;
      _idx[key] = m;
      await _save();
    } catch (_) {
      _recPath = null;
    }
  }

  static Future<void> cancel() async {
    try {
      await _rec?.cancel();
    } catch (_) {}
    _recPath = null;
  }

  static Future<void> removePage(String key, int i) async {
    try {
      final f = File('${await _base()}/${_safe(key)}_$i.m4a');
      if (await f.exists()) await f.delete();
    } catch (_) {}
    final m = Map<String, dynamic>.from((_idx[key] as Map?) ?? {});
    m['p'] = pages(key)..remove(i);
    _idx[key] = m;
    if (pages(key).isEmpty) _idx.remove(key);
    await _save();
  }

  static Future<void> removeAll(String key) async {
    for (final i in pages(key)) {
      try {
        final f = File('${await _base()}/${_safe(key)}_$i.m4a');
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    _idx.remove(key);
    await _save();
  }
}
