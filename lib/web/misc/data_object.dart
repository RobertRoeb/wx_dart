// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01 (wxDart Web: 2026-11-15)
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxDataFormat ----------------------

/// Helper class to holding data formats for data exchange
/// between apps or within the app, most usually for drag and drop
/// and clipboard operations.
/// 
/// see [WxDataObject], [WxDropSource], [WxDropTarget]
/// 
/// # Constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxDF_INVALID  | Not suported on this platform  |
/// | wxDF_TEXT | Text |
/// | wxDF_UNICODETEXT | Text |
/// | wxDF_BITMAP | Bitmap |
/// | wxDF_PNG | PNG Image |
/// | wxDF_HTML | Formatted text as HTML |
/// | wxDF_FILENAME | Filename(s) from dropping |
/// | wxDF_PRIVATE | Custom or private data, see [WxDataFormat.fromId] |

class WxDataFormat extends WxClass {
  /// Creates one of the standard formats, see the table above
  WxDataFormat( int type ) {
    switch (type) {
      case wxDF_TEXT: 
        _type = wxDF_TEXT;
        _id = "text/plain";
        return;
      case wxDF_UNICODETEXT: 
        _type = wxDF_UNICODETEXT;
        _id = "text/plain";
        return;
      case wxDF_BITMAP: 
        _type = wxDF_BITMAP;
        _id = "image/png";
        return;
      case wxDF_PNG: 
        _type = wxDF_BITMAP;
        _id = "image/png";
        return;
      case wxDF_FILENAME:
        _type = wxDF_FILENAME;
        _id = "text/uri-list";
        return;
      case wxDF_PRIVATE:
        _type = wxDF_PRIVATE;
        _id = "application/octet-stream";
        return;
      case wxDF_HTML:
        _type = wxDF_HTML;
        _id = "text/html";
        return;
    }
    _type = wxDF_INVALID;
  }

  /// Creates a format from its name: a format of the application, for which
  /// a name with the domain of the author is recommended
  /// ("org.example.myapp.drawing"), or a format of the system.
  ///
  /// The type of the format is wxDF_PRIVATE, unless [id] is the name of one of
  /// the standard formats. For these, use [WxDataFormat.new] instead: their
  /// names depend on the system in wxDart Native.
  ///
  /// The names of the formats of the system differ. Rich text (RTF), for
  /// example, is "public.rtf" on macOS and iOS, "Rich Text Format" on Windows,
  /// and "text/rtf" on Linux and in browsers.
  ///
  /// In wxWidgets this is another constructor of wxDataFormat.
  WxDataFormat.fromId( String id ) {
    _id = id;
    _type = switch (id) {
      "" => wxDF_INVALID,
      "text/plain" => wxDF_UNICODETEXT,
      "text/html" => wxDF_HTML,
      "text/uri-list" => wxDF_FILENAME,
      "image/png" => wxDF_BITMAP,
      _ => wxDF_PRIVATE
    };
  }

  String _id = "";
  int _type = 0;

  /// Returns the platform dependent string representation of the data format.
  String getId( ) {
    return _id;
  }

  /// Returns the type
  /// 
  /// Returns wxDF_INVALID if not supported.
  int getType( ) {
    return _type;
  }
}

// ------------------------- wxDataObject ----------------------

const int wxDATAOBJECT_DIR_GET = 0;
const int wxDATAOBJECT_DIR_SET = 1;
const int wxDATAOBJECT_DIR_BOTH = 2;

/// Abstract base class for holding data for data exchange
/// between apps or within the app, most usually for drag and drop
/// and clipboard operations.
/// 
/// The class can hold multiple formats. See concrete implementations
/// [WxTextDataObject], [WxHTMLDataObject], [WxBitmapDataObject],
/// [WxFileDataObject] and [WxCustomDataObject] for a format of your own.
/// [WxDataObjectComposite] combines several of them.
/// 
/// # Constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxDATAOBJECT_DIR_GET | 0 |
/// | wxDATAOBJECT_DIR_SET | 1 |
/// | wxDATAOBJECT_DIR_BOTH | 2 |
///
/// To be used with [WxClipboard], [WxDropSource], [WxDropTarget]

abstract class WxDataObject extends WxClass {

  /// Returns a list of supported formats in the given [direction]
  List<WxDataFormat> getFormats( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return [];
  }

  /// Returns the preferred format in the given [direction]
  WxDataFormat getPreferredFormat( { int direction = wxDATAOBJECT_DIR_GET } );

  /// Returns true if the [format] is supported in the given [direction].
  bool isSupported( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    return false;
  }

  /// Needs to be called to transfers actual data to the [WxDataObject]
  /// in the given [format]
  /// 
  /// It is up the concrete implementation of this class to convert it
  /// to a usuable format such as a string or an image.
  void setData( WxDataFormat format, Uint8List data ) {
  }

  /// Gets the data from the [WxDataObject] in the given format.
  /// 
  /// Returns null if no such data is available.
  Uint8List? getData( WxDataFormat format ) {
    return null;
  }

