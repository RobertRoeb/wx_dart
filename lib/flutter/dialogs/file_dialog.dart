// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxFileDialog ----------------------

const int wxFD_OPEN = 0x0001;
const int wxFD_DEFAULT_STYLE = wxFD_OPEN;
const int wxFD_SAVE = 0x0002;
const int wxFD_OVERWRITE_PROMPT = 0x0004;
const int wxFD_NO_FOLLOW = 0x0008;
const int wxFD_FILE_MUST_EXIST = 0x0010;
const int wxFD_CHANGE_DIR = 0x0080;
const int wxFD_PREVIEW = 0x0100;
const int wxFD_MULTIPLE = 0x0200;
const int wxFD_SHOW_HIDDEN = 0x0400;

/// Standard dialog to open and save files. Uses the native dialogs in
/// both wxDart Native and wxDart Flutter to the extent possible and 
/// if it available also on iOS, Android and the Web. Not all flags are
/// supported everywhere.
///```dart
///  final dialog = WxFileDialog(this, "Open JPEG", defaultWildCard: '*.jpg;*.jpeg' );
///  dialog.showModal( (value, data) {
///    if (value == wxID_OK)
///    {
///      final msg = WxMessageDialog( this, "Pressed OK", caption: "wxDart" );
///      msg.setExtendedMessage( "File: $data" );
///      msg.showModal(null);
///    }
///  } );
///```
///
/// # Constants
/// | constant | value/meaning |
/// | -------- | -------- |
/// | wxFD_OPEN | 0x0001 |
/// | wxFD_DEFAULT_STYLE | wxFD_OPEN |
/// | wxFD_SAVE | 0x0002 |
/// | wxFD_OVERWRITE_PROMPT | 0x0004 |
/// | wxFD_NO_FOLLOW | 0x0008 |
/// | wxFD_FILE_MUST_EXIST | 0x0010 |
/// | wxFD_CHANGE_DIR | 0x0080 |
/// | wxFD_PREVIEW | 0x0100 |
/// | wxFD_MULTIPLE | 0x0200 |
/// | wxFD_SHOW_HIDDEN | 0x0400 |
///
/// # Reading and writing
/// [getStoreFile] returns the chosen file as a [WxFileStoreFile], which is
/// read and written in the same way in all ports (and like a file of
/// [WxFileStoreDialog]). Call it in the callback of [showModal]:
/// ```dart
/// final dialog = WxFileDialog( this, "Open", defaultWildCard: "Documents (*.docx)|*.docx" );
/// dialog.showModal( (ret, _) async {
///   if (ret != wxID_OK) return;
///   final WxFileStoreFile file = dialog.getStoreFile()!;
///   final data = await file.read();
///   ...
///   await file.write( changed );
/// } );
/// ```
///
/// # wxDart Flutter
/// The wildcard ("*.jpg;*.jpeg" or "JPEG files (*.jpg)|*.jpg|...") becomes
/// a list of extensions; of several filters only the first one is used.
/// On macOS the app needs the entitlement
/// `com.apple.security.files.user-selected.read-write` (or `read-only` for
/// opening only) in `macos/Runner/*.entitlements`, also when it is not
/// sandboxed; without it the dialog logs an error and reports wxID_CANCEL.
/// Compiled for the web, there are no paths ([getPath] is the file name)
/// and a file chosen for opening is read from memory; writing is not
/// supported there yet (the store throws an [UnsupportedError]).
class WxFileDialog extends WxDialog {
  WxFileDialog( WxWindow? parent, String message, { String defaultDir = '', String defaultFile = '', String defaultWildCard = '*.*', int style = wxFD_DEFAULT_STYLE, WxPoint pos = wxDefaultPosition, WxSize size = wxDefaultSize } )
    : super( parent, -1, message, pos: pos, size: size, style: style )
    {
      _defaultDir = defaultDir;
      _defaultFile = defaultFile;
      _wildcard = defaultWildCard;
    }

    late String _defaultDir;
    late String _defaultFile;
    late String _wildcard;

    // the result: paths, and the files when compiled for the web (no paths)
    List<String> _paths = [];
    List<PlatformFile> _picked = [];

    /// Returns the directory given in the constructor
    String getDirectory() {
      return _defaultDir;
    }

    /// Returns the wildcard given in the constructor
    String getWildcard() {
      return _wildcard;
    }

    /// Returns the full path of the chosen file (the first one with
    /// wxFD_MULTIPLE), or an empty string
    String getPath() {
      return _paths.isEmpty ? '' : _paths.first;
    }

    /// Returns the full paths of the chosen files (with wxFD_MULTIPLE)
    List<String> getPaths() {
      return List.of( _paths );
    }

    /// Returns the name of the chosen file without its directory
    String getFilename() {
      return _baseName( getPath() );
    }

    /// Returns the names of the chosen files without their directories
    List<String> getFilenames() {
      return _paths.map( _baseName ).toList();
    }

    static String _baseName( String path ) {
      final index = max( path.lastIndexOf( '/' ), path.lastIndexOf( '\\' ) );
      return path.substring( index + 1 );
    }

    /// Returns the chosen file as a [WxFileStoreFile] (see the class
    /// documentation), or null if none was chosen. Call it in the callback
    /// of [showModal].
    WxFileStoreFile? getStoreFile() {
      final files = getStoreFiles();
      return files.isEmpty ? null : files.first;
    }

