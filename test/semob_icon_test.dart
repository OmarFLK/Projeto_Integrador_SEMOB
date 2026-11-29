import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semob_dashboard/core/theme/app_theme.dart';
import 'package:semob_dashboard/shared/icons/semob_icon.dart';
import 'package:semob_dashboard/features/auth/presentation/auth_controller.dart';
import 'package:semob_dashboard/models/user.dart';
import '../tool/icons_preview.dart';
import '../tool/icons_dashboard_preview.dart';
import 'test_support.dart';

void main() {
  testWidgets(
    'icon review starts on dashboard without production authentication',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(createIconsDashboardPreview());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('login_identifier')), findsNothing);
      expect(find.textContaining('DEMONSTRAÇÃO LOCAL'), findsOneWidget);
      expect(find.text('Visão Geral'), findsWidgets);
      expect(find.byType(SemobIcon), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('custom domain icons keep labels, sizing and generic controls', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: Row(
              children: [
                SemobIcon(
                  Icons.directions_bus_outlined,
                  size: 32,
                  semanticLabel: 'Frota disponível',
                ),
                SemobIcon(Icons.search, size: 24, semanticLabel: 'Pesquisar'),
              ],
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Frota disponível'), findsOneWidget);
      expect(find.bySemanticsLabel('Pesquisar'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(tester.getSize(find.byType(SemobIcon).first), const Size(32, 32));
      expect(tester.takeException(), isNull);
    }
    semantics.dispose();
  });

  testWidgets('sample renders real comparison in both themes and icon sizes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1500, 1280);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final font in [
      ('NotoSans', 'backend/assets/fonts/NotoSans-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
    const boundaryKey = ValueKey('icons-preview');
    await tester.pumpWidget(
      const RepaintBoundary(key: boundaryKey, child: SemobIconCatalog()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('FOREST / ESCURO'), findsOneWidget);
    expect(find.text('SAGE / CLARO'), findsOneWidget);
    final destination = Platform.environment['SEMOB_ICON_CAPTURE'];
    if (destination != null) {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File(destination)..parent.createSync(recursive: true);
        file.writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
  });

  final workspaceCapture = Platform.environment['SEMOB_ICON_WORKSPACE_CAPTURE'];
  testWidgets('new icons render inside the actual authenticated workspace', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1050);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final font in [
      ('NotoSans', 'backend/assets/fonts/NotoSans-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
    final adapter = TestHttpAdapter()
      ..preferences.addAll({'theme': 'dark', 'sidebarPinned': true});
    const key = ValueKey('workspace-icons-preview');
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: testApp(adapter: adapter, authRepository: _RestoredReviewAuth()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SemobIcon), findsWidgets);
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/semob_logo.png'),
        tester.element(find.byType(MaterialApp)),
      );
    });
    await tester.pumpAndSettle();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(key),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File(workspaceCapture!)..parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }, skip: workspaceCapture == null);
}

class _RestoredReviewAuth implements AuthRepository {
  @override
  Future<AppUser?> restore() async => testUser();
  @override
  Future<AppUser> login(
    String identifier,
    String password,
    bool remember,
  ) async => testUser();
  @override
  Future<void> logout() async {}
}
