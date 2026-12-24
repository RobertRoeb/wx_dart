// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-10
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- wxFileStoreDialog ----------------------

const int _idFsStore = 6301;
const int _idFsUp = 6302;
const int _idFsNewFolder = 6303;
const int _idFsList = 6304;
const int _idFsLogin = 6305;
const int _idFsName = 6306;

/// A file dialog that opens and saves files in a [WxFileStore]: the
/// documents folder ([WxLocalFileStore], not in a browser), the browser's
/// own storage ([WxBrowserFileStore]) and cloud services such as Dropbox
/// ([WxDropboxFileStore]) and OneDrive ([WxOneDriveFileStore]).
///
/// The result is a [WxFileStoreFile], returned by [getFile] and passed as
/// the second parameter of the [showModal] callback. Its contents are read
/// and written asynchronously.
///
/// ```dart
/// WxFileStore.register( WxDropboxFileStore( appKey: 'abc123' ) );
/// ...
/// final dialog = WxFileStoreDialog( this, "Open document", wildcard: "*.docx" );
/// dialog.showModal( (ret, file) async {
///   if (ret != wxID_OK) return;
///   final data = await (file as WxFileStoreFile).read();
///   ...
/// } );
/// ```
///
/// [style] is wxFD_OPEN (default) or wxFD_SAVE, the latter optionally
/// with wxFD_OVERWRITE_PROMPT. [stores] defaults to the documents folder
/// and the browser storage, followed by all stores added with
/// [WxFileStore.register]. Stores that are not available on the platform
/// are left out.
///
/// Only the first filter of [wildcard] is used, e.g. "*.docx;*.doc" or
/// "Word documents (*.docx)|*.docx".
class WxFileStoreDialog extends WxDialog {
  WxFileStoreDialog( WxWindow? parent, String message, {
      List<WxFileStore>? stores, String defaultFile = '', String wildcard = '*.*',
      int style = wxFD_OPEN, WxPoint pos = wxDefaultPosition, WxSize size = const WxSize( 600, 460 ) } )
    : _fdStyle = style,
      super( parent, -1, message, pos: pos, size: size, style: wxDEFAULT_DIALOG_STYLE | wxRESIZE_BORDER | wxDIALOG_TOUCH_FULLSCREEN )
  {
    _stores = (stores ?? [
        WxLocalFileStore( root: _documentsDir() ),
        WxBrowserFileStore(),
        ...WxFileStore.getRegistered() ])
      .where( (s) => s.isAvailable() ).toList();
    _patterns = _parseWildcard( wildcard );

    final top = WxBoxSizer( wxVERTICAL );

    final row = WxBoxSizer( wxHORIZONTAL );
    _choice = WxChoice( this, _idFsStore, choices: [ for (final s in _stores) s.getName() ] );
    row.add( _choice, proportion: 1, flag: wxALIGN_CENTER_VERTICAL | wxRIGHT, border: 6 );
    _up = WxBitmapButton( this, _idFsUp, WxBitmapBundle.fromMaterialIcon( WxMaterialIcon.arrow_upward, const WxSize( 20, 20 ) ) );
    _up.setToolTip( 'Up' );
    row.add( _up, flag: wxALIGN_CENTER_VERTICAL | wxRIGHT, border: 4 );
    _newFolder = WxBitmapButton( this, _idFsNewFolder, WxBitmapBundle.fromMaterialIcon( WxMaterialIcon.create_new_folder, const WxSize( 20, 20 ) ) );
    _newFolder.setToolTip( 'New folder' );
    row.add( _newFolder, flag: wxALIGN_CENTER_VERTICAL );
    top.addSizer( row, flag: wxEXPAND | wxLEFT | wxRIGHT | wxTOP, border: 8 );

    _pathText = WxStaticText( this, -1, '/' );
    top.add( _pathText, flag: wxEXPAND | wxLEFT | wxRIGHT | wxTOP, border: 8 );

    // in touch mode no horizontal scrolling (wxVSCROLL alone) and only the
    // name and the size, the name as wide as the screen allows
    _touch = wxTheApp.isTouch();
    _list = WxDataViewListCtrl( this, _idFsList, style: wxDV_ROW_LINES | (_touch ? wxVSCROLL : 0) );
    _list.appendIconTextColumn( 'Name', width: _touch ? 200 : 280 );
    _list.appendTextColumn( 'Size', mode: wxDATAVIEW_CELL_INERT, width: _kSizeColumnWidth, align: wxALIGN_RIGHT );
    if (!_touch) {
    _list.appendTextColumn( 'Modified', mode: wxDATAVIEW_CELL_INERT, width: 140 );
    } else {
      _list.bindSizeEvent( (event) {
        final width = _list.getClientSize().x - _kSizeColumnWidth;
        final column = _list.getColumn( 0 );
        if (column != null && width > 60 && column.getWidth() != width) column.setWidth( width );
        event.skip();
      } );
    }
    top.add( _list, proportion: 1, flag: wxEXPAND | wxALL, border: 8 );

    // shown instead of the list while the user is not signed in
    _loginPanel = WxPanel( this, -1 );
    final loginSizer = WxBoxSizer( wxVERTICAL );
    loginSizer.addStretchSpacer();
    _login = WxButton( _loginPanel, _idFsLogin, 'Sign in' );
    loginSizer.add( _login, flag: wxALIGN_CENTER | wxALL, border: 10 );
    loginSizer.addStretchSpacer();
    _loginPanel.setSizer( loginSizer );
    _loginPanel.hide();
    top.add( _loginPanel, proportion: 1, flag: wxEXPAND | wxALL, border: 8 );

    _status = WxStaticText( this, -1, '' );
    top.add( _status, flag: wxEXPAND | wxLEFT | wxRIGHT, border: 8 );

    if ((_fdStyle & wxFD_SAVE) != 0) {
      final nameRow = WxBoxSizer( wxHORIZONTAL );
      nameRow.add( WxStaticText( this, -1, 'Name:' ), flag: wxALIGN_CENTER_VERTICAL | wxRIGHT, border: 6 );
      _name = WxTextCtrl( this, _idFsName, value: defaultFile, style: wxTE_PROCESS_ENTER );
      nameRow.add( _name!, proportion: 1, flag: wxALIGN_CENTER_VERTICAL );
      top.addSizer( nameRow, flag: wxEXPAND | wxLEFT | wxRIGHT | wxTOP, border: 8 );
      bindTextEnterEvent( (_) => _onOk(), _idFsName );
    }

    top.addSizer( createStdDialogButtonSizer( wxOK | wxCANCEL ), flag: wxEXPAND | wxALL, border: 8 );
    setSizer( top );

    bindChoiceEvent( (_) => _selectStore( _choice.getSelection() ), _idFsStore );
    bindButtonEvent( (_) => _goUp(), _idFsUp );
    bindButtonEvent( (_) => _askNewFolder(), _idFsNewFolder );
    bindButtonEvent( (_) => _doLogin(), _idFsLogin );
    bindButtonEvent( (_) => _onOk(), wxID_OK );
    bindDataViewItemActivatedEvent( (event) => _onActivated( _list.itemToRow( event.getItem() ) ), _idFsList );
    bindDataViewSelectionChangedEvent( (_) => _onSelected( _list.getSelectedRow() ), _idFsList );

    if (_stores.isEmpty) {
      _setStatus( 'No file storage is available here' );
      return;
    }
    var first = _stores.indexWhere( (s) => s.getName() == _lastStore );
    if (first < 0) first = 0;
    _choice.setSelection( first );
    _selectStore( first );
  }