    /// Returns the chosen files as [WxFileStoreFile]s (several with
    /// wxFD_MULTIPLE), see [getStoreFile]
    List<WxFileStoreFile> getStoreFiles() {
      if (wxIsWeb()) {
        if (_picked.isNotEmpty) {
          return _picked.map( (file) => WxFileStoreFile( _WxMemoryFileStore( file.bytes ), '/${file.name}' ) ).toList();
        }
        return _paths.map( (path) => WxFileStoreFile( _WxMemoryFileStore( null ), '/${_baseName( path )}' ) ).toList();
      }
      return _paths.map( WxLocalFileStore.fileOf ).toList();
    }

    // the extensions of the first filter of the wildcard, empty for all files
    List<String> _extensions() {
      final parts = _wildcard.split( '|' );
      final patterns = parts.length > 1 ? parts[1] : parts[0];
      final List<String> exts = [];
      for (final pattern in patterns.split( ';' )) {
        final p = pattern.trim();
        if (p.isEmpty || p == '*' || p == '*.*') continue;
        final index = p.lastIndexOf( '.' );
        exts.add( p.substring( index + 1 ) );
      }
      return exts;
    }

    @override
    void showModal( void Function( int, dynamic )? onReturn )
    {
      _isModal = true;
      if (hasFlag( wxFD_SAVE ))
      {
        _showModalSaveFileDialogAsync().then( (result)
        {
          if (result == null)
          {
            _paths = [];
            if (onReturn != null) {
              onReturn( wxID_CANCEL, null );
            }
          }
          else
          {
            _paths = [ result ];
            if (onReturn != null) {
              onReturn( wxID_OK, result );
            }
          }
        }, onError: (Object error) => _failed( error, onReturn ) );
      }
      else
      {
        _showModalOpenFileDialogAsync().then( (results)
        {
          if (results == null || results.files.isEmpty)
          {
            if (onReturn != null) {
              onReturn( wxID_CANCEL, null );
            }
            return;
          }
          // compiled for the web there are no paths, only names and bytes
          _picked = wxIsWeb() ? results.files : [];
          _paths = [ for (final file in results.files) wxIsWeb() ? file.name : file.path! ];
          if (!wxIsWeb() && hasFlag( wxFD_FILE_MUST_EXIST ) && _paths.any( (path) => !File( path ).existsSync() ))
          {
            _paths = [];
            if (onReturn != null) {
              onReturn( wxID_CANCEL, null );
            }
            return;
          }
          if (onReturn != null) {
            onReturn( wxID_OK, hasFlag( wxFD_MULTIPLE ) ? getPaths() : getPath() );
          }
        }, onError: (Object error) => _failed( error, onReturn ) );
      }
      _isModal = false;
      destroy();
    }

    // the file picker could not be shown, e.g. without the entitlement on
    // macOS: logged, and reported as cancelled
    void _failed( Object error, void Function( int, dynamic )? onReturn )
    {
      _paths = [];
      wxLogError( 'The file dialog could not be shown: $error' );
      if (onReturn != null) {
        onReturn( wxID_CANCEL, null );
      }
    }

    Future<String?> _showModalSaveFileDialogAsync()
    {
      final exts = _extensions();
      return FilePicker.platform.saveFile(
        initialDirectory: _defaultDir.isNotEmpty ? _defaultDir : null,
        fileName: _defaultFile,
        dialogTitle: _title,
        type: exts.isEmpty ? FileType.any : FileType.custom,
        allowedExtensions: exts.isEmpty ? null : exts,
        lockParentWindow: true,
      );
    }

    Future<FilePickerResult?> _showModalOpenFileDialogAsync()
    {
      final exts = _extensions();
      return FilePicker.platform.pickFiles(
        allowMultiple: hasFlag( wxFD_MULTIPLE ),
        initialDirectory: _defaultDir.isNotEmpty ? _defaultDir : null,
        type: exts.isEmpty ? FileType.any : FileType.custom,
        allowedExtensions: exts.isEmpty ? null : exts,
        dialogTitle: _title,
        lockParentWindow: true,
        withData: wxIsWeb(),
      );
    }
}

/// The store of a file chosen in a [WxFileDialog] in wxDart Flutter
/// compiled for the web: it holds the bytes read by the file picker.
/// Writing is not supported (yet).
class _WxMemoryFileStore extends WxFileStore {
  _WxMemoryFileStore( this._bytes );

  final Uint8List? _bytes;

  @override
  String getName() => 'Browser';

  @override
  bool isAvailable() => true;

  @override
  Future<List<WxFileStoreEntry>> list( String folder ) async => [];

  @override
  Future<Uint8List> read( String path ) async {
    final bytes = _bytes;
    if (bytes == null) throw UnsupportedError( 'a file chosen for saving cannot be read' );
    return bytes;
  }

  @override
  Future<void> write( String path, Uint8List data ) => throw UnsupportedError( 'saving is not supported in wxDart Flutter on the web yet' );

  @override
  Future<void> createFolder( String path ) => throw UnsupportedError( 'no folders here' );

  @override
  Future<void> delete( String path ) => throw UnsupportedError( 'cannot delete here' );
}
