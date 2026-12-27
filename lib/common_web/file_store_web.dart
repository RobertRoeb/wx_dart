// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-10
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

/// The browser implementation of the file stores, used by wxDart Web and
/// by wxDart Flutter when compiled for the web. Only depends on
/// dart:js_interop, so it works with dart2js and dart2wasm.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';
import 'dart:typed_data';

import 'file_store_base.dart';

// ----------------------------------------------------------- JS helpers

JSAny? _call( JSObject o, String method, [ List<JSAny?> args = const [] ] ) {
  return o.callMethodVarArgs( method.toJS, args );
}

Future<JSAny?> _await( JSAny? promise ) => (promise as JSPromise<JSAny?>).toDart;

JSObject _obj( Map<String, Object?> map ) => map.jsify() as JSObject;

JSObject? _prop( JSObject o, String name ) => o[name] as JSObject?;

bool _bool( JSObject o, String name ) => (o[name] as JSBoolean?)?.toDart ?? false;

String _str( JSObject o, String name ) => (o[name] as JSString?)?.toDart ?? '';

JSObject get _window => globalContext;

// ----------------------------------------------------------- WxBrowserFileStore

/// Files kept by the browser itself, in the Origin Private File System
/// (OPFS). Every web site (origin) gets its own, invisible to other sites
/// and to the user's file manager. Works without any account, also offline.
///
/// Limitations: the browser may delete the data when disk space gets low
/// (unless the user allowed persistent storage, which is requested on the
/// first write) and the user deletes it together with the site data.
///
/// Safari also deletes the data when the user has not clicked or typed on the
/// site during seven days on which Safari was used, unless "Prevent
/// cross-site tracking" is switched off or the site is installed as an app
/// (home screen or Dock). The same holds for all browsers on iPhone and
/// iPad. Don't rely on persistent storage to prevent this: tell the
/// user to keep a copy of important files elsewhere.
///
/// Writing needs FileSystemFileHandle.createWritable(), which is available
/// in current Chrome, Edge, Firefox and Safari.
///
/// On the first write the store calls `navigator.storage.persist()`, which
/// asks the browser not to delete the data of this site when disk space gets
/// low. Chrome and Safari decide on their own, Firefox may ask the user.
/// With [persist] false this is left out: for data that the application
/// writes on its own, such as backups, where a question would come as a
/// surprise. The files are stored in the same way in both cases.
class WxBrowserFileStore extends WxFileStore {
  WxBrowserFileStore( { String name = 'This browser', bool persist = true } ) : _name = name, _persist = persist;

  final String _name;
  final bool _persist;
  bool _persistRequested = false;

  @override
  String getName() => _name;

  @override
  bool isAvailable() {
    final nav = _prop( _window, 'navigator' );
    if (nav == null) return false;
    final storage = _prop( nav, 'storage' );
    return storage != null && storage.has( 'getDirectory' ) && _bool( _window, 'isSecureContext' );
  }

  Future<JSObject> _root() async {
    final storage = _prop( _prop( _window, 'navigator' )!, 'storage' )!;
    return await _await( _call( storage, 'getDirectory' ) ) as JSObject;
  }

  Future<JSObject> _dir( String path, { bool create = false } ) async {
    var dir = await _root();
    for (final part in wxFileStoreNormalise( path ).split( '/' ).where( (p) => p.isNotEmpty )) {
      dir = await _await( _call( dir, 'getDirectoryHandle', [ part.toJS, _obj( { 'create': create } ) ] ) ) as JSObject;
    }
    return dir;
  }

  Future<JSObject> _fileHandle( String path, { bool create = false } ) async {
    final dir = await _dir( wxFileStoreDirName( path ), create: create );
    return await _await( _call( dir, 'getFileHandle', [ wxFileStoreBaseName( path ).toJS, _obj( { 'create': create } ) ] ) ) as JSObject;
  }

  @override
  Future<List<WxFileStoreEntry>> list( String folder ) async {
    folder = wxFileStoreNormalise( folder );
    final dir = await _dir( folder );
    final iterator = _call( dir, 'values' ) as JSObject;
    final result = <WxFileStoreEntry>[];
    while (true) {
      final next = await _await( _call( iterator, 'next' ) ) as JSObject;
      if (_bool( next, 'done' )) break;
      final handle = next['value'] as JSObject;
      final name = _str( handle, 'name' );
      final path = wxFileStoreJoin( folder, name );
      if (_str( handle, 'kind' ) == 'directory') {
        result.add( WxFileStoreEntry( name: name, path: path, isFolder: true ) );
      } else {
        final file = await _await( _call( handle, 'getFile' ) ) as JSObject;
        result.add( WxFileStoreEntry( name: name, path: path,
          size: (file['size'] as JSNumber).toDartInt,
          modified: DateTime.fromMillisecondsSinceEpoch( (file['lastModified'] as JSNumber).toDartDouble.toInt() ) ) );
      }
    }
    return result;
  }