  final int _fdStyle;
  late final bool _touch;
  static const int _kSizeColumnWidth = 80;
  late final List<WxFileStore> _stores;
  late final List<String> _patterns;
  late final WxChoice _choice;
  late final WxBitmapButton _up;
  late final WxBitmapButton _newFolder;
  late final WxStaticText _pathText;
  late final WxDataViewListCtrl _list;
  late final WxPanel _loginPanel;
  late final WxButton _login;
  late final WxStaticText _status;
  WxTextCtrl? _name;

  WxFileStore? _store;
  String _folder = '/';
  List<WxFileStoreEntry> _entries = [];
  WxFileStoreFile? _result;
  int _loadCount = 0;   // to ignore results of an outdated list()

  // the store and folder used last time, per app run
  static String? _lastStore;
  static final Map<String, String> _lastFolders = {};

  /// Returns the chosen file after the dialog was closed with wxID_OK
  WxFileStoreFile? getFile() => _result;

  /// Returns the store of the chosen file
  WxFileStore? getStore() => _result?.store;

  /// Returns the path of the chosen file within its store
  String getPath() => _result?.path ?? '';

  /// Returns the file name of the chosen file
  String getFilename() => _result?.name ?? '';

  bool get _isSave => (_fdStyle & wxFD_SAVE) != 0;

