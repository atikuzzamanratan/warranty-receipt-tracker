import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:warranty_keeper/core/files/attachment_store.dart';

class _FakePathProvider extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _FakePathProvider(this.root);

  final Directory root;

  @override
  Future<String?> getApplicationDocumentsPath() async => root.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late AttachmentStore store;
  late PathProviderPlatform previous;

  setUp(() async {
    previous = PathProviderPlatform.instance;
    tempRoot = await Directory.systemTemp.createTemp('wk_attach_');
    PathProviderPlatform.instance = _FakePathProvider(tempRoot);
    store = AttachmentStore();
  });

  tearDown(() async {
    PathProviderPlatform.instance = previous;
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('imports file into app-private relative path and resolves it', () async {
    final source = File(p.join(tempRoot.path, 'receipt.jpg'));
    await source.writeAsBytes(List<int>.filled(2048, 7));

    final stored = await store.importFile(
      sourcePath: source.path,
      productId: 'product-1',
      displayName: 'receipt.jpg',
      mimeType: 'image/jpeg',
    );

    expect(stored.relativePath, startsWith('attachments/product-1/'));
    expect(stored.fileSizeBytes, 2048);

    final resolved = await store.resolveFile(stored.relativePath);
    expect(await resolved.exists(), isTrue);
    expect(await resolved.length(), 2048);
  });

  test('rejects path traversal on resolve', () async {
    await expectLater(
      store.resolveFile('../secrets.txt'),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('deletes imported files', () async {
    final source = File(p.join(tempRoot.path, 'card.png'));
    await source.writeAsBytes(List<int>.filled(512, 1));
    final stored = await store.importFile(
      sourcePath: source.path,
      productId: 'product-2',
    );

    await store.deleteRelativePaths([stored.relativePath]);
    final resolved = await store.resolveFile(stored.relativePath);
    expect(await resolved.exists(), isFalse);
  });

  test('rejects empty source file', () async {
    final source = File(p.join(tempRoot.path, 'empty.jpg'));
    await source.create();
    await expectLater(
      store.importFile(sourcePath: source.path, productId: 'p'),
      throwsA(
        isA<AttachmentStoreException>().having(
          (e) => e.kind,
          'kind',
          AttachmentStoreErrorKind.invalid,
        ),
      ),
    );
  });
}
