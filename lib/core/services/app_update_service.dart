import 'dart:convert';
import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../constants/app_colors.dart';

class AppUpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final String releaseTitle;
  final String releaseNotes;
  final String releaseDate;
  final String releasePageUrl;
  final String? downloadUrl;
  final int? assetSizeBytes;
  final bool hasUpdate;
  final bool isMandatory;

  AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseTitle,
    required this.releaseNotes,
    required this.releaseDate,
    required this.releasePageUrl,
    this.downloadUrl,
    this.assetSizeBytes,
    required this.hasUpdate,
    this.isMandatory = false,
  });

  String get formattedSize {
    if (assetSizeBytes == null || assetSizeBytes! <= 0) return '';
    final mb = assetSizeBytes! / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }
}

class AppUpdateService {
  static String currentVersion = '1.5.4';
  static String buildNumber = '14';
  static const String githubOwner = 'isecuredevelopers';
  static const String githubRepo = 'iSecure-EduMaster-CCE-Pro';
  static const String repoUrl =
      'https://github.com/isecuredevelopers/iSecure-EduMaster-CCE-Pro';
  static const MethodChannel _androidUpdateChannel = MethodChannel(
    'com.myschool.cce.myschool/updates',
  );
  static Future<void>? _packageInfoLoad;

  static const String apiLatestReleaseUrl =
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';
  static const String rawVersionJsonUrl =
      'https://raw.githubusercontent.com/$githubOwner/$githubRepo/main/version.json';