  @override
  Future<Uint8List> read( String path ) async {
    final handle = await _fileHandle( path );
    final file = await _await( _call( handle, 'getFile' ) ) as JSObject;
    final buffer = await _await( _call( file, 'arrayBuffer' ) ) as JSArrayBuffer;
    return buffer.toDart.asUint8List();
  }

  @override
  Future<void> write( String path, Uint8List data ) async {
    _requestPersistence();
    final handle = await _fileHandle( path, create: true );
    if (!handle.has( 'createWritable' )) {
      throw UnsupportedError( 'This browser cannot write files to its own storage' );
    }
    final stream = await _await( _call( handle, 'createWritable' ) ) as JSObject;
    await _await( _call( stream, 'write', [ data.toJS ] ) );
    await _await( _call( stream, 'close' ) );
  }

  @override
  Future<void> createFolder( String path ) async {
    _requestPersistence();
    await _dir( path, create: true );
  }

  @override
  Future<void> delete( String path ) async {
    final dir = await _dir( wxFileStoreDirName( path ) );
    await _await( _call( dir, 'removeEntry', [ wxFileStoreBaseName( path ).toJS, _obj( { 'recursive': true } ) ] ) );
  }

  // also false, not an error, when the folder of the file is missing (or is
  // a file)
  @override
  Future<bool> exists( String path ) async {
    try {
      return await super.exists( path );
    } catch (e) {
      final error = e.toString();
      if (error.contains( 'NotFoundError' ) || error.contains( 'TypeMismatchError' )) return false;
      rethrow;
    }
  }

  // asks the browser not to delete our data when disk space gets low.
  // Chrome decides on its own, Firefox may ask the user.
  void _requestPersistence() {
    if (!_persist || _persistRequested) return;
    _persistRequested = true;
    try {
      final storage = _prop( _prop( _window, 'navigator' )!, 'storage' )!;
      if (storage.has( 'persist' )) _call( storage, 'persist' );
    } catch (_) {}
  }
}

// ----------------------------------------------------------- fetch

class _Response {
  _Response( this.status, this.js );
  final int status;
  final JSObject js;
  bool get ok => status >= 200 && status < 300;
  Future<String> text() async => (await _await( _call( js, 'text' ) ) as JSString).toDart;
  Future<Uint8List> bytes() async => (await _await( _call( js, 'arrayBuffer' ) ) as JSArrayBuffer).toDart.asUint8List();
}

Future<_Response> _fetch( String url, { String method = 'POST', Map<String, String> headers = const {}, JSAny? body } ) async {
  final init = JSObject();
  init['method'] = method.toJS;
  init['headers'] = headers.jsify();
  if (body != null) init['body'] = body;
  final response = await _await( _window.callMethodVarArgs( 'fetch'.toJS, [ url.toJS, init ] ) ) as JSObject;
  return _Response( (response['status'] as JSNumber).toDartInt, response );
}

// ----------------------------------------------------------- OAuth

/// Sign-in with OAuth 2 and PKCE in a popup window, shared by the cloud
/// stores. The tokens are kept in localStorage, so the user stays signed
/// in after a reload; [logout] removes them.
abstract class _WxOAuthFileStore extends WxFileStore {
  _WxOAuthFileStore( this._clientId, String? redirectUri, this._name )
    : redirectUri = redirectUri ?? _defaultRedirect()
  {
    _loadTokens();
  }

  final String _clientId;

  /// The page the sign-in popup is sent back to. It has to be registered
  /// with the cloud service.
  final String redirectUri;
  final String _name;

  String? _accessToken;
  DateTime _expires = DateTime.fromMillisecondsSinceEpoch( 0 );
  String? _refreshToken;

  String get _authUrl;
  String get _tokenUrl;
  String get _storagePrefix;

  /// Additional parameters of the authorization request
  Map<String, String> get _authParams;

  /// Additional parameters of all token requests
  Map<String, String> get _tokenParams;

  static String _defaultRedirect() {
    final location = _prop( _window, 'location' )!;
    return '${_str( location, 'origin' )}${_str( location, 'pathname' )}';
  }