  /// wxDart Web: copies the data from [source] into this object (used by
  /// [WxDropTarget.getData]). The default goes through [getData]/[setData].
  bool _takeFrom( WxDataObject source, WxDataFormat format ) {
    final data = source.getData( format );
    if (data == null) return false;
    setData( format, data );
    return true;
  }

  // The object that holds the data in format (WxDataObjectComposite)
  WxDataObject _objectFor( WxDataFormat format ) => this;

  // Data in format that getData() does not have yet: null if there is none
  Future<Uint8List?>? _pendingData( WxDataFormat format ) => null;
}

// ------------------------- WxTextDataObject ----------------------

/// Specialized [WxDataObject] to hold simple text.
/// 
/// Example usage with [WxDropSource]:
///```Dart
///  // Create data object with text
///  final data = WxTextDataObject( "This is so cool" );
///
///  // Create WxDropSource with data
///  final source = WxDropSource(data, this);
///
///  // Start DnD
///  source.doDragDrop();
///```
/// 
/// To be used with [WxDropSource], [WxDropTarget]

class WxTextDataObject extends WxDataObject {
  /// Creates a [WxTextDataObject] containing the [text]
  WxTextDataObject( String text ) {
    _text = text;
  }

  String _text = "";

  /// Sets the contents of this data object
  void setText( String text ) {
    _text = text;
  }

  /// Returns the contents of this data object
  String getText( ) {
    return _text;
  }

  /// Sets raw data (UTF8) and converts is to a String
  @override
  void setData( WxDataFormat format, Uint8List data )
  {
    if (format.getId() != "text/plain") {
      wxLogError( "Wrong data transferred to WxTextDataObject (${format.getId()})." );
      _text = "";
      return;
    }
    final utf8Decoder = utf8.decoder;
    _text = utf8Decoder.convert( data );
  }

  /// Converts the text to the raw data (in UTF8)
  @override
  Uint8List? getData( WxDataFormat format ) {
    if (format.getId() != "text/plain") {
      wxLogError( "Wrong data format request." );
      _text = "";
      return null;
    }
    final utf8Encoder = utf8.encoder;
    return utf8Encoder.convert( _text );
  }
  /// Returns WxDataFormat( wxDF_TEXT )
  @override
  List<WxDataFormat> getFormats( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return [ WxDataFormat( wxDF_TEXT ) ];
  }

  /// Returns WxDataFormat( wxDF_TEXT )
  @override
  WxDataFormat getPreferredFormat( { int direction = wxDATAOBJECT_DIR_BOTH } ) {
    return WxDataFormat( wxDF_TEXT );
  }

  /// Returns true if [format] is WxDataFormat( wxDF_TEXT ) or WxDataFormat( wxDF_UNICODETEXT )
  @override
  bool isSupported( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    return (format.getType() == wxDF_TEXT) || (format.getType() == wxDF_UNICODETEXT);
  }
}

// ------------------------- wxFileDataObject ----------------------

/// Specialized [WxDataObject] to hold a list of file names/paths.
/// 
/// To be used with [WxDropSource], [WxDropTarget]

class WxFileDataObject extends WxDataObject {
  WxFileDataObject( );

  List <String> _filenames = [];
  List <WxDroppedFile> _files = [];

  /// wxDart Web: returns the files dropped from outside the app including
  /// their contents. Browsers do not reveal file paths, so [getFilenames]
  /// only returns the file names in that case.
  List<WxDroppedFile> getFiles( ) {
    return _files;
  }

  /// Returns the files as [WxFileStoreFile]s, in the same way in all ports:
  /// read a dropped file with [WxFileStoreFile.read]. In a browser, which
  /// tells no path, they hold the contents, and [WxFileStoreFile.write]
  /// offers a download; elsewhere they are the files at [getFilenames].
  ///
  /// ```dart
  /// // the handler of the DropData event
  /// dropTarget.getData();
  /// for (final file in fileDataObject.getStoreFiles()) {
  ///   file.read().then( (data) => print( '${file.name}: ${data.length} bytes' ) );
  /// }
  /// ```
  List<WxFileStoreFile> getStoreFiles( ) {
    return _files.map( (file) => WxFileStoreFile( _WxDroppedFileStore( file ), '/${file.name}' ) ).toList();
  }

  @override
  bool _takeFrom( WxDataObject source, WxDataFormat format ) {
    if (source is WxFileDataObject) {
      _filenames = List.of( source._filenames );
      _files = List.of( source._files );
      return true;
    }
    return super._takeFrom( source, format );
  }

  /// Add file URI to the data object
  void addFile( String file ) {
    _filenames.add( file );
  }

  /// Returns the list of file URIs in the data object
  List<String> getFilenames( ) {
    return _filenames;
  }

  /// Sets raw data in "text/uri-list" format and converts is to a list of file URIs
  @override
  void setData( WxDataFormat format, Uint8List data )
  {
    _filenames = [];
    _files = [];
    if (format.getId() != "text/uri-list") {
      wxLogError( "Wrong data transferred to WxFileDataObject (${format.getId()})." );
      return;
    }
    _filenames = utf8.decode( data, allowMalformed: true ).split( '\n' )
        .map( (line) => line.trim() ).where( (line) => line.isNotEmpty ).toList();
  }