  /// Populate [currentVersion] and [buildNumber] once from native package metadata.
  static Future<void> ensurePackageInfoLoaded() async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      return;
    }
    _packageInfoLoad ??= PackageInfo.fromPlatform()
        .then((packageInfo) {
          if (packageInfo.version.trim().isNotEmpty) {
            currentVersion = packageInfo.version.trim();
          }
          if (packageInfo.buildNumber.trim().isNotEmpty) {
            buildNumber = packageInfo.buildNumber.trim();
          }
        })
        .catchError((_) {
          _packageInfoLoad = null;
        });
    await _packageInfoLoad;
  }

  /// Compare two semantic version strings (e.g. "1.1.0" vs "1.0.0").
  static bool isVersionNewer(String remoteVer, String localVer) {
    try {
      final cleanRemote = remoteVer.toLowerCase().replaceAll(
        RegExp(r'[^0-9.]'),
        '',
      );
      final cleanLocal = localVer.toLowerCase().replaceAll(
        RegExp(r'[^0-9.]'),
        '',
      );

      final rParts = cleanRemote
          .split('.')
          .map((e) => int.tryParse(e) ?? 0)
          .toList();
      final lParts = cleanLocal
          .split('.')
          .map((e) => int.tryParse(e) ?? 0)
          .toList();

      while (rParts.length < 3) {
        rParts.add(0);
      }
      while (lParts.length < 3) {
        lParts.add(0);
      }

      for (int i = 0; i < 3; i++) {
        if (rParts[i] > lParts[i]) return true;
        if (rParts[i] < lParts[i]) return false;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Detect actual package extension (`.apk`, `.zip`, `.exe`) from a download URL.
  static String detectAssetExtension(String url, {bool? isAndroid}) {
    final androidPlatform = isAndroid ?? Platform.isAndroid;
    if (androidPlatform) return '.apk';
    final path =
        (Uri.tryParse(url)?.path ?? url.split('?').first).toLowerCase();
    if (path.endsWith('.zip')) return '.zip';
    if (path.endsWith('.exe')) return '.exe';
    return '.zip';
  }

  /// Check whether [url] directly references an installable package asset.
  static bool isInstallableAssetUrl(String url, {bool? isAndroid}) {
    final androidPlatform = isAndroid ?? Platform.isAndroid;
    final path =
        (Uri.tryParse(url)?.path ?? url.split('?').first).toLowerCase();
    return androidPlatform
        ? path.endsWith('.apk')
        : path.endsWith('.exe') || path.endsWith('.zip');
  }

  /// Build an OS-appropriate local filename preserving the package's real extension.
  static String buildInstallerFileName(
    String version,
    String downloadUrl, {
    bool? isAndroid,
  }) {
    final androidPlatform = isAndroid ?? Platform.isAndroid;
    final cleanVersion = version.replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '');
    final safeVer = cleanVersion.isEmpty ? 'latest' : cleanVersion;
    if (androidPlatform) {
      return 'iSecure-EduMaster-$safeVer.apk';
    }
    final ext = detectAssetExtension(downloadUrl, isAndroid: false);
    if (ext == '.zip') {
      return 'iSecure-EduMaster-$safeVer-Windows.zip';
    }
    return 'iSecure-EduMaster-$safeVer-Setup.exe';
  }

  /// Verify that [file] has the expected binary magic header (`PK` for APK/ZIP, `MZ` for EXE).
  static Future<bool> hasValidBinaryHeader(File file, String extension) async {
    try {
      if (!await file.exists()) return false;
      final length = await file.length();
      if (length < 64) return false;
      final raf = await file.open();
      try {
        final header = await raf.read(2);
        if (header.length < 2) return false;
        final lowerExt = extension.toLowerCase();
        if (lowerExt == '.apk' || lowerExt == '.zip') {
          return header[0] == 0x50 && header[1] == 0x4B; // PK
        }
        if (lowerExt == '.exe') {
          return header[0] == 0x4D && header[1] == 0x5A; // MZ
        }
        return true;
      } finally {
        await raf.close();
      }
    } catch (_) {
      return false;
    }
  }

  static Map<dynamic, dynamic>? _pickPreferred(
    List<Map<dynamic, dynamic>> list,
    bool Function(String name) predicate,
  ) {
    if (list.isEmpty) return null;
    for (final item in list) {
      final name = (item['name']?.toString() ?? '').toLowerCase();
      if (predicate(name)) return item;
    }
    return list.first;
  }

  /// Pick the best platform asset from release assets: on Android prefer `universal` APK; on Windows prefer `.exe` setup else `.zip`.
  static Map<dynamic, dynamic>? selectBestAsset(
    Iterable<Map<dynamic, dynamic>> assets, {
    bool? isAndroid,
  }) {
    final normalized = assets.cast<Map<dynamic, dynamic>>().toList();
    final androidPlatform = isAndroid ?? Platform.isAndroid;
    if (androidPlatform) {
      final apks = normalized
          .where(
            (a) => (a['name']?.toString() ?? '').toLowerCase().endsWith('.apk'),
          )
          .toList();
      return _pickPreferred(apks, (name) => name.contains('universal'));
    }

    final exes = normalized
        .where(
          (a) => (a['name']?.toString() ?? '').toLowerCase().endsWith('.exe'),
        )
        .toList();
    if (exes.isNotEmpty) {
      return _pickPreferred(
        exes,
        (name) => name.contains('setup') || name.contains('windows'),
      );
    }

    final zips = normalized
        .where(
          (a) => (a['name']?.toString() ?? '').toLowerCase().endsWith('.zip'),
        )
        .toList();
    return _pickPreferred(zips, (name) => name.contains('windows'));
  }

  /// Open a URL in the platform's default browser.
  static Future<void> launchUrl(String url) async {
    try {
      if (Platform.isWindows) {
        await Process.run('cmd', ['/c', 'start', '', url]);
      } else if (Platform.isAndroid) {
        await _androidUpdateChannel.invokeMethod<void>('openUrl', {'url': url});
      }
    } catch (e) {
      debugPrint('Launch URL error: $e');
    }
  }

  /// Open a folder in Windows Explorer so users can access downloaded installers directly.
  static Future<void> openDownloadFolder() async {
    if (!Platform.isWindows) return;
    try {
      final dirPath = await getDownloadDirectoryPath();
      final dir = Directory(dirPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      await Process.start('explorer.exe', [dir.path]);
    } catch (e) {
      debugPrint('Open folder error: $e');
    }
  }

  static Future<bool> installAndroidApk(String filePath) async {
    if (!Platform.isAndroid) return false;
    return await _androidUpdateChannel.invokeMethod<bool>('installApk', {
          'filePath': filePath,
        }) ??
        false;
  }

  /// Get the safest download directory for installers.
  /// On Android, requests native externalCacheDir/cacheDir to ensure FileProvider compatibility.
  static Future<String> getDownloadDirectoryPath() async {
    if (Platform.isAndroid) {
      try {
        final path = await _androidUpdateChannel.invokeMethod<String>(
          'getDownloadDirectory',
        );
        if (path != null && path.trim().isNotEmpty) {
          return path.trim();
        }
      } catch (e) {
        debugPrint('Android getDownloadDirectory error: $e');
      }
      return Directory.systemTemp.path;
    } else {
      final userProfile =
          Platform.environment['USERPROFILE'] ?? 'C:\\Users\\Default';
      return '$userProfile\\Downloads\\iSecure_Updates';
    }
  }

  /// Check online GitHub repository for new release.
  static Future<AppUpdateInfo?> checkForUpdate() async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      return null;
    }
    await ensurePackageInfoLoaded();

    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 10);

    // 1. Try GitHub Releases API first
    try {
      final request = await client.getUrl(Uri.parse(apiLatestReleaseUrl));
      request.headers.set('User-Agent', 'iSecure-EduMaster-CCE-Pro');
      request.headers.set('Accept', 'application/vnd.github.v3+json');
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final Map<String, dynamic> data = jsonDecode(body);

        final tagName = data['tag_name']?.toString() ?? '';
        final title =
            data['name']?.toString() ?? 'iSecure EduMaster नवीन आवृत्ती';
        final notes = data['body']?.toString() ?? 'नवीन कार्यक्षमता व सुधारणा';
        final htmlUrl = data['html_url']?.toString() ?? repoUrl;
        final publishedAt =
            data['published_at']?.toString().split('T').first ?? '';

        String? downloadUrl;
        int? assetSize;

        if (data['assets'] is List && (data['assets'] as List).isNotEmpty) {
          final assets = (data['assets'] as List).whereType<Map>();
          final match = selectBestAsset(assets);
          if (match != null) {
            downloadUrl = match['browser_download_url']?.toString();
            assetSize = match['size'] is int ? match['size'] as int : null;
          }
        }

        downloadUrl ??= htmlUrl;

        final hasUpdate = isVersionNewer(tagName, currentVersion);

        client.close();
        return AppUpdateInfo(
          currentVersion: currentVersion,
          latestVersion: tagName.replaceAll('v', '').replaceAll('V', ''),
          releaseTitle: title,
          releaseNotes: notes,
          releaseDate: publishedAt,
          releasePageUrl: htmlUrl,
          downloadUrl: downloadUrl,
          assetSizeBytes: assetSize,
          hasUpdate: hasUpdate,
        );
      }
    } catch (e) {
      debugPrint('GitHub Releases API check error: $e');
    }

    // 2. Fallback to raw version.json if Releases API is empty or rate-limited
    try {
      final request = await client.getUrl(Uri.parse(rawVersionJsonUrl));
      request.headers.set('User-Agent', 'iSecure-EduMaster-CCE-Pro');
      final response = await request.close().timeout(
        const Duration(seconds: 8),
      );

      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final Map<String, dynamic> data = jsonDecode(body);

        final remoteVer = data['version']?.toString() ?? '';
        final title =
            data['title']?.toString() ??
            'iSecure EduMaster CCE Pro नवीन आवृत्ती';
        final notes =
            data['changelog']?.toString() ?? 'नवीन कार्यक्षमता व सुधारणा';
        final platformDownloadUrl = Platform.isAndroid
            ? data['android_download_url']
            : Platform.isWindows
            ? data['windows_download_url']
            : null;
        final downloadUrl =
            platformDownloadUrl?.toString() ??
            data['download_url']?.toString() ??
            '$repoUrl/releases/latest';
        final releaseDate = data['release_date']?.toString() ?? '';
        final isMandatory = data['is_mandatory'] == true;

        final hasUpdate = isVersionNewer(remoteVer, currentVersion);

        return AppUpdateInfo(
          currentVersion: currentVersion,
          latestVersion: remoteVer,
          releaseTitle: title,
          releaseNotes: notes,
          releaseDate: releaseDate,
          releasePageUrl: repoUrl,
          downloadUrl: downloadUrl,
          hasUpdate: hasUpdate,
          isMandatory: isMandatory,
        );
      }
    } catch (e) {
      debugPrint('Raw version.json check error: $e');
    } finally {
      client.close();
    }

    return null;
  }

  /// Download the installer on desktop or the APK into Android's private cache with resume & integrity checks.
  static Future<void> downloadInstaller({
    required String downloadUrl,
    required String fileName,
    int? expectedSizeBytes,
    String? overrideDownloadDir,
    required void Function(double progress, int downloaded, int total)
    onProgress,
    required void Function(String filePath) onComplete,
    required void Function(String error) onError,
  }) async {
    try {
      final downloadDirPath =
          overrideDownloadDir ?? await getDownloadDirectoryPath();
      final downloadDir = Directory(downloadDirPath);
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }

      final extension = detectAssetExtension(downloadUrl);
      final safeFileName =
          fileName.toLowerCase().endsWith(extension)
              ? fileName
              : '$fileName$extension';
      final sep = Platform.isWindows ? '\\' : '/';
      final filePath = '${downloadDir.path}$sep$safeFileName';
      final file = File(filePath);
      final partFile = File('$filePath.part');

      // Reuse already-downloaded verified installer only when exact expected size matches
      if (expectedSizeBytes != null &&
          expectedSizeBytes > 0 &&
          await file.exists() &&
          await file.length() == expectedSizeBytes &&
          await hasValidBinaryHeader(file, extension)) {
        onProgress(1.0, expectedSizeBytes, expectedSizeBytes);
        onComplete(filePath);
        return;
      }

      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }

      int downloadedBytes = 0;
      if (await partFile.exists()) {
        downloadedBytes = await partFile.length();
      }
      int totalBytes = expectedSizeBytes ?? -1;
      int retryCount = 0;
      const maxRetries = 6;
      String currentUrl = downloadUrl;

      while (retryCount < maxRetries) {
        HttpClient? client;
        IOSink? sink;
        try {
          client = HttpClient();
          client.connectionTimeout = const Duration(seconds: 30);
          client.idleTimeout = const Duration(seconds: 60);

          late HttpClientResponse response;
          var redirectHops = 0;
          while (true) {
            final request = await client.getUrl(Uri.parse(currentUrl));
            request.followRedirects = false;
            request.headers.set(
              'User-Agent',
              Platform.isAndroid
                  ? 'Mozilla/5.0 (Linux; Android) iSecure-EduMaster-CCE-Pro'
                  : 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) iSecure-EduMaster-CCE-Pro',
            );
            request.headers.set('Accept-Encoding', 'identity');
            if (downloadedBytes > 0) {
              request.headers.set('Range', 'bytes=$downloadedBytes-');
            }

            response = await request.close();
            if (response.isRedirect &&
                response.headers.value(HttpHeaders.locationHeader) != null &&
                redirectHops < 8) {
              final loc = response.headers.value(HttpHeaders.locationHeader)!;
              await response.drain<void>().catchError((_) {});
              currentUrl = Uri.parse(currentUrl).resolve(loc).toString();
              redirectHops++;
              continue;
            }
            break;
          }

          final contentType =
              response.headers.contentType?.mimeType.toLowerCase() ?? '';
          if (contentType == 'text/html' ||
              contentType == 'application/xhtml+xml' ||
              contentType == 'application/json') {
            await response.drain<void>().catchError((_) {});
            if (await partFile.exists()) {
              await partFile.delete();
            }
            throw const HttpException('अवैध डाउनलोड प्रतिसाद (HTML/JSON).');
          }

          if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable) {
            await response.drain<void>().catchError((_) {});
            final contentRange = response.headers.value('content-range') ?? '';
            final rangeMatch = RegExp(r'/\s*(\d+)').firstMatch(contentRange);
            final serverTotal = rangeMatch != null
                ? int.tryParse(rangeMatch.group(1)!)
                : null;
            final sizeMatches =
                downloadedBytes > 0 &&
                (serverTotal == null || downloadedBytes == serverTotal) &&
                (expectedSizeBytes == null ||
                    expectedSizeBytes <= 0 ||
                    downloadedBytes == expectedSizeBytes);

            if (sizeMatches && await hasValidBinaryHeader(partFile, extension)) {
              client.close();
              if (await file.exists()) {
                await file.delete();
              }
              await partFile.rename(filePath);
              onComplete(filePath);
              return;
            }

            // Corrupted or mismatched partial file: wipe and restart cleanly from byte 0
            if (await partFile.exists()) {
              await partFile.delete();
            }
            downloadedBytes = 0;
            currentUrl = downloadUrl;
            client.close();
            retryCount++;
            continue;
          }

          final isPartial = response.statusCode == HttpStatus.partialContent;
          final isOk = response.statusCode == HttpStatus.ok;
          if (!isPartial && !isOk) {
            await response.drain<void>().catchError((_) {});
            throw HttpException('सर्व्हर एरर: ${response.statusCode}');
          }

          if (isPartial) {
            sink = partFile.openWrite(mode: FileMode.append);
            if (totalBytes <= 0 && response.contentLength > 0) {
              totalBytes = downloadedBytes + response.contentLength;
            }
          } else {
            downloadedBytes = 0;
            totalBytes = response.contentLength > 0
                ? response.contentLength
                : (expectedSizeBytes ?? -1);
            sink = partFile.openWrite(mode: FileMode.write);
          }

          await for (final chunk in response) {
            downloadedBytes += chunk.length;
            sink.add(chunk);
            if (totalBytes > 0) {
              onProgress(
                (downloadedBytes / totalBytes).clamp(0.0, 1.0),
                downloadedBytes,
                totalBytes,
              );
            } else {
              onProgress(0.5, downloadedBytes, -1);
            }
          }

          await sink.flush();
          await sink.close();
          sink = null;
          client.close();
          client = null;

          final actualLength = await partFile.length();
          if (totalBytes > 0 && actualLength < totalBytes) {
            downloadedBytes = actualLength;
            throw HttpException(
              'अपूर्ण डाउनलोड ($actualLength / $totalBytes बाइट्स).',
            );
          }

          if (!await hasValidBinaryHeader(partFile, extension)) {
            if (await partFile.exists()) {
              await partFile.delete();
            }
            downloadedBytes = 0;
            throw const HttpException(
              'डाउनलोड केलेली फाइल अवैध किंवा खराब (Corrupted) आहे.',
            );
          }

          if (await file.exists()) {
            await file.delete();
          }
          await partFile.rename(filePath);
          onComplete(filePath);
          return;
        } catch (e) {
          try {
            await sink?.flush();
            await sink?.close();
          } catch (_) {}
          client?.close();

          retryCount++;
          currentUrl = downloadUrl;
          if (await partFile.exists()) {
            downloadedBytes = await partFile.length();
          } else {
            downloadedBytes = 0;
          }

          if (retryCount >= maxRetries) {
            onError(
              'डाउनलोड पूर्ण होऊ शकले नाही. कृपया इंटरनेट तपासा किंवा पुन्हा प्रयत्न करा.',
            );
            return;
          }

          await Future.delayed(Duration(seconds: retryCount));
        }
      }
    } catch (e) {
      onError('डाउनलोड करताना त्रुटी आली: $e');
    }
  }

  /// Extract a downloaded Windows release `.zip` archive into [stagingDirPath].
  static Future<void> extractZipPackage(
    String zipPath,
    String stagingDirPath,
  ) async {
    final zipFile = File(zipPath);
    if (!await hasValidBinaryHeader(zipFile, '.zip')) {
      throw const FormatException(
        'डाउनलोड केलेली ZIP अपडेट फाइल अवैध किंवा खराब आहे.',
      );
    }

    final stagingDir = Directory(stagingDirPath);
    if (await stagingDir.exists()) {
      await stagingDir.delete(recursive: true);
    }
    await stagingDir.create(recursive: true);

    await extractFileToDisk(zipPath, stagingDir.path);
  }

  /// Locate the directory containing the extracted Windows application bundle.
  static Future<String?> findExtractedAppRoot(
    String stagingDirPath, {
    String preferredExeName = 'myschool.exe',
  }) async {
    final rootDir = Directory(stagingDirPath);
    if (!await rootDir.exists()) return null;

    Future<String?> inspectDir(Directory dir) async {
      final preferredExe = File(
        '${dir.path}${Platform.pathSeparator}$preferredExeName',
      );
      if (await preferredExe.exists()) return dir.path;

      final entries = await dir.list(followLinks: false).toList();
      final exeFiles = entries
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.exe'))
          .toList();
      if (exeFiles.isEmpty) return null;

      final hasFlutterRuntime = entries.whereType<File>().any(
        (f) => f.uri.pathSegments.last.toLowerCase() == 'flutter_windows.dll',
      );
      if (hasFlutterRuntime || exeFiles.length == 1) {
        return dir.path;
      }
      return exeFiles.first.parent.path;
    }

    final directMatch = await inspectDir(rootDir);
    if (directMatch != null) return directMatch;

    final children = await rootDir.list(followLinks: false).toList();
    for (final entity in children.whereType<Directory>()) {
      final nestedMatch = await inspectDir(entity);
      if (nestedMatch != null) return nestedMatch;
    }
    return null;
  }

  /// Check whether [dirPath] permits creating/overwriting files without elevation.
  static bool isDirectoryWritable(String dirPath) {
    try {
      final dir = Directory(dirPath);
      if (!dir.existsSync()) return false;
      final probe = File(
        '${dir.path}${Platform.pathSeparator}.isecure_write_probe_$pid.tmp',
      );
      probe.writeAsStringSync('ok', flush: true);
      probe.deleteSync();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Escape percent signs and strip trailing backslashes for Windows `.cmd` scripts.
  static String _sanitizeBatchPath(String path) {
    final trimmed = path.replaceAll(RegExp(r'[\\/]+$'), '');
    return trimmed.replaceAll('%', '%%');
  }

  /// Generate a self-cleaning Windows batch script that waits for app exit, swaps files, and relaunches.
  static String buildWindowsUpdaterScript({
    required int appPid,
    required String sourceDir,
    required String targetDir,
    required String stagingRootDir,
    required String exeName,
    required String logFilePath,
    bool relaunchAfterInstall = true,
  }) {
    final src = _sanitizeBatchPath(sourceDir);
    final dst = _sanitizeBatchPath(targetDir);
    final staging = _sanitizeBatchPath(stagingRootDir);
    final exe = _sanitizeBatchPath(
      '$dst${Platform.pathSeparator}$exeName',
    );
    final log = _sanitizeBatchPath(logFilePath);

    return [
      '@echo off',
      'chcp 65001 >nul',
      'setlocal EnableExtensions',
      'set "APP_PID=$appPid"',
      'set "SRC_DIR=$src"',
      'set "DST_DIR=$dst"',
      'set "STAGING_ROOT=$staging"',
      'set "APP_EXE=$exe"',
      'set "LOG_FILE=$log"',
      'echo Starting iSecure EduMaster update for PID %APP_PID% > "%LOG_FILE%"',
      r'powershell -NoProfile -ExecutionPolicy Bypass -Command "$p = Get-Process -Id %APP_PID% -ErrorAction SilentlyContinue; if ($p) { if (-not $p.WaitForExit(30000)) { Stop-Process -Id %APP_PID% -Force -ErrorAction SilentlyContinue }; Start-Sleep -Milliseconds 600 }" >> "%LOG_FILE%" 2>&1',
      ':copy_files',
      'echo Copying files from "%SRC_DIR%" to "%DST_DIR%" >> "%LOG_FILE%"',
      'robocopy "%SRC_DIR%" "%DST_DIR%" /E /IS /IT /R:8 /W:1 /NP >> "%LOG_FILE%" 2>&1',
      'if errorlevel 8 goto xcopy_fallback',
      'goto cleanup_launch',
      ':xcopy_fallback',
      'echo Robocopy reported error, falling back to xcopy >> "%LOG_FILE%"',
      'xcopy "%SRC_DIR%\\*" "%DST_DIR%\\" /E /Y /H /R /I >> "%LOG_FILE%" 2>&1',
      'if errorlevel 1 goto copy_failed',
      ':cleanup_launch',
      'if exist "%STAGING_ROOT%" rmdir /S /Q "%STAGING_ROOT%" >> "%LOG_FILE%" 2>&1',
      if (relaunchAfterInstall) ...[
        'echo Relaunching "%APP_EXE%" >> "%LOG_FILE%"',
        'if exist "%APP_EXE%" start "" /D "%DST_DIR%" "%APP_EXE%"',
      ],
      '(goto) 2>nul & del "%~f0"',
      'exit /b 0',
      ':copy_failed',
      'echo Update file copy failed >> "%LOG_FILE%"',
      'exit /b 1',
      '',
    ].join('\r\n');
  }

  /// Apply a downloaded Windows update package (`.zip` bundle or `.exe` installer).
  static Future<void> installWindowsPackage({
    required String filePath,
    required String version,
    void Function(String status)? onStatus,
    bool exitAppAfterLaunch = true,
  }) async {
    if (!Platform.isWindows) {
      throw UnsupportedError('Windows package install is only supported on Windows.');
    }

    final file = File(filePath);
    if (!await file.exists()) {
      throw const FileSystemException('डाउनलोड केलेली अपडेट फाइल सापडली नाही.');
    }

    final lowerPath = filePath.toLowerCase();
    final downloadsDir = await getDownloadDirectoryPath();
    final cleanVersion = version.replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '');
    final safeVer = cleanVersion.isEmpty ? 'latest' : cleanVersion;

    if (lowerPath.endsWith('.zip')) {
      onStatus?.call('अपडेट पॅकेज अनझिप केले जात आहे...');
      final stagingDirPath = '$downloadsDir\\staging_$safeVer';
      await extractZipPackage(filePath, stagingDirPath);

      final currentExe = File(Platform.resolvedExecutable);
      final currentExeName = currentExe.uri.pathSegments
          .where((segment) => segment.isNotEmpty)
          .last;
      final preferredExe = currentExeName.toLowerCase().endsWith('.exe')
          ? currentExeName
          : 'myschool.exe';

      final extractedRoot = await findExtractedAppRoot(
        stagingDirPath,
        preferredExeName: preferredExe,
      );
      if (extractedRoot == null) {
        throw const FormatException(
          'अपडेट पॅकेजमध्ये Windows प्रोग्राम फाइल्स सापडल्या नाहीत.',
        );
      }

      // Match target exe filename inside extracted package if different
      final extractedDir = Directory(extractedRoot);
      final extractedTargetExe = File('$extractedRoot\\$preferredExe').existsSync()
          ? preferredExe
          : File('$extractedRoot\\myschool.exe').existsSync()
          ? 'myschool.exe'
          : extractedDir
                .listSync(followLinks: false)
                .whereType<File>()
                .firstWhere(
                  (f) => f.path.toLowerCase().endsWith('.exe'),
                )
                .uri
                .pathSegments
                .last;

      final targetDir = currentExe.parent.path;
      final scriptPath = '$downloadsDir\\install_update_$safeVer.cmd';
      final logPath = '$downloadsDir\\update_install.log';

      final scriptContent = buildWindowsUpdaterScript(
        appPid: pid,
        sourceDir: extractedRoot,
        targetDir: targetDir,
        stagingRootDir: stagingDirPath,
        exeName: extractedTargetExe,
        logFilePath: logPath,
      );
      await File(scriptPath).writeAsString(scriptContent, flush: true);

      onStatus?.call('अपडेट इन्स्टॉल होत आहे... सॉफ्टवेअर पुन्हा सुरू होईल.');

      final writable = isDirectoryWritable(targetDir);
      if (writable) {
        await Process.start(
          'cmd.exe',
          ['/c', scriptPath],
          mode: ProcessStartMode.detached,
        );
      } else {
        final escapedScript = scriptPath.replaceAll("'", "''");
        final psRes = await Process.run('powershell.exe', [
          '-NoProfile',
          '-ExecutionPolicy',
          'Bypass',
          '-WindowStyle',
          'Hidden',
          '-Command',
          "Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', '\"$escapedScript\"' -Verb RunAs -WindowStyle Hidden",
        ]);
        if (psRes.exitCode != 0) {
          throw const ProcessException(
            'powershell.exe',
            [],
            'अपडेट इन्स्टॉल करण्यासाठी Administrator परवानगी आवश्यक आहे.',
          );
        }
      }

      await Future.delayed(const Duration(milliseconds: 500));
      if (exitAppAfterLaunch) {
        exit(0);
      }
      return;
    }

    // Standalone .exe setup installer path
    if (!await hasValidBinaryHeader(file, '.exe')) {
      throw const FormatException(
        'डाउनलोड केलेली .exe सेटअप फाइल वैध नाही किंवा अपूर्ण आहे.',
      );
    }

    onStatus?.call('सेटअप इन्स्टॉलर सुरू होत आहे...');
    await Process.start(filePath, [], mode: ProcessStartMode.detached);
    await Future.delayed(const Duration(milliseconds: 800));
    if (exitAppAfterLaunch) {
      exit(0);
    }
  }

  /// Show interactive update dialog.
  static void showUpdateModal(BuildContext context, AppUpdateInfo info) {
    showDialog(
      context: context,
      barrierDismissible: !info.isMandatory,
      builder: (ctx) => _UpdateDialogContent(info: info),
    );
  }
}