  String get _storageKey => '$_storagePrefix.$_clientId';

  @override
  String getName() => _name;

  @override
  bool isAvailable() => true;

  @override
  bool needsLogin() => _accessToken == null && _refreshToken == null;

  // ----------------------------------------------------------- tokens

  JSObject? get _localStorage {
    try { return _prop( _window, 'localStorage' ); } catch (_) { return null; }
  }

  void _loadTokens() {
    try {
      final stored = _localStorage == null ? null : _call( _localStorage!, 'getItem', [ _storageKey.toJS ] ) as JSString?;
      if (stored == null) return;
      final map = jsonDecode( stored.toDart ) as Map<String, dynamic>;
      _accessToken = map['access'] as String?;
      _refreshToken = map['refresh'] as String?;
      _expires = DateTime.fromMillisecondsSinceEpoch( (map['expires'] as num?)?.toInt() ?? 0 );
    } catch (_) {}
  }

  void _saveTokens() {
    final storage = _localStorage;
    if (storage == null) return;
    try {
      if (_accessToken == null && _refreshToken == null) {
        _call( storage, 'removeItem', [ _storageKey.toJS ] );
      } else {
        final json = jsonEncode( { 'access': _accessToken, 'refresh': _refreshToken, 'expires': _expires.millisecondsSinceEpoch } );
        _call( storage, 'setItem', [ _storageKey.toJS, json.toJS ] );
      }
    } catch (_) {}
  }

  void _takeTokens( Map<String, dynamic> json ) {
    _accessToken = json['access_token'] as String?;
    if (json['refresh_token'] != null) _refreshToken = json['refresh_token'] as String;
    final seconds = (json['expires_in'] as num?)?.toInt() ?? 3600;
    // renew a minute early
    _expires = DateTime.now().add( Duration( seconds: max( 0, seconds - 60 ) ) );
    _saveTokens();
  }

  static String _form( Map<String, String> params ) =>
    params.entries.map( (e) => '${e.key}=${Uri.encodeQueryComponent( e.value )}' ).join( '&' );

  Future<_Response> _tokenRequest( Map<String, String> params ) {
    return _fetch( _tokenUrl,
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: _form( { ...params, 'client_id': _clientId, ..._tokenParams } ).toJS );
  }

  Future<String> _token() async {
    if (_accessToken != null && DateTime.now().isBefore( _expires )) return _accessToken!;
    if (_refreshToken == null) {
      _accessToken = null;
      throw WxFileStoreAuthException( 'Please sign in to $_name' );
    }
    final r = await _tokenRequest( { 'grant_type': 'refresh_token', 'refresh_token': _refreshToken! } );
    if (!r.ok) {
      logout();
      throw WxFileStoreAuthException( 'Please sign in to $_name again' );
    }
    _takeTokens( jsonDecode( await r.text() ) as Map<String, dynamic> );
    return _accessToken!;
  }

  /// Forgets the access token after the service rejected it (401)
  Never _rejected() {
    _accessToken = null;
    _expires = DateTime.fromMillisecondsSinceEpoch( 0 );
    _saveTokens();
    throw WxFileStoreAuthException( 'Please sign in to $_name again' );
  }

  @override
  void logout() {
    _accessToken = null;
    _refreshToken = null;
    _saveTokens();
  }

  // ----------------------------------------------------------- sign-in