  /// Returns the file URIs to the "text/uri-list" format
  @override
  Uint8List? getData( WxDataFormat format ) {
    if (format.getId() != "text/uri-list") {
      wxLogError( "Wrong data format request." );
      return null;
    }
    return utf8.encode( _filenames.join( '\r\n' ) );
  }

  /// Returns WxDataFormat( wxDF_FILENAME )
  @override
  List<WxDataFormat> getFormats( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return [ WxDataFormat( wxDF_FILENAME ) ];
  }
  /// Returns WxDataFormat( wxDF_FILENAME )
  @override
  WxDataFormat getPreferredFormat( { int direction = wxDATAOBJECT_DIR_BOTH } ) {
    return WxDataFormat( wxDF_FILENAME );
  }

  /// Returns true if [format] is WxDataFormat( wxDF_FILENAME ) ´
  @override
  bool isSupported( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    return (format.getType() == wxDF_FILENAME);
  }
}

// ------------------------- WxDroppedFile ----------------------

/// wxDart Web: a file that was dropped from outside the app,
/// see [WxFileDataObject.getFiles].
class WxDroppedFile {
  WxDroppedFile( this.name, this.mimeType, this.data );

  /// The file name without any path
  final String name;

  /// The MIME type as reported by the browser, may be empty
  final String mimeType;

  /// The file contents
  final Uint8List data;

  /// The file size in bytes
  int get size => data.length;
}

// The store of a dropped file, see WxFileDataObject.getStoreFiles(): writing
// offers a download, as after a WxFileDialog
class _WxDroppedFileStore extends _WxPickedFileStore {
  _WxDroppedFileStore( this._dropped ) : super( null );

  final WxDroppedFile _dropped;

  @override
  Future<List<WxFileStoreEntry>> list( String folder ) async =>
      [ WxFileStoreEntry( name: _dropped.name, path: '/${_dropped.name}', size: _dropped.size ) ];

  @override
  Future<Uint8List> read( String path ) async => _dropped.data;
}

// ------------------------- wxBitmapDataObject ----------------------

/// Specialized [WxDataObject] to hold a [WxBitmap]
/// 
/// To be used with [WxDropSource], [WxDropTarget]
/// 
/// In wxDart Web, a bitmap dropped from outside the app (an image file
/// or an image from another web page) has been loaded completely when
/// the [WxDropEvent] for the data arrives.

class WxBitmapDataObject extends WxDataObject {
  WxBitmapDataObject( WxBitmap bitmap ) {
    _bitmap = bitmap;
  }

  WxBitmapDataObject._fromBitmapAndData( WxBitmap bitmap, Uint8List? data ) {
    _bitmap = bitmap;
    _data = data;
  }

  WxBitmap? _bitmap;
  Uint8List? _data;

  /// Sets the bitmap
  void setBitmap( WxBitmap bitmap ) {
    _bitmap = bitmap;
    _data = null;
  }

  /// Sets raw data in "image/pmg" format and converts is to a [WxBitmap]
  ///
  /// In wxDart Web, the bitmap is loaded asynchronously, see [WxBitmap.ready].
  @override
  void setData( WxDataFormat format, Uint8List data )
  {
    _bitmap = null;
    if (format.getId() != "image/png") {
      wxLogError( "Wrong data transferred to WxBitmapDataObject (${format.getId()})." );
      return;
    }
    _data = data;
    _bitmap = WxBitmap.fromUrl( _jsBlobUrl( data.toJS, "image/png" ) );
  }

  /// Returns the bitmap as an image file (the dropped file, otherwise PNG)
  @override
  Uint8List? getData( WxDataFormat format ) {
    if (format.getId() != "image/png") {
      wxLogError( "Wrong data format request." );
      return null;
    }
    if (_data != null) return _data;
    if (_bitmap == null || !_bitmap!.isOk()) return null;
    final png = _jsBitmapToPng( _bitmap!._handle );
    if (png == null) return null;
    _data = png.toDart;
    return _data;
  }

  @override
  bool _takeFrom( WxDataObject source, WxDataFormat format ) {
    if (source is WxBitmapDataObject) {
      _bitmap = source._bitmap;
      _data = source._data;
      return _bitmap != null;
    }
    return super._takeFrom( source, format );
  }

  /// Returns the bitmap
  WxBitmap? getBitmap( ) {
    return _bitmap;
  }

  /// Returns WxDataFormat( wxDF_BITMAP )
  @override
  List<WxDataFormat> getFormats( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return [ WxDataFormat( wxDF_BITMAP ) ];
  }
  /// Returns WxDataFormat( wxDF_BITMAP )
  @override
  WxDataFormat getPreferredFormat( { int direction = wxDATAOBJECT_DIR_BOTH } ) {
    return WxDataFormat( wxDF_BITMAP );
  }

  /// Returns true if [format] is WxDataFormat( wxDF_BITMAP ) ´
  @override
  bool isSupported( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    return (format.getType() == wxDF_BITMAP);
  }
}
