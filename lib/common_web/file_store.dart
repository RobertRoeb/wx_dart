// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-10
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

/// File stores: the local documents folder, the browser's own storage and
/// cloud services. All classes exist everywhere with the same API; those
/// that can't work on a platform report that they are not available:
/// * in a browser: WxBrowserFileStore, WxDropboxFileStore, WxOneDriveFileStore
/// * with dart:io (desktop, mobile): WxLocalFileStore
library;

export 'file_store_base.dart';
export 'file_store_stub.dart'
  if (dart.library.js_interop) 'file_store_web.dart'
  if (dart.library.io) 'file_store_io.dart';