  static String _randomString( int length ) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final random = Random.secure();
    return String.fromCharCodes( List.generate( length, (_) => chars.codeUnitAt( random.nextInt( chars.length ) ) ) );
  }

  static Future<String> _challenge( String verifier ) async {
    final subtle = _prop( _prop( _window, 'crypto' )!, 'subtle' )!;
    final data = Uint8List.fromList( utf8.encode( verifier ) );
    final hash = await _await( _call( subtle, 'digest', [ 'SHA-256'.toJS, data.toJS ] ) ) as JSArrayBuffer;
    return base64Url.encode( hash.toDart.asUint8List() ).replaceAll( '=', '' );
  }

  @override
  void login( void Function( bool ok, String? error ) onDone ) {
    // the popup has to be opened right away, while the browser still
    // considers this a reaction to the user's click. Its address is set
    // once the PKCE challenge has been computed.
    final popup = _call( _window, 'open', [ ''.toJS, '${_storagePrefix}Login'.toJS, 'width=520,height=680'.toJS ] ) as JSObject?;
    if (popup == null) {
      onDone( false, 'The browser blocked the sign-in window' );
      return;
    }
    _login( popup ).then( (error) => onDone( error == null, error ) );
  }

  Future<String?> _login( JSObject popup ) async {
    final verifier = _randomString( 64 );
    final state = _randomString( 24 );
    final url = '$_authUrl?${_form( {
      'client_id': _clientId,
      'response_type': 'code',
      'code_challenge': await _challenge( verifier ),
      'code_challenge_method': 'S256',
      'state': state,
      'redirect_uri': redirectUri,
      ..._authParams,
    } )}';
    _prop( popup, 'location' )!['href'] = url.toJS;

    // wait until the service sends the popup back to our redirect URI.
    // Before that, reading its location throws (another origin).
    String? query;
    while (query == null) {
      await Future<void>.delayed( const Duration( milliseconds: 250 ) );
      if (_bool( popup, 'closed' )) return 'Sign-in was cancelled';
      try {
        final href = _str( _prop( popup, 'location' )!, 'href' );
        if (href.startsWith( redirectUri ) && href.contains( '?' )) query = href.substring( href.indexOf( '?' ) + 1 );
      } catch (_) {}
    }
    _call( popup, 'close' );

    final params = Uri.splitQueryString( query.split( '#' ).first );
    if (params['state'] != state) return 'Sign-in failed (wrong state)';
    if (params['error'] != null) return params['error_description'] ?? params['error'];
    final code = params['code'];
    if (code == null) return 'Sign-in failed';

    final r = await _tokenRequest( {
      'grant_type': 'authorization_code',
      'code': code,
      'code_verifier': verifier,
      'redirect_uri': redirectUri,
    } );
    if (!r.ok) return 'Sign-in failed (${r.status})';
    _takeTokens( jsonDecode( await r.text() ) as Map<String, dynamic> );
    return null;
  }
}

// ----------------------------------------------------------- WxDropboxFileStore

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
class WxDropboxFileStore extends _WxOAuthFileStore {
  WxDropboxFileStore( { required String appKey, String? redirectUri, String name = 'Dropbox' } )
    : super( appKey, redirectUri, name );

  /// The app key from the Dropbox App Console
  String get appKey => _clientId;

  static const _apiUrl = 'https://api.dropboxapi.com/2';
  static const _contentUrl = 'https://content.dropboxapi.com/2';

  @override
  String get _authUrl => 'https://www.dropbox.com/oauth2/authorize';
  @override
  String get _tokenUrl => 'https://api.dropboxapi.com/oauth2/token';
  @override
  String get _storagePrefix => 'wxDropbox';
  @override
  Map<String, String> get _authParams => const { 'token_access_type': 'offline' };
  @override
  Map<String, String> get _tokenParams => const {};

  // ----------------------------------------------------------- API

  // Dropbox uses "" for the root folder and "/a/b" otherwise
  static String _dbPath( String path ) {
    final p = wxFileStoreNormalise( path );
    return p == '/' ? '' : p;
  }

  Future<Map<String, dynamic>> _rpc( String endpoint, Map<String, Object?> args ) async {
    final r = await _fetch( '$_apiUrl/$endpoint',
      headers: { 'Authorization': 'Bearer ${await _token()}', 'Content-Type': 'application/json' },
      body: jsonEncode( args ).toJS );
    return _check( r, await r.text() );
  }

  Map<String, dynamic> _check( _Response r, String text ) {
    if (r.status == 401) _rejected();
    if (!r.ok) {
      String message = text;
      try { message = (jsonDecode( text ) as Map<String, dynamic>)['error_summary'] as String? ?? text; } catch (_) {}
      throw Exception( '$_name: $message' );
    }
    return text.isEmpty ? {} : jsonDecode( text ) as Map<String, dynamic>;
  }

  // the Dropbox-API-Arg header must be ASCII: escape everything else
  static String _headerJson( Map<String, Object?> args ) {
    final json = jsonEncode( args );
    final sb = StringBuffer();
    for (final c in json.codeUnits) {
      if (c < 0x7f) {
        sb.writeCharCode( c );
      } else {
        sb.write( '\\u${c.toRadixString( 16 ).padLeft( 4, '0' )}' );
      }
    }
    return sb.toString();
  }