class _UpdateDialogContent extends StatefulWidget {
  final AppUpdateInfo info;

  const _UpdateDialogContent({required this.info});

  @override
  State<_UpdateDialogContent> createState() => _UpdateDialogContentState();
}

class _UpdateDialogContentState extends State<_UpdateDialogContent>
    with WidgetsBindingObserver {
  bool _isDownloading = false;
  bool _isInstalling = false;
  bool _awaitingInstallPermission = false;
  double _downloadProgress = 0.0;
  String _statusText = '';
  String? _downloadedFilePath;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        Platform.isAndroid &&
        _awaitingInstallPermission &&
        _downloadedFilePath != null &&
        !_isInstalling &&
        mounted) {
      _awaitingInstallPermission = false;
      _installDownloadedApk();
    }
  }

  Future<void> _startDirectDownload() async {
    if (_downloadedFilePath != null) {
      await _installDownloadedPackage();
      return;
    }

    final url = widget.info.downloadUrl;
    if (url == null || !url.startsWith('http')) {
      AppUpdateService.launchUrl(widget.info.releasePageUrl);
      return;
    }

    if (!AppUpdateService.isInstallableAssetUrl(url)) {
      await AppUpdateService.launchUrl(widget.info.releasePageUrl);
      return;
    }

    setState(() {
      _isDownloading = true;
      _isInstalling = false;
      _awaitingInstallPermission = false;
      _hasError = false;
      _downloadProgress = 0.0;
      _statusText = 'डाउनलोड सुरू होत आहे...';
    });

    final fileName = AppUpdateService.buildInstallerFileName(
      widget.info.latestVersion,
      url,
    );

    await AppUpdateService.downloadInstaller(
      downloadUrl: url,
      fileName: fileName,
      expectedSizeBytes: widget.info.assetSizeBytes,
      onProgress: (prog, downloaded, total) {
        if (!mounted) return;
        setState(() {
          _downloadProgress = prog;
          if (total > 0) {
            final dMb = (downloaded / (1024 * 1024)).toStringAsFixed(1);
            final tMb = (total / (1024 * 1024)).toStringAsFixed(1);
            _statusText =
                'डाउनलोड होत आहे: $dMb MB / $tMb MB (${(prog * 100).toInt()}%)';
          } else {
            final dMb = (downloaded / (1024 * 1024)).toStringAsFixed(1);
            _statusText = 'डाउनलोड होत आहे: $dMb MB...';
          }
        });
      },
      onComplete: (filePath) async {
        if (!mounted) return;
        setState(() {
          _isDownloading = false;
          _hasError = false;
          _downloadProgress = 1.0;
          _downloadedFilePath = filePath;
          _statusText = 'डाउनलोड पूर्ण! इन्स्टॉलेशन सुरू होत आहे...';
        });

        await _installDownloadedPackage();
      },
      onError: (err) {
        if (!mounted) return;
        setState(() {
          _isDownloading = false;
          _isInstalling = false;
          _hasError = true;
          _statusText = err;
        });
      },
    );
  }

  Future<void> _installDownloadedPackage() async {
    if (Platform.isAndroid) {
      await _installDownloadedApk();
    } else {
      await _installDownloadedWindowsPackage();
    }
  }

  Future<void> _installDownloadedWindowsPackage() async {
    final filePath = _downloadedFilePath;
    if (filePath == null || _isInstalling) return;

    setState(() {
      _isInstalling = true;
      _hasError = false;
      _statusText = 'अपडेट पॅकेज तयार होत आहे...';
    });

    try {
      await AppUpdateService.installWindowsPackage(
        filePath: filePath,
        version: widget.info.latestVersion,
        onStatus: (status) {
          if (!mounted) return;
          setState(() {
            _statusText = status;
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _isInstalling = false;
        _hasError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInstalling = false;
        _hasError = true;
        _statusText = 'अपडेट इन्स्टॉल करताना अडचण आली: $e';
      });
    }
  }

  Future<void> _installDownloadedApk() async {
    final filePath = _downloadedFilePath;
    if (filePath == null || _isInstalling) return;

    setState(() {
      _isInstalling = true;
      _hasError = false;
      _statusText = 'ॲप इन्स्टॉलर उघडत आहे...';
    });

    try {
      final installerOpened = await AppUpdateService.installAndroidApk(
        filePath,
      );
      if (!mounted) return;
      setState(() {
        _isInstalling = false;
        if (installerOpened) {
          _awaitingInstallPermission = false;
          _hasError = false;
          _statusText = 'कृपया स्क्रीनवरील "Install / Update" बटनावर क्लिक करा.';
        } else {
          _awaitingInstallPermission = true;
          _hasError = false;
          _statusText =
              'कृपया सेटिंग्जमध्ये "Allow from this source" (अज्ञात ॲप्स) परवानगी द्या; परत आल्यावर इन्स्टॉलर आपोआप उघडेल.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInstalling = false;
        _awaitingInstallPermission = false;
        _hasError = true;
        _statusText = 'इन्स्टॉलर उघडताना अडचण आली: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final isCompact = MediaQuery.sizeOf(context).width < 500;
    final isBusy = _isDownloading || _isInstalling;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titlePadding: EdgeInsets.zero,
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.system_update_rounded,
              color: Colors.white,
              size: 24,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'नवीन व्हर्जन अपडेट (New Version Update)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
      content: SizedBox(
        width: isCompact ? MediaQuery.sizeOf(context).width * 0.8 : 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Old Version and New Version comparison box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Old Version
                  Flexible(
                    child: Column(
                      children: [
                        const Text(
                          'जुनी आवृत्ती\n(Old Version)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'v${info.currentVersion}',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Arrow
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),

                  // New Version
                  Flexible(
                    child: Column(
                      children: [
                        const Text(
                          'नवीन आवृत्ती\n(New Version)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF86EFAC)),
                          ),
                          child: Text(
                            'v${info.latestVersion}',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Download Progress Bar if downloading, installing, or error
            if (isBusy ||
                _downloadProgress > 0 ||
                _hasError ||
                _awaitingInstallPermission) ...[
              const SizedBox(height: 16),
              if (!_hasError) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: _isInstalling
                        ? null
                        : (_downloadProgress > 0 ? _downloadProgress : null),
                    backgroundColor: const Color(0xFFE2E8F0),
                    color: AppColors.primary,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                _statusText.isNotEmpty
                    ? _statusText
                    : 'अपडेट डाउनलोड होत आहे...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _hasError
                      ? const Color(0xFFDC2626)
                      : (_awaitingInstallPermission
                          ? const Color(0xFFD97706)
                          : AppColors.primary),
                ),
              ),
            ],
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        if (_hasError && _downloadedFilePath == null) ...[
          TextButton(
            onPressed: () {
              final directUrl =
                  widget.info.downloadUrl ?? widget.info.releasePageUrl;
              AppUpdateService.launchUrl(directUrl);
            },
            child: const Text(
              'ब्राउझरमध्ये डाउनलोड करा',
              style: TextStyle(fontSize: 12),
            ),
          ),
          ElevatedButton(
            onPressed: _startDirectDownload,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: const Text('पुन्हा प्रयत्न करा'),
          ),
        ] else ...[
          if (_hasError && _downloadedFilePath != null && Platform.isWindows)
            TextButton(
              onPressed: AppUpdateService.openDownloadFolder,
              child: const Text(
                'फोल्डर उघडा',
                style: TextStyle(fontSize: 12),
              ),
            ),
          if (!info.isMandatory && !isBusy)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'रद्द करा (Cancel)',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          ElevatedButton.icon(
            onPressed: isBusy ? null : _startDirectDownload,
            icon: isBusy
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(
                    _downloadedFilePath != null
                        ? Icons.install_desktop_rounded
                        : Icons.download_rounded,
                    size: 18,
                  ),
            label: Text(
              _isDownloading
                  ? 'डाउनलोड होत आहे...'
                  : _isInstalling
                  ? 'इन्स्टॉल होत आहे...'
                  : _downloadedFilePath != null
                  ? (_hasError ? 'पुन्हा इन्स्टॉल करा' : 'इन्स्टॉल करा')
                  : 'अपडेट करा (Update)',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
