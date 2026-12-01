import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/config.dart';
import 'models.dart';

enum SyncResult { updated, alreadyLatest, nothingPublished, failed }

/// Where content comes from, newest first:
///  1. the copy downloaded on the phone (after a sync),
///  2. the copy bundled inside the app (assets/content/content.json),
///  3. empty.
/// The app always reads locally; [sync] fetches a newer version when online.
abstract class ContentRepository {
  Future<ContentSnapshot> loadLocal();

  /// Downloads a newer version if the server has one. Returns the new
  /// snapshot, or null when nothing changed / offline.
  Future<(SyncResult, ContentSnapshot?)> sync(int currentVersion);
}

class DefaultContentRepository implements ContentRepository {
  DefaultContentRepository({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  static const bundledAsset = 'assets/content/content.json';
  static const _fileName = 'content.json';

  final http.Client _client;
  final String _baseUrl;

  Future<File> _localFile() async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, _fileName));
  }

  @override
  Future<ContentSnapshot> loadLocal() async {
    ContentSnapshot? downloaded;
    ContentSnapshot? bundled;

    try {
      final file = await _localFile();
      if (await file.exists()) {
        downloaded = _parse(await file.readAsString());
      }
    } catch (_) {
      // corrupt or old-format file: ignore, fall back to the bundled copy
    }

    try {
      bundled = _parse(await rootBundle.loadString(bundledAsset));
    } catch (_) {
      // no bundled content yet
    }

    // An app update may bundle a newer version than an old download.
    final candidates = [?downloaded, ?bundled]
      ..sort((a, b) => b.version.compareTo(a.version));
    return candidates.isEmpty ? ContentSnapshot.empty() : candidates.first;
  }

  @override
  Future<(SyncResult, ContentSnapshot?)> sync(int currentVersion) async {
    try {
      final versionRes = await _client
          .get(Uri.parse('$_baseUrl/api/v1/content/version'),
              headers: {'Accept': 'application/json'})
          .timeout(AppConfig.requestTimeout);
      if (versionRes.statusCode != 200) return (SyncResult.failed, null);

      final latest = (jsonDecode(versionRes.body) as Map)['version'] as int;
      if (latest == 0) return (SyncResult.nothingPublished, null);
      if (latest <= currentVersion) return (SyncResult.alreadyLatest, null);

      final contentRes = await _client
          .get(Uri.parse('$_baseUrl/api/v1/content'),
              headers: {'Accept': 'application/json'})
          .timeout(AppConfig.requestTimeout);
      if (contentRes.statusCode != 200) return (SyncResult.failed, null);

      final body = utf8.decode(contentRes.bodyBytes);
      final snapshot = _parse(body); // validate before saving

      final file = await _localFile();
      await file.parent.create(recursive: true);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(body, flush: true);
      await tmp.rename(file.path);

      return (SyncResult.updated, snapshot);
    } catch (_) {
      return (SyncResult.failed, null);
    }
  }

  static ContentSnapshot _parse(String json) =>
      ContentSnapshot.fromJson(jsonDecode(json) as Map<String, dynamic>);
}