  @override
  Future<List<WxFileStoreEntry>> list( String folder ) async {
    final result = <WxFileStoreEntry>[];
    var json = await _rpc( 'files/list_folder', { 'path': _dbPath( folder ), 'limit': 2000 } );
    while (true) {
      for (final e in json['entries'] as List) {
        final entry = e as Map<String, dynamic>;
        final tag = entry['.tag'];
        if (tag != 'file' && tag != 'folder') continue;
        final modified = entry['server_modified'] as String?;
        result.add( WxFileStoreEntry(
          name: entry['name'] as String,
          path: entry['path_display'] as String? ?? wxFileStoreJoin( folder, entry['name'] as String ),
          isFolder: tag == 'folder',
          size: (entry['size'] as num?)?.toInt() ?? 0,
          modified: modified == null ? null : DateTime.tryParse( modified )?.toLocal() ) );
      }
      if (json['has_more'] != true) break;
      json = await _rpc( 'files/list_folder/continue', { 'cursor': json['cursor'] } );
    }
    return result;
  }

  @override
  Future<Uint8List> read( String path ) async {
    final r = await _fetch( '$_contentUrl/files/download', headers: {
      'Authorization': 'Bearer ${await _token()}',
      'Dropbox-API-Arg': _headerJson( { 'path': _dbPath( path ) } ),
    } );
    if (!r.ok) _check( r, await r.text() );
    return r.bytes();
  }

  @override
  Future<void> write( String path, Uint8List data ) async {
    // a single upload call takes up to 150 MB, enough for documents
    final r = await _fetch( '$_contentUrl/files/upload', headers: {
      'Authorization': 'Bearer ${await _token()}',
      'Content-Type': 'application/octet-stream',
      'Dropbox-API-Arg': _headerJson( { 'path': _dbPath( path ), 'mode': 'overwrite', 'mute': true } ),
    }, body: data.toJS );
    _check( r, await r.text() );
  }

  @override
  Future<void> createFolder( String path ) async {
    try {
      await _rpc( 'files/create_folder_v2', { 'path': _dbPath( path ) } );
    } on WxFileStoreAuthException {
      rethrow;
    } catch (e) {
      // already there is fine
      if (!e.toString().contains( 'conflict' )) rethrow;
    }
  }

  @override
  Future<void> delete( String path ) async {
    await _rpc( 'files/delete_v2', { 'path': _dbPath( path ) } );
  }

  @override
  Future<bool> exists( String path ) async {
    try {
      await _rpc( 'files/get_metadata', { 'path': _dbPath( path ) } );
      return true;
    } on WxFileStoreAuthException {
      rethrow;
    } catch (e) {
      if (e.toString().contains( 'not_found' )) return false;
      rethrow;
    }
  }
}

// ----------------------------------------------------------- WxOneDriveFileStore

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
class WxOneDriveFileStore extends _WxOAuthFileStore {
  WxOneDriveFileStore( { required String clientId, String? redirectUri, String name = 'OneDrive', this.tenant = 'common' } )
    : super( clientId, redirectUri, name );

  /// The application (client) ID from Microsoft Entra
  String get clientId => _clientId;

  /// Which accounts may sign in: "common", "consumers", "organizations"
  /// or the ID of one organisation
  final String tenant;

  static const _scopes = 'Files.ReadWrite offline_access';
  static const _graphUrl = 'https://graph.microsoft.com/v1.0/me/drive';

  @override
  String get _authUrl => 'https://login.microsoftonline.com/$tenant/oauth2/v2.0/authorize';
  @override
  String get _tokenUrl => 'https://login.microsoftonline.com/$tenant/oauth2/v2.0/token';
  @override
  String get _storagePrefix => 'wxOneDrive';
  @override
  Map<String, String> get _authParams => const { 'scope': _scopes, 'response_mode': 'query', 'prompt': 'select_account' };
  @override
  Map<String, String> get _tokenParams => const { 'scope': _scopes };

  // ----------------------------------------------------------- API

  // Graph addresses an item by its path as "/root:/a/b.docx:"
  static String _item( String path ) {
    final p = wxFileStoreNormalise( path );
    if (p == '/') return '$_graphUrl/root';
    final encoded = p.split( '/' ).where( (s) => s.isNotEmpty ).map( Uri.encodeComponent ).join( '/' );
    return '$_graphUrl/root:/$encoded:';
  }

  Future<_Response> _graph( String url, { String method = 'GET', Map<String, String> headers = const {}, JSAny? body } ) async {
    final r = await _fetch( url, method: method,
      headers: { 'Authorization': 'Bearer ${await _token()}', ...headers }, body: body );
    if (r.status == 401) _rejected();
    return r;
  }