  // the documents folder of WxStandardPaths, or null to let
  // WxLocalFileStore choose (if it isn't known yet, "/" must not become
  // the root of the store)
  static String? _documentsDir() {
    final dir = wxGetStandardPaths().getDocumentsDir();
    return (dir.isEmpty || dir == '/') ? null : dir;
  }

  static List<String> _parseWildcard( String wildcard ) {
    final parts = wildcard.split( '|' );
    final patterns = (parts.length > 1 ? parts[1] : wildcard).split( ';' )
      .map( (p) => p.trim().toLowerCase() ).where( (p) => p.isNotEmpty ).toList();
    if (patterns.any( (p) => p == '*' || p == '*.*' )) return [];
    return patterns;
  }

  bool _matches( String name ) {
    if (_patterns.isEmpty) return true;
    name = name.toLowerCase();
    for (final p in _patterns) {
      if (p.startsWith( '*' ) && !p.substring( 1 ).contains( '*' ) && !p.contains( '?' )) {
        if (name.endsWith( p.substring( 1 ) )) return true;
      } else if (RegExp( '^${RegExp.escape( p ).replaceAll( r'\*', '.*' ).replaceAll( r'\?', '.' )}\$' ).hasMatch( name )) {
        return true;
      }
    }
    return false;
  }

  void _setStatus( String text ) {
    _status.setLabel( text );
  }

  void _selectStore( int index ) {
    if (index < 0 || index >= _stores.length) return;
    _store = _stores[index];
    _lastStore = _store!.getName();
    _folder = _lastFolders[_lastStore!] ?? '/';
    _reload();
  }

  void _showLogin( bool show ) {
    _list.show( show: !show );
    _loginPanel.show( show: show );
    _up.enable( enable: !show );
    _newFolder.enable( enable: !show );
    if (show) _login.setLabel( 'Sign in to ${_store!.getName()}' );
    layout();
  }

  void _reload() {
    final store = _store;
    if (store == null) return;
    _list.deleteAllItems();
    _entries = [];
    _pathText.setLabel( _folder );
    _up.enable( enable: _folder != '/' );
    if (store.needsLogin()) {
      _setStatus( '' );
      _showLogin( true );
      return;
    }
    _showLogin( false );
    _up.enable( enable: _folder != '/' );
    _setStatus( 'Loading...' );
    final count = ++_loadCount;
    final folder = _folder;
    store.list( folder ).then( (entries) {
      if (count != _loadCount) return;
      // no hidden files, in any store
      entries = entries.where( (e) => !e.name.startsWith( '.' ) && (e.isFolder || _matches( e.name )) ).toList();
      entries.sort( (a, b) {
        if (a.isFolder != b.isFolder) return a.isFolder ? -1 : 1;
        return a.name.toLowerCase().compareTo( b.name.toLowerCase() );
      } );
      _entries = entries;
      _fill();
      _setStatus( entries.isEmpty ? 'This folder is empty' : '' );
    } ).catchError( (Object error) {
      if (count != _loadCount) return;
      if (error is WxFileStoreAuthException) {
        _setStatus( error.message );
        _showLogin( true );
      } else {
        _setStatus( '$error' );
      }
    } );
  }

