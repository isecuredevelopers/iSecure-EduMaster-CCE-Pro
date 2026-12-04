import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myschool/core/services/app_update_service.dart';

Uint8List _buildSampleWindowsReleaseZip({bool wrapInSubdir = false}) {
  final archive = Archive();
  final prefix = wrapInSubdir ? 'Release/' : '';

  final exeBytes = Uint8List.fromList([
    0x4D,
    0x5A,
    ...List<int>.filled(80, 0x01),
  ]);
  final dllBytes = Uint8List.fromList([
    0x4D,
    0x5A,
    ...List<int>.filled(48, 0x02),
  ]);
  final assetBytes = Uint8List.fromList('edu_master_asset_v154'.codeUnits);

  archive.addFile(
    ArchiveFile('${prefix}myschool.exe', exeBytes.length, exeBytes),
  );
  archive.addFile(
    ArchiveFile('${prefix}flutter_windows.dll', dllBytes.length, dllBytes),
  );
  archive.addFile(
    ArchiveFile(
      '${prefix}data/flutter_assets/version.txt',
      assetBytes.length,
      assetBytes,
    ),
  );

  final encoded = ZipEncoder().encode(archive);
  return Uint8List.fromList(encoded);
}

void main() {
  group('AppUpdateService package discovery, download & install helpers', () {
    test(
      'preserves true .zip and .exe extensions on Windows and .apk on Android',
      () {
        const zipUrl =
            'https://github.com/isecuredevelopers/iSecure-EduMaster-CCE-Pro/releases/download/v1.5.4/iSecure-EduMaster-CCE-Pro-v1.5.4-Windows.zip';
        const exeUrl =
            'https://github.com/isecuredevelopers/iSecure-EduMaster-CCE-Pro/releases/download/v1.5.4/iSecure-EduMaster-CCE-Pro-v1.5.4-Setup.exe';
        const apkUrl =
            'https://github.com/isecuredevelopers/iSecure-EduMaster-CCE-Pro/releases/download/v1.5.4/iSecure-EduMaster-CCE-Pro-v1.5.4-Android.apk';

        expect(
          AppUpdateService.detectAssetExtension(zipUrl, isAndroid: false),
          '.zip',
        );
        expect(
          AppUpdateService.detectAssetExtension(exeUrl, isAndroid: false),
          '.exe',
        );
        expect(
          AppUpdateService.detectAssetExtension(apkUrl, isAndroid: true),
          '.apk',
        );

        expect(
          AppUpdateService.buildInstallerFileName(
            '1.5.4',
            zipUrl,
            isAndroid: false,
          ),
          'iSecure-EduMaster-1.5.4-Windows.zip',
        );
        expect(
          AppUpdateService.buildInstallerFileName(
            '1.5.4',
            exeUrl,
            isAndroid: false,
          ),
          'iSecure-EduMaster-1.5.4-Setup.exe',
        );
        expect(
          AppUpdateService.buildInstallerFileName(
            '1.5.4',
            apkUrl,
            isAndroid: true,
          ),
          'iSecure-EduMaster-1.5.4.apk',
        );
      },
    );

    test(
      'selectBestAsset selects Windows ZIP when no EXE exists, prefers Setup EXE if present',
      () {
        final zipOnlyAssets = [
          {
            'name': 'iSecure-EduMaster-CCE-Pro-v1.5.4-Android.apk',
            'size': 70000000,
          },
          {
            'name': 'iSecure-EduMaster-CCE-Pro-v1.5.4-Windows.zip',
            'size': 18000000,
          },
          {'name': 'version.json', 'size': 500},
        ];
        expect(
          AppUpdateService.selectBestAsset(
            zipOnlyAssets,
            isAndroid: false,
          )?['name'],
          'iSecure-EduMaster-CCE-Pro-v1.5.4-Windows.zip',
        );
        expect(
          AppUpdateService.selectBestAsset(
            zipOnlyAssets,
            isAndroid: true,
          )?['name'],
          'iSecure-EduMaster-CCE-Pro-v1.5.4-Android.apk',
        );

        final mixedAssets = [
          {
            'name': 'iSecure-EduMaster-CCE-Pro-v1.5.4-Windows.zip',
            'size': 18000000,
          },
          {
            'name': 'iSecure-EduMaster-CCE-Pro-v1.5.4-Windows-Setup.exe',
            'size': 19000000,
          },
        ];
        expect(
          AppUpdateService.selectBestAsset(
            mixedAssets,
            isAndroid: false,
          )?['name'],
          'iSecure-EduMaster-CCE-Pro-v1.5.4-Windows-Setup.exe',
        );
      },
    );

    test(
      'extractZipPackage unpacks flat and nested Windows bundles cleanly',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'isecure_zip_test_',
        );
        try {
          final flatZipPath = '${tempDir.path}${Platform.pathSeparator}flat.zip';
          final flatZipBytes = _buildSampleWindowsReleaseZip(
            wrapInSubdir: false,
          );
          await File(flatZipPath).writeAsBytes(flatZipBytes, flush: true);

          expect(
            await AppUpdateService.hasValidBinaryHeader(
              File(flatZipPath),
              '.zip',
            ),
            isTrue,
          );

          final flatStaging =
              '${tempDir.path}${Platform.pathSeparator}staging_flat';
          await AppUpdateService.extractZipPackage(flatZipPath, flatStaging);
          final flatRoot = await AppUpdateService.findExtractedAppRoot(
            flatStaging,
          );
          expect(flatRoot, flatStaging);
          expect(
            File('$flatRoot${Platform.pathSeparator}myschool.exe').existsSync(),
            isTrue,
          );
          expect(
            File(
              '$flatRoot${Platform.pathSeparator}data${Platform.pathSeparator}flutter_assets${Platform.pathSeparator}version.txt',
            ).readAsStringSync(),
            'edu_master_asset_v154',
          );

          final nestedZipPath =
              '${tempDir.path}${Platform.pathSeparator}nested.zip';
          await File(nestedZipPath).writeAsBytes(
            _buildSampleWindowsReleaseZip(wrapInSubdir: true),
            flush: true,
          );
          final nestedStaging =
              '${tempDir.path}${Platform.pathSeparator}staging_nested';
          await AppUpdateService.extractZipPackage(
            nestedZipPath,
            nestedStaging,
          );
          final nestedRoot = await AppUpdateService.findExtractedAppRoot(
            nestedStaging,
          );
          expect(nestedRoot, '$nestedStaging${Platform.pathSeparator}Release');
        } finally {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        }
      },
    );

    test('hasValidBinaryHeader rejects HTML/corrupt payloads', () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'isecure_hdr_test_',
      );
      try {
        final htmlFile = File('${tempDir.path}${Platform.pathSeparator}bad.zip');
        await htmlFile.writeAsString(
          '<html><body>Not Found - Error 404 Page Placeholder Text Content</body></html>',
          flush: true,
        );
        expect(
          await AppUpdateService.hasValidBinaryHeader(htmlFile, '.zip'),
          isFalse,
        );
        expect(
          await AppUpdateService.hasValidBinaryHeader(htmlFile, '.apk'),
          isFalse,
        );
        expect(
          await AppUpdateService.hasValidBinaryHeader(htmlFile, '.exe'),
          isFalse,
        );
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });

    test(
      'downloadInstaller handles HTTP redirect, range resume, and recovers from corrupt 416',
      () async {
        final payload = _buildSampleWindowsReleaseZip();
        final tempDir = await Directory.systemTemp.createTemp(
          'isecure_dl_test_',
        );
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

        try {
          server.listen((HttpRequest req) async {
            if (req.uri.path == '/redirect.zip') {
              req.response.statusCode = HttpStatus.found;
              req.response.headers.set(
                HttpHeaders.locationHeader,
                'http://127.0.0.1:${server.port}/asset/iSecure-Windows.zip',
              );
              await req.response.close();
              return;
            }
            if (req.uri.path == '/asset/iSecure-Windows.zip') {
              final rangeHeader = req.headers.value(HttpHeaders.rangeHeader);
              if (rangeHeader != null && rangeHeader.startsWith('bytes=')) {
                final start =
                    int.tryParse(
                      rangeHeader.replaceAll('bytes=', '').replaceAll('-', ''),
                    ) ??
                    0;
                if (start >= payload.length) {
                  req.response.statusCode =
                      HttpStatus.requestedRangeNotSatisfiable;
                  req.response.headers.set(
                    'Content-Range',
                    'bytes */${payload.length}',
                  );
                  await req.response.close();
                  return;
                }
                final slice = payload.sublist(start);
                req.response.statusCode = HttpStatus.partialContent;
                req.response.headers.contentLength = slice.length;
                req.response.headers.set(
                  'Content-Range',
                  'bytes $start-${payload.length - 1}/${payload.length}',
                );
                req.response.add(slice);
                await req.response.close();
                return;
              }
              req.response.statusCode = HttpStatus.ok;
              req.response.headers.contentLength = payload.length;
              req.response.add(payload);
              await req.response.close();
              return;
            }
            req.response.statusCode = HttpStatus.notFound;
            await req.response.close();
          });

          // Pre-seed corrupt partial file larger than payload so 416 triggers wipe & clean re-download
          final corruptPart = File(
            '${tempDir.path}${Platform.pathSeparator}iSecure-EduMaster-1.5.4-Windows.zip.part',
          );
          await corruptPart.writeAsBytes(
            List<int>.filled(payload.length + 32, 0x3C),
            flush: true,
          );

          String? completedPath;
          String? errorMsg;
          await AppUpdateService.downloadInstaller(
            downloadUrl: 'http://127.0.0.1:${server.port}/redirect.zip',
            fileName: 'iSecure-EduMaster-1.5.4-Windows.zip',
            expectedSizeBytes: payload.length,
            overrideDownloadDir: tempDir.path,
            onProgress: (_, _, _) {},
            onComplete: (path) => completedPath = path,
            onError: (err) => errorMsg = err,
          );

          expect(errorMsg, isNull);
          expect(completedPath, isNotNull);
          expect(await File(completedPath!).readAsBytes(), payload);
          expect(await corruptPart.exists(), isFalse);
        } finally {
          await server.close(force: true);
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        }
      },
    );

    test(
      'buildWindowsUpdaterScript generates safe quoted wait, robocopy, and relaunch script',
      () {
        final script = AppUpdateService.buildWindowsUpdaterScript(
          appPid: 4242,
          sourceDir:
              r'C:\Users\Test User\Downloads\iSecure_Updates\staging_1.5.4\',
          targetDir: r'C:\Program Files (x86)\iSecure EduMaster\',
          stagingRootDir:
              r'C:\Users\Test User\Downloads\iSecure_Updates\staging_1.5.4',
          exeName: 'myschool.exe',
          logFilePath:
              r'C:\Users\Test User\Downloads\iSecure_Updates\update_install.log',
        );

        expect(script, contains('set "APP_PID=4242"'));
        expect(script, contains('robocopy "%SRC_DIR%" "%DST_DIR%" /E /IS /IT'));
        expect(
          script,
          contains(r'Get-Process -Id %APP_PID% -ErrorAction SilentlyContinue'),
        );
        expect(script, contains('start "" /D "%DST_DIR%" "%APP_EXE%"'));
        expect(
          script,
          contains(r'C:\Program Files (x86)\iSecure EduMaster\myschool.exe'),
        );
      },
    );

    if (Platform.isWindows) {
      test(
        'executes generated Windows updater script to replace files and preserve existing user files',
        () async {
          final tempDir = await Directory.systemTemp.createTemp(
            'isecure_win_swap_',
          );
          try {
            final zipPath = '${tempDir.path}\\update.zip';
            await File(zipPath).writeAsBytes(
              _buildSampleWindowsReleaseZip(wrapInSubdir: true),
              flush: true,
            );

            final stagingDir = '${tempDir.path}\\staging_1.5.4';
            await AppUpdateService.extractZipPackage(zipPath, stagingDir);
            final extractedRoot = await AppUpdateService.findExtractedAppRoot(
              stagingDir,
            );
            expect(extractedRoot, isNotNull);

            final targetDir = Directory('${tempDir.path}\\Installed App');
            await targetDir.create(recursive: true);
            await File('${targetDir.path}\\myschool.exe').writeAsString(
              'old_exe',
              flush: true,
            );
            await File('${targetDir.path}\\local_school_notes.txt').writeAsString(
              'preserve_me',
              flush: true,
            );

            final scriptPath = '${tempDir.path}\\apply_update.cmd';
            final logPath = '${tempDir.path}\\update.log';
            final script = AppUpdateService.buildWindowsUpdaterScript(
              appPid: 99999999,
              sourceDir: extractedRoot!,
              targetDir: targetDir.path,
              stagingRootDir: stagingDir,
              exeName: 'myschool.exe',
              logFilePath: logPath,
              relaunchAfterInstall: false,
            );
            await File(scriptPath).writeAsString(script, flush: true);

            final res = await Process.run('cmd.exe', ['/c', scriptPath]);
            expect(res.exitCode, 0, reason: '${res.stdout}\n${res.stderr}');
            expect(
              await File('${targetDir.path}\\myschool.exe').length(),
              greaterThan(20),
            );
            expect(
              await File(
                '${targetDir.path}\\data\\flutter_assets\\version.txt',
              ).readAsString(),
              'edu_master_asset_v154',
            );
            expect(
              await File('${targetDir.path}\\local_school_notes.txt')
                  .readAsString(),
              'preserve_me',
            );
            expect(Directory(stagingDir).existsSync(), isFalse);
            expect(File(scriptPath).existsSync(), isFalse);
          } finally {
            if (await tempDir.exists()) {
              await tempDir.delete(recursive: true);
            }
          }
        },
      );
    }

    test('isTrustedDownloadUrl enforces HTTPS outside test loopback', () {
      expect(
        AppUpdateService.isTrustedDownloadUrl(
          'https://github.com/isecuredevelopers/iSecure-EduMaster-CCE-Pro-Releases/releases/download/v1.5.5/app.apk',
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isTrustedDownloadUrl(
          'http://example.com/app.apk',
          allowLoopbackForTest: false,
        ),
        isFalse,
      );
      expect(
        AppUpdateService.isTrustedDownloadUrl(
          'http://127.0.0.1:8080/update.zip',
          allowLoopbackForTest: true,
        ),
        isTrue,
      );
    });

    test('downloadInstaller verifies expectedSha256 and rejects tampered payloads', () async {
      final payload = _buildSampleWindowsReleaseZip();
      final validSha = sha256.convert(payload).toString();
      final tamperedSha = List<String>.filled(64, 'a').join();
      final tempDir = await Directory.systemTemp.createTemp('isecure_sha_test_');
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

      try {
        server.listen((HttpRequest req) async {
          req.response.statusCode = HttpStatus.ok;
          req.response.headers.contentLength = payload.length;
          req.response.add(payload);
          await req.response.close();
        });

        String? completedPath;
        String? errorMsg;
        await AppUpdateService.downloadInstaller(
          downloadUrl: 'http://127.0.0.1:${server.port}/release.zip',
          fileName: 'iSecure-EduMaster-1.5.5-Windows.zip',
          expectedSizeBytes: payload.length,
          expectedSha256: validSha,
          overrideDownloadDir: tempDir.path,
          onProgress: (_, _, _) {},
          onComplete: (p) => completedPath = p,
          onError: (e) => errorMsg = e,
        );
        expect(errorMsg, isNull);
        expect(completedPath, isNotNull);

        // Delete cached valid file then verify mismatched SHA-256 fails cleanly
        await File(completedPath!).delete();
        String? badPath;
        String? badErr;
        await AppUpdateService.downloadInstaller(
          downloadUrl: 'http://127.0.0.1:${server.port}/release.zip',
          fileName: 'iSecure-EduMaster-1.5.5-Windows.zip',
          expectedSizeBytes: payload.length,
          expectedSha256: tamperedSha,
          overrideDownloadDir: tempDir.path,
          onProgress: (_, _, _) {},
          onComplete: (p) => badPath = p,
          onError: (e) => badErr = e,
        );
        expect(badPath, isNull);
        expect(badErr, isNotNull);
      } finally {
        await server.close(force: true);
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });

    test('checkForUpdateWithFeeds prefers public Releases repo and never hits private fallback once live', () async {
      final requestedPaths = <String>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

      try {
        server.listen((HttpRequest req) async {
          requestedPaths.add(req.uri.path);
          if (req.uri.path == '/releases-repo/releases/latest/download/version.json') {
            req.response.statusCode = HttpStatus.ok;
            req.response.write(
              jsonEncode({
                'version': '1.5.5',
                'title': 'v1.5.5 Public Releases',
                'android_download_url':
                    'http://127.0.0.1:${server.port}/releases-repo/v1.5.5.apk',
                'windows_download_url':
                    'http://127.0.0.1:${server.port}/releases-repo/v1.5.5.zip',
                'android_size_bytes': 70000123,
                'windows_size_bytes': 18900456,
                'android_sha256': List<String>.filled(64, '1').join(),
                'windows_sha256': List<String>.filled(64, '2').join(),
              }),
            );
            await req.response.close();
            return;
          }
          if (req.uri.path == '/private-fallback/releases/latest/download/version.json') {
            req.response.statusCode = HttpStatus.ok;
            req.response.write(
              jsonEncode({
                'version': '1.5.4',
                'windows_download_url':
                    'http://127.0.0.1:${server.port}/private-fallback/v1.5.4.zip',
              }),
            );
            await req.response.close();
            return;
          }
          req.response.statusCode = HttpStatus.notFound;
          await req.response.close();
        });

        final base = 'http://127.0.0.1:${server.port}';
        final activeInfo = await AppUpdateService.checkForUpdateWithFeeds(
          currentVer: '1.5.5',
          isAndroid: false,
          allowLoopbackForTest: true,
          feeds: [
            (
              repoUrl: '$base/releases-repo',
              releaseManifestUrl: '$base/releases-repo/releases/latest/download/version.json',
              rawManifestUrl: '$base/releases-repo/raw/version.json',
              apiLatestReleaseUrl: '$base/releases-repo/api/latest',
            ),
            (
              repoUrl: '$base/private-fallback',
              releaseManifestUrl: '$base/private-fallback/releases/latest/download/version.json',
              rawManifestUrl: '$base/private-fallback/raw/version.json',
              apiLatestReleaseUrl: '$base/private-fallback/api/latest',
            ),
          ],
        );

        expect(activeInfo, isNotNull);
        expect(activeInfo!.latestVersion, '1.5.5');
        expect(activeInfo.hasUpdate, isFalse);
        expect(activeInfo.assetSizeBytes, 18900456);
        expect(activeInfo.sha256, List<String>.filled(64, '2').join());
        // Public Releases repo answered 200 OK cleanly, so fallback/private repo is never touched
        expect(requestedPaths, ['/releases-repo/releases/latest/download/version.json']);

        // When primary does not exist yet (404 across endpoints), transition fallback works seamlessly
        requestedPaths.clear();
        final fallbackInfo = await AppUpdateService.checkForUpdateWithFeeds(
          currentVer: '1.5.3',
          isAndroid: false,
          allowLoopbackForTest: true,
          feeds: [
            (
              repoUrl: '$base/missing-releases-repo',
              releaseManifestUrl: '$base/missing/release/version.json',
              rawManifestUrl: '$base/missing/raw/version.json',
              apiLatestReleaseUrl: '$base/missing/api/latest',
            ),
            (
              repoUrl: '$base/private-fallback',
              releaseManifestUrl: '$base/private-fallback/releases/latest/download/version.json',
              rawManifestUrl: '$base/private-fallback/raw/version.json',
              apiLatestReleaseUrl: '$base/private-fallback/api/latest',
            ),
          ],
        );

        expect(fallbackInfo, isNotNull);
        expect(fallbackInfo!.latestVersion, '1.5.4');
        expect(fallbackInfo.hasUpdate, isTrue);
      } finally {
        await server.close(force: true);
      }
    });
  });
}
