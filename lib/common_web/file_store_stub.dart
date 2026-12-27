// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-10
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

/// Used where neither dart:io nor a browser is available: all file stores
/// exist with the same API, but are not available ([WxFileStore.isAvailable]
/// returns false).
library;

import 'dart:typed_data';

import 'file_store_base.dart';

abstract class _UnavailableFileStore extends WxFileStore {
  @override
  bool isAvailable() => false;

  @override
  Future<List<WxFileStoreEntry>> list( String folder ) => throw UnsupportedError( '${getName()} is not available here' );

  @override
  Future<Uint8List> read( String path ) => throw UnsupportedError( '${getName()} is not available here' );

  @override
  Future<void> write( String path, Uint8List data ) => throw UnsupportedError( '${getName()} is not available here' );

  @override
  Future<void> createFolder( String path ) => throw UnsupportedError( '${getName()} is not available here' );

  @override
  Future<void> delete( String path ) => throw UnsupportedError( '${getName()} is not available here' );
}

/// Only available in a browser, see the web implementation
class WxBrowserFileStore extends _UnavailableFileStore {
  WxBrowserFileStore( { String name = 'This browser', bool persist = true } ) : _name = name;
  final String _name;
  @override
  String getName() => _name;
}

/// Lets the user open and save files in their Dropbox.
///
/// Works in a browser (wxDart Web, and wxDart Flutter compiled for the
/// web). Elsewhere [isAvailable] returns false and [WxFileStoreDialog]
/// simply leaves it out, so the same code runs on all platforms.
///
/// ## Setting it up (once)
///
/// 1. Sign in at https://www.dropbox.com/developers/apps and click
///    "Create app".
/// 2. Choose "Scoped access" and the kind of access: "App folder" (your
///    app only sees its own folder "Apps/<app name>") or "Full Dropbox".
///    Enter a name and create the app.
/// 3. On the "Permissions" tab, tick `files.metadata.read`,
///    `files.content.read` and `files.content.write`, then "Submit".
/// 4. On the "Settings" tab, under "OAuth 2":
///    * add your redirect URIs, e.g. `https://example.com/myapp/auth.html`
///      and, for testing, `http://localhost:8080/auth.html`. They must
///      match exactly, including the port.
///    * leave "Allow public clients (Implicit Grant & PKCE)" allowed.
///    * copy the "App key". Never use the "App secret" in a web app.
/// 5. Add an empty page `auth.html` next to your `index.html` (in the
///    `web/` folder of a Flutter project). The sign-in popup returns there:
///    ```html
///    <!DOCTYPE html><html><body></body></html>
///    ```
///
/// ## Using it
///
/// Register the store once at start-up, e.g. in `WxApp.onInit()`:
/// ```dart
/// WxFileStore.register( WxDropboxFileStore(
///     appKey: 'abc123xyz',
///     redirectUri: '${Uri.base.origin}/auth.html' ) );
/// ```
/// (If your app runs in a sub folder, include it in the redirect URI.)
///
/// From then on [WxFileStoreDialog] offers "Dropbox" in its list of
/// places. The first time, it shows a button "Sign in to Dropbox", which
/// opens Dropbox's sign-in page in a popup. The user stays signed in,
/// also after a reload, until [logout] is called.
/// ```dart
/// WxFileStoreDialog( this, "Open", wildcard: "*.docx" ).showModal( (ret, file) async {
///   if (ret != wxID_OK) return;
///   final data = await (file as WxFileStoreFile).read();
///   ...
/// } );
/// ```
///
/// ## Good to know
/// * A new Dropbox app is in "development" status, which limits the number
///   of users. Apply for production in the App Console before a release.
/// * Browsers only allow the sign-in popup as a direct reaction to a click;
///   the button in the dialog takes care of that. If you call [login]
///   yourself, do it from a click handler.
/// * The tokens are kept in the browser's localStorage.
class WxDropboxFileStore extends _UnavailableFileStore {
  WxDropboxFileStore( { required this.appKey, String? redirectUri, String name = 'Dropbox' } )
    : _name = name, redirectUri = redirectUri ?? '';
  final String appKey;
  final String redirectUri;
  final String _name;
  @override
  String getName() => _name;
}

