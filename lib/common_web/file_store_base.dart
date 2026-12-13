// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-10
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

/// Places where a web app can open and save files: the browser's own
/// storage (OPFS) and cloud services like Dropbox. Used by
/// WxFileStoreDialog. This library has no dependency on the rest of
/// wxDart, so that it can be shared between wxDart Web and wxDart Flutter.
library;

import 'dart:convert';
import 'dart:typed_data';

/// A file or folder in a [WxFileStore], as returned by [WxFileStore.list]
class WxFileStoreEntry {
  const WxFileStoreEntry( { required this.name, required this.path, this.isFolder = false, this.size = 0, this.modified } );

  /// The name without the folder
  final String name;

  /// The full path within the store, always starting with "/"
  final String path;

  final bool isFolder;

  /// Size in bytes, 0 for folders
  final int size;

  /// Time of the last change, if the store knows it
  final DateTime? modified;
}

/// Thrown when a [WxFileStore] needs the user to sign in (again)
class WxFileStoreAuthException implements Exception {
  WxFileStoreAuthException( this.message );
  final String message;
  @override
  String toString() => message;
}

/// Base class of all places where files can be opened and saved by
/// [WxFileStoreDialog], e.g. [WxBrowserFileStore] and [WxDropboxFileStore].
///
/// Paths always use "/" and start with "/", the root folder is "/".
///
/// Stores that need an account (cloud services) are added once at start-up
/// with [register]:
///
/// ```dart
/// WxFileStore.register( WxDropboxFileStore( appKey: 'abc123' ) );
/// ```
abstract class WxFileStore {

  static final List<WxFileStore> _registered = [];

  /// Adds [store] to the stores offered by [WxFileStoreDialog]
  static void register( WxFileStore store ) {
    if (!_registered.contains( store )) _registered.add( store );
  }

  /// Returns the stores added with [register]
  static List<WxFileStore> getRegistered() => List.unmodifiable( _registered );

  /// The name shown to the user, e.g. "Dropbox"
  String getName();

  /// Returns false if the store cannot work in this environment, e.g.
  /// everywhere but in a browser
  bool isAvailable();

  /// Returns true if the user has to sign in before the store can be used
  bool needsLogin() => false;

  /// Signs the user in. Must be called directly from a user action (e.g.
  /// a button click), since it may open a popup window. [onDone] gets
  /// called with true on success or with false and an error message.
  void login( void Function( bool ok, String? error ) onDone ) {
    onDone( true, null );
  }

  /// Signs the user out and forgets any stored token
  void logout() {}

  /// Lists the files and folders in [folder]
  Future<List<WxFileStoreEntry>> list( String folder );

  /// Reads the file at [path]
  Future<Uint8List> read( String path );

  /// Writes [data] to [path], replacing an existing file
  Future<void> write( String path, Uint8List data );

  /// Creates the folder [path], including missing parents
  Future<void> createFolder( String path );

  /// Deletes the file or folder at [path]
  Future<void> delete( String path );

  /// Returns true if there is a file or folder at [path]
  Future<bool> exists( String path ) async {
    final name = wxFileStoreBaseName( path );
    final entries = await list( wxFileStoreDirName( path ) );
    return entries.any( (e) => e.name == name );
  }
}

/// A file in a [WxFileStore], e.g. the one chosen in a [WxFileStoreDialog].
/// It need not exist yet if it was chosen for saving.
class WxFileStoreFile {
  const WxFileStoreFile( this.store, this.path );

  final WxFileStore store;

  /// The full path within [store]
  final String path;

  /// The file name without the folder
  String get name => wxFileStoreBaseName( path );

  Future<Uint8List> read() => store.read( path );

  /// Reads the file as UTF-8 text
  Future<String> readAsString() async => utf8.decode( await store.read( path ), allowMalformed: true );

  Future<void> write( Uint8List data ) => store.write( path, data );

  /// Writes [text] encoded as UTF-8
  Future<void> writeAsString( String text ) => store.write( path, Uint8List.fromList( utf8.encode( text ) ) );

  @override
  String toString() => '${store.getName()}:$path';
}

/// Normalises [path]: "/" separators, leading "/", no trailing "/"
String wxFileStoreNormalise( String path ) {
  final parts = path.split( '/' ).where( (p) => p.isNotEmpty && p != '.' ).toList();
  return '/${parts.join( '/' )}';
}

/// "/a/b/c.txt" -> "/a/b"
String wxFileStoreDirName( String path ) {
  final p = wxFileStoreNormalise( path );
  final i = p.lastIndexOf( '/' );
  return i <= 0 ? '/' : p.substring( 0, i );
}

/// "/a/b/c.txt" -> "c.txt"
String wxFileStoreBaseName( String path ) {
  final p = wxFileStoreNormalise( path );
  return p.substring( p.lastIndexOf( '/' ) + 1 );
}

/// Joins a folder and a name: ("/a", "b.txt") -> "/a/b.txt"
String wxFileStoreJoin( String folder, String name ) => wxFileStoreNormalise( '$folder/$name' );
