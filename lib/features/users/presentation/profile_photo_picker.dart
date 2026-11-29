import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Native/web file selection, replaceable without opening an OS dialog in tests.
final profilePhotoPickerProvider = Provider<Future<XFile?> Function()>(
  (ref) =>
      () => openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Fotos PNG ou JPG',
            extensions: ['png', 'jpg', 'jpeg'],
            mimeTypes: ['image/png', 'image/jpeg'],
            uniformTypeIdentifiers: ['public.png', 'public.jpeg'],
          ),
        ],
      ),
);
