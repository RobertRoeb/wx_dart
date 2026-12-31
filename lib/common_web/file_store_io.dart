// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-12
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

/// The dart:io implementation of the file stores, used by wxDart Native and
/// by wxDart Flutter on desktop and mobile. The browser and cloud stores
/// exist with the same API, but are not available here (yet).
library;

import 'dart:io';
import 'dart:typed_data';

import 'file_store_base.dart';

// ----------------------------------------------------------- WxLocalFileStore

/// Files in a folder of the local file system, by default the user's
/// documents folder. WxFileStoreDialog passes the folder from
/// WxStandardPaths.getDocumentsDir(), which is the app's own documents
/// folder on iOS and Android.
///
/// Paths in the store are relative to [getRoot]; nothing outside of it can
/// be reached.
class WxLocalFileStore extends WxFileStore {
  WxLocalFileStore( { String? root, String name = 'Documents' } )
    : _name = name,
      _root = root ?? _defaultRoot();

  final String _name;
  final String _root;

  static String _defaultRoot() {
    final env = Platform.environment;
    final home = Platform.isWindows ? env['USERPROFILE'] : env['HOME'];
    if (home == null || home.isEmpty) return Directory.current.path;
    final documents = Directory( '$home${Platform.pathSeparator}Documents' );
    return documents.existsSync() ? documents.path : home;
  }

  /// The folder of the local file system which is "/" in this store
  String getRoot() => _root;

  /// A [WxFileStoreFile] for the file at [path] in the local file system,
  /// e.g. one chosen in a WxFileDialog. Its store is the folder of the file
  /// (also its name), its path the file name. The file need not exist yet.
  /// Throws an [UnsupportedError] in a browser.
  static WxFileStoreFile fileOf( String path ) {
    final file = File( path ).absolute;
    final folder = file.parent.path;
    var name = file.path.substring( folder.length );
    while (name.startsWith( Platform.pathSeparator ) || name.startsWith( '/' )) {
      name = name.substring( 1 );
    }
    return WxFileStoreFile( WxLocalFileStore( root: folder, name: folder ), '/$name' );
  }

  @override
  String getName() => _name;

  @override
  bool isAvailable() => Directory( _root ).existsSync();

  // the path in the file system; ".." can't leave the root
  String _local( String path ) {
    final parts = wxFileStoreNormalise( path ).split( '/' ).where( (p) => p.isNotEmpty ).toList();
    if (parts.contains( '..' )) throw ArgumentError( 'Invalid path: $path' );
    if (parts.isEmpty) return _root;
    return [ _root, ...parts ].join( Platform.pathSeparator );
  }

  @override
  Future<List<WxFileStoreEntry>> list( String folder ) async {
    folder = wxFileStoreNormalise( folder );
    final result = <WxFileStoreEntry>[];
    await for (final entity in Directory( _local( folder ) ).list( followLinks: true )) {
      final name = entity.uri.pathSegments.lastWhere( (s) => s.isNotEmpty, orElse: () => '' );
      // hidden files, as file managers do
      if (name.isEmpty || name.startsWith( '.' )) continue;
      final stat = await entity.stat();
      final isFolder = stat.type == FileSystemEntityType.directory;
      if (!isFolder && stat.type != FileSystemEntityType.file) continue;
      result.add( WxFileStoreEntry(
        name: name,
        path: wxFileStoreJoin( folder, name ),
        isFolder: isFolder,
        size: isFolder ? 0 : stat.size,
        modified: stat.modified ) );
    }
    return result;
  }

  @override
  Future<Uint8List> read( String path ) => File( _local( path ) ).readAsBytes();

  @override
  Future<void> write( String path, Uint8List data ) async {
    // write to a temporary file first, so that a failure doesn't destroy
    // the existing file
    final target = File( _local( path ) );
    await target.parent.create( recursive: true );
    final name = target.path.substring( target.parent.path.length ).replaceAll( RegExp( r'^[/\\]+' ), '' );
    // Dropbox and OneDrive leave files with such a name alone. They read other
    // new files at once, and Windows then refuses to rename them.
    final temp = File( [ target.parent.path, '~$name.wx.tmp' ].join( Platform.pathSeparator ) );
    var keep = false;
    try {
      await temp.writeAsBytes( data, flush: true );
      if (await _rename( temp, target )) return;
      // Somebody has one of the files open, but may let others write
      final file = await target.open( mode: FileMode.append );
      // from here on the temporary file is the only whole one
      keep = true;
      try {
        await file.setPosition( 0 );
        await file.writeFrom( data );
        await file.truncate( data.length );
        await file.flush();
      } finally {
        await file.close();
      }
      keep = false;
    } finally {
      if (!keep) {
        try {
          if (await temp.exists()) await temp.delete();
        } on FileSystemException {
          // still open elsewhere: it stays
        }
      }
    }
  }

  // Gives [temp] the place of [target]. Tries it for a while on Windows, where
  // virus scanners and the like may have one of them open; false if they
  // do not let go.
  static Future<bool> _rename( File temp, File target ) async {
    if (!Platform.isWindows) {
      await temp.rename( target.path );
      return true;
    }
    for (var wait = 25; ; wait *= 2) {
      try {
        await temp.rename( target.path );
        return true;
      } on FileSystemException catch (e) {
        // access denied, sharing violation, lock violation
        if (!const [ 5, 32, 33 ].contains( e.osError?.errorCode )) rethrow;
        if (wait > 800) return false;
        await Future<void>.delayed( Duration( milliseconds: wait ) );
      }
    }
  }

  @override
  Future<void> createFolder( String path ) async {
    await Directory( _local( path ) ).create( recursive: true );
  }

  @override
  Future<void> delete( String path ) async {
    final local = _local( path );
    if (local == _root) throw ArgumentError( 'The root folder cannot be deleted' );
    final type = await FileSystemEntity.type( local );
    if (type == FileSystemEntityType.directory) {
      await Directory( local ).delete( recursive: true );
    } else if (type != FileSystemEntityType.notFound) {
      await File( local ).delete();
    }
  }

  @override
  Future<bool> exists( String path ) async =>
    await FileSystemEntity.type( _local( path ) ) != FileSystemEntityType.notFound;
}

// ----------------------------------------------------------- unavailable here

abstract class _UnavailableFileStore extends WxFileStore {
  @override
  bool isAvailable() => false;

  Never _unavailable() => throw UnsupportedError( '${getName()} is only available in a browser' );

  @override
  Future<List<WxFileStoreEntry>> list( String folder ) => _unavailable();
  @override
  Future<Uint8List> read( String path ) => _unavailable();
  @override
  Future<void> write( String path, Uint8List data ) => _unavailable();
  @override
  Future<void> createFolder( String path ) => _unavailable();
  @override
  Future<void> delete( String path ) => _unavailable();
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
