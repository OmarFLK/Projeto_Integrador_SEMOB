import 'package:flutter/material.dart';
import 'preview_app.dart';

/// Explicit review entry point. Production lib/main.dart never imports this.
/// Every API call is handled in memory by the existing PreviewAdapter.
void main() => runApp(createIconsDashboardPreview());

Widget createIconsDashboardPreview() {
  final adapter = PreviewAdapter()
    ..signedIn = true
    ..preferences['sidebarPinned'] = true;
  return createPreviewApp(adapter: adapter);
}