/// Not available here, see the dart:io implementation
class WxLocalFileStore extends _UnavailableFileStore {
  WxLocalFileStore( { String? root, String name = 'Documents' } ) : _name = name, _root = root;
  final String _name;
  final String? _root;
  /// The folder of the local file system: there is none here
  String getRoot() => _root ?? '';
  @override
  String getName() => _name;
  /// Only outside of a browser: throws an [UnsupportedError]
  static WxFileStoreFile fileOf( String path ) => throw UnsupportedError( 'local files are not available in a browser' );
}

/// Lets the user open and save files in their OneDrive, with a private
/// Microsoft account or a work or school account.
///
/// Works in a browser (wxDart Web, and wxDart Flutter compiled for the
/// web). Elsewhere [isAvailable] returns false and [WxFileStoreDialog]
/// simply leaves it out, so the same code runs on all platforms.
///
/// ## Setting it up (once)
///
/// 1. Sign in at https://entra.microsoft.com with an account that may
///    register apps (e.g. a free Azure account) and open "App
///    registrations" → "New registration".
/// 2. Enter a name and choose who may sign in. "Accounts in any
///    organizational directory and personal Microsoft accounts" fits the
///    default [tenant] "common".
/// 3. Under "Redirect URI" choose the platform "Single-page application
///    (SPA)" and enter e.g. `https://example.com/myapp/auth.html`. Add
///    `http://localhost:8080/auth.html` for testing later under
///    "Authentication". They must match exactly, including the port.
///    It has to be "Single-page application", not "Web".
/// 4. Copy the "Application (client) ID" from the overview page.
/// 5. Under "API permissions" → "Add a permission" → "Microsoft Graph" →
///    "Delegated permissions", add `Files.ReadWrite` and `offline_access`.
/// 6. Add an empty page `auth.html` next to your `index.html` (in the
///    `web/` folder of a Flutter project). The sign-in popup returns there:
///    ```html
///    <!DOCTYPE html><html><body></body></html>
///    ```
///
/// ## Using it
///
/// Register the store once at start-up, e.g. in `WxApp.onInit()`:
/// ```dart
/// WxFileStore.register( WxOneDriveFileStore(
///     clientId: '11111111-2222-3333-4444-555555555555',
///     redirectUri: '${Uri.base.origin}/auth.html' ) );
/// ```
/// (If your app runs in a sub folder, include it in the redirect URI.)
///
/// From then on [WxFileStoreDialog] offers "OneDrive" in its list of
/// places. The first time, it shows a button "Sign in to OneDrive", which
/// opens Microsoft's sign-in page in a popup.
/// ```dart
/// WxFileStoreDialog( this, "Open", wildcard: "*.docx" ).showModal( (ret, file) async {
///   if (ret != wxID_OK) return;
///   final data = await (file as WxFileStoreFile).read();
///   ...
/// } );
/// ```
///
/// ## Good to know
/// * Microsoft limits the sign-in of browser apps to 24 hours. After that
///   the dialog shows the sign-in button again; usually one click in the
///   popup is enough, since the user is still signed in at Microsoft.
/// * [tenant] limits who may sign in: "common" (everybody), "consumers"
///   (private accounts only), "organizations" (work and school accounts
///   only) or the ID of one organisation. It must fit the choice in step 2.
/// * `Files.ReadWrite` gives access to all files of the user, as the
///   consent page shown at the first sign-in tells them.
/// * Browsers only allow the sign-in popup as a direct reaction to a click;
///   the button in the dialog takes care of that. If you call [login]
///   yourself, do it from a click handler.
/// * The tokens are kept in the browser's localStorage.
class WxOneDriveFileStore extends _UnavailableFileStore {
  WxOneDriveFileStore( { required this.clientId, String? redirectUri, String name = 'OneDrive', this.tenant = 'common' } )
    : _name = name, redirectUri = redirectUri ?? '';
  final String clientId;
  final String redirectUri;
  final String tenant;
  final String _name;
  @override
  String getName() => _name;
}
