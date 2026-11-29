import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semob_dashboard/features/auth/presentation/auth_controller.dart';
import 'package:semob_dashboard/router/app_router.dart';
import 'package:semob_dashboard/shared/widgets/user_avatar.dart';
import '../tool/preview_app.dart';

void main() {
  testWidgets('photo upload updates all avatars, restores and can be removed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final adapter = PreviewAdapter()..signedIn = true;
    final bytes = File('assets/images/semob_logo.png').readAsBytesSync();
    Widget app() => KeyedSubtree(
      key: UniqueKey(),
      child: createPreviewApp(
        adapter: adapter,
        photoPicker: () async => XFile.fromData(bytes, name: 'foto.png'),
      ),
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    var container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('profile_avatar_edit')));
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('profile_avatar_edit')));
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (container.read(authProvider).user!.avatarBytes == null &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
    expect(container.read(authProvider).user!.avatarBytes, isNotEmpty);
    expect(find.text('Sua foto foi atualizada.'), findsOneWidget);
    expect(find.text('Trocar foto'), findsOneWidget);
    expect(
      tester
          .widgetList<UserAvatar>(find.byType(UserAvatar))
          .every((avatar) => avatar.user.avatarBytes != null),
      isTrue,
    );

    // A fresh app/session reloads the image from the authenticated avatar API.
    await tester.pumpWidget(app());
    await tester.runAsync(
      () async => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pumpAndSettle();
    container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    expect(container.read(authProvider).user!.avatarBytes, isNotEmpty);
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('profile_photo_remove')));
    await tester.tap(find.byKey(const Key('profile_photo_remove')));
    await tester.pumpAndSettle();
    expect(adapter.avatarBytes, isNull);
    expect(container.read(authProvider).user!.avatarVersion, isNull);
    expect(
      tester
          .widgetList<UserAvatar>(find.byType(UserAvatar))
          .every((avatar) => avatar.user.avatarBytes == null),
      isTrue,
    );
    expect(find.text('Adicionar foto'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancel and oversized file keep the profile unchanged', (
    tester,
  ) async {
    XFile? selection;
    final adapter = PreviewAdapter()..signedIn = true;
    await tester.pumpWidget(
      createPreviewApp(adapter: adapter, photoPicker: () async => selection),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();
    final button = find.byKey(const Key('profile_photo'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(adapter.avatarBytes, isNull);
    selection = XFile.fromData(Uint8List(1536 * 1024 + 1), name: 'grande.png');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Escolha uma foto de até 1,5 MB.'), findsOneWidget);
    expect(adapter.avatarBytes, isNull);
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    final dio = Dio(
      BaseOptions(baseUrl: 'http://semob-preview.invalid/api/v1/'),
    )..httpClientAdapter = adapter;
    await tester.runAsync(
      () => expectLater(
        dio.put<dynamic>('auth/avatar', data: {'content': 'invalid'}),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            400,
          ),
        ),
      ),
    );
    expect(adapter.avatarBytes, isNull);
    dio.close();
    expect(tester.takeException(), isNull);
  });
}