  static String _formatSize( int size ) {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed( 1 )} KB';
    return '${(size / 1024 / 1024).toStringAsFixed( 1 )} MB';
  }

  static String _formatDate( DateTime? d ) {
    if (d == null) return '';
    String two( int n ) => n.toString().padLeft( 2, '0' );
    return '${d.year}-${two( d.month )}-${two( d.day )} ${two( d.hour )}:${two( d.minute )}';
  }

  void _fill() {
    final folderIcon = WxBitmap.fromMaterialIcon( WxMaterialIcon.folder, const WxSize( 18, 18 ), null );
    final fileIcon = WxBitmap.fromMaterialIcon( WxMaterialIcon.description, const WxSize( 18, 18 ), null );
    _list.deleteAllItems();
    for (final e in _entries) {
      _list.appendItem( [
        WxDataViewIconTextData( e.isFolder ? folderIcon : fileIcon, e.name ),
        e.isFolder ? '' : _formatSize( e.size ),
        if (!_touch) _formatDate( e.modified ),
      ] );
    }
  }

  void _changeFolder( String folder ) {
    _folder = wxFileStoreNormalise( folder );
    _lastFolders[_store!.getName()] = _folder;
    _reload();
  }

  void _goUp() {
    if (_folder != '/') _changeFolder( wxFileStoreDirName( _folder ) );
  }

  void _onSelected( int row ) {
    if (row < 0 || row >= _entries.length) return;
    final e = _entries[row];
    if (!e.isFolder && _name != null) _name!.setValue( e.name );
  }

  void _onActivated( int row ) {
    if (row < 0 || row >= _entries.length) return;
    final e = _entries[row];
    if (e.isFolder) {
      _changeFolder( e.path );
    } else {
      _name?.setValue( e.name );
      // In touch mode a single tap activates: it only chooses the file,
      // which the user confirms with OK. On the desktop, a double click
      // opens it right away.
      if (!_touch) _onOk();
    }
  }

  void _doLogin() {
    final store = _store;
    if (store == null) return;
    _setStatus( 'Signing in...' );
    store.login( (ok, error) {
      if (_store != store) return;
      if (ok) {
        _reload();
      } else {
        _setStatus( error ?? 'Sign-in failed' );
      }
    } );
  }

  void _askNewFolder() {
    final store = _store;
    if (store == null || store.needsLogin()) return;
    final dialog = _WxNewFolderDialog( this );
    dialog.showModal( (ret, _) {
      final name = dialog.getName();
      if (ret != wxID_OK || name.isEmpty) return;
      final path = wxFileStoreJoin( _folder, name );
      store.createFolder( path ).then( (_) => _changeFolder( path ) )
        .catchError( (Object error) => _setStatus( '$error' ) );
    } );
    dialog._text.setFocus();
  }

  void _finish( WxFileStoreFile file ) {
    _result = file;
    endModal( wxID_OK );
  }

  void _onOk() {
    final store = _store;
    if (store == null || store.needsLogin()) return;
    if (!_isSave) {
      final row = _list.getSelectedRow();
      if (row < 0 || row >= _entries.length) return;
      final e = _entries[row];
      if (e.isFolder) {
        _changeFolder( e.path );
      } else {
        _finish( WxFileStoreFile( store, e.path ) );
      }
      return;
    }

    final name = _name!.getValue().trim();
    if (name.isEmpty) return;
    final path = wxFileStoreJoin( _folder, name );
    final known = _entries.where( (e) => e.name == name ).firstOrNull;
    if (known != null && known.isFolder) {
      _changeFolder( known.path );
      return;
    }
    if (known != null && (_fdStyle & wxFD_OVERWRITE_PROMPT) != 0) {
      final ask = WxMessageDialog( this, '"$name" already exists.\nDo you want to replace it?',
        caption: getTitle(), style: wxYES_NO | wxICON_QUESTION );
      ask.showModal( (ret, _) {
        if (ret == wxID_YES) _finish( WxFileStoreFile( store, path ) );
      } );
      return;
    }
    _finish( WxFileStoreFile( store, path ) );
  }

  /// Shows the dialog. [onReturn] gets the chosen [WxFileStoreFile] as
  /// its second parameter if the dialog was closed with wxID_OK.
  @override
  void showModal( void Function( int, dynamic )? onReturn ) {
    super.showModal( onReturn == null ? null : (code, _) => onReturn( code, code == wxID_OK ? _result : null ) );
  }
}

/// Asks for the name of a new folder
class _WxNewFolderDialog extends WxDialog {
  _WxNewFolderDialog( WxWindow parent ) : super( parent, -1, 'New folder' ) {
    final top = WxBoxSizer( wxVERTICAL );
    top.add( WxStaticText( this, -1, 'Name of the new folder:' ), flag: wxLEFT | wxRIGHT | wxTOP, border: 10 );
    _text = WxTextCtrl( this, -1, size: const WxSize( 280, -1 ) );
    top.add( _text, flag: wxEXPAND | wxALL, border: 10 );
    top.addSizer( createStdDialogButtonSizer( wxOK | wxCANCEL ), flag: wxEXPAND | wxLEFT | wxRIGHT | wxBOTTOM, border: 10 );
    setSizerAndFit( top );
  }

  late final WxTextCtrl _text;

  String getName() => _text.getValue().trim().replaceAll( '/', '_' );
}