  Future<Map<String, dynamic>> _json( _Response r ) async {
    final text = await r.text();
    if (!r.ok) {
      String message = text;
      try {
        final error = (jsonDecode( text ) as Map<String, dynamic>)['error'] as Map<String, dynamic>;
        message = '${error['code']}: ${error['message']}';
      } catch (_) {}
      throw Exception( '$_name: $message' );
    }
    return text.isEmpty ? {} : jsonDecode( text ) as Map<String, dynamic>;
  }

  @override
  Future<List<WxFileStoreEntry>> list( String folder ) async {
    folder = wxFileStoreNormalise( folder );
    final base = folder == '/' ? '$_graphUrl/root/children' : '${_item( folder )}/children';
    String? url = '$base?\$top=999&\$select=name,size,folder,file,lastModifiedDateTime';
    final result = <WxFileStoreEntry>[];
    while (url != null) {
      final json = await _json( await _graph( url ) );
      for (final v in json['value'] as List) {
        final item = v as Map<String, dynamic>;
        final name = item['name'] as String;
        final modified = item['lastModifiedDateTime'] as String?;
        result.add( WxFileStoreEntry(
          name: name,
          path: wxFileStoreJoin( folder, name ),
          isFolder: item['folder'] != null,
          size: item['folder'] != null ? 0 : (item['size'] as num?)?.toInt() ?? 0,
          modified: modified == null ? null : DateTime.tryParse( modified )?.toLocal() ) );
      }
      url = json['@odata.nextLink'] as String?;
    }
    return result;
  }

  @override
  Future<Uint8List> read( String path ) async {
    // the download URL is pre-authenticated and short-lived; fetching it
    // directly avoids a redirect with the Authorization header
    final json = await _json( await _graph( '${_item( path )}?\$select=id,@microsoft.graph.downloadUrl' ) );
    final url = json['@microsoft.graph.downloadUrl'] as String?;
    if (url == null) throw Exception( '$_name: no download address for $path' );
    final r = await _fetch( url, method: 'GET' );
    if (!r.ok) throw Exception( '$_name: download failed (${r.status})' );
    return r.bytes();
  }

  @override
  Future<void> write( String path, Uint8List data ) async {
    // a simple upload takes up to 250 MB, enough for documents
    await _json( await _graph( '${_item( path )}/content', method: 'PUT',
      headers: { 'Content-Type': 'application/octet-stream' }, body: data.toJS ) );
  }

  @override
  Future<void> createFolder( String path ) async {
    path = wxFileStoreNormalise( path );
    if (path == '/') return;
    final parent = wxFileStoreDirName( path );
    if (parent != '/' && !await exists( parent )) await createFolder( parent );
    final url = parent == '/' ? '$_graphUrl/root/children' : '${_item( parent )}/children';
    final r = await _graph( url, method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: jsonEncode( { 'name': wxFileStoreBaseName( path ), 'folder': {}, '@microsoft.graph.conflictBehavior': 'fail' } ).toJS );
    // already there is fine
    if (r.status == 409) return;
    await _json( r );
  }

  @override
  Future<void> delete( String path ) async {
    final r = await _graph( _item( path ), method: 'DELETE' );
    if (r.status == 404) return;
    await _json( r );
  }

  @override
  Future<bool> exists( String path ) async {
    final r = await _graph( '${_item( path )}?\$select=id' );
    if (r.status == 404) return false;
    await _json( r );
    return true;
  }
}

// ----------------------------------------------------------- WxLocalFileStore

/// Only available outside of a browser, see the dart:io implementation
class WxLocalFileStore extends WxFileStore {
  WxLocalFileStore( { String? root, String name = 'Documents' } ) : _name = name, _root = root;
  final String _name;
  final String? _root;
  /// The folder of the local file system: there is none in a browser
  String getRoot() => _root ?? '';
  @override
  String getName() => _name;
  /// Only outside of a browser: throws an [UnsupportedError]
  static WxFileStoreFile fileOf( String path ) => throw UnsupportedError( 'local files are not available in a browser' );
  @override
  bool isAvailable() => false;
  @override
  Future<List<WxFileStoreEntry>> list( String folder ) => throw UnsupportedError( '$_name is not available in a browser' );
  @override
  Future<Uint8List> read( String path ) => throw UnsupportedError( '$_name is not available in a browser' );
  @override
  Future<void> write( String path, Uint8List data ) => throw UnsupportedError( '$_name is not available in a browser' );
  @override
  Future<void> createFolder( String path ) => throw UnsupportedError( '$_name is not available in a browser' );
  @override
  Future<void> delete( String path ) => throw UnsupportedError( '$_name is not available in a browser' );
}
