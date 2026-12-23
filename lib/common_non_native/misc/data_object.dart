// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-23
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxCustomDataObject ----------------------

/// Specialized [WxDataObject] to hold data in a format of the application,
/// or in any other format for which wxDart has no class, as bytes.
///
/// ```dart
/// final format = WxDataFormat.fromId( 'org.example.myapp.drawing' );
///
/// // copy
/// final data = WxCustomDataObject( format );
/// data.setCustomData( bytes );
/// clipboard.setData( data );
///
/// // paste
/// final data = WxCustomDataObject( format );
/// if (await clipboard.getDataAsync( data )) {
///   use( data.getCustomData() );
/// }
/// ```
///
/// Use it together with [WxTextDataObject] in a [WxDataObjectComposite], so
/// that other applications get something, too.
///
/// In wxWidgets, [setCustomData] and [getCustomData] are called SetData() and
/// GetData(), like the general methods of the base class, which is not
/// possible in Dart.
///
/// To be used with [WxClipboard], [WxDropSource], [WxDropTarget]

class WxCustomDataObject extends WxDataObject {
  /// Creates an empty data object for data in the given [format]
  WxCustomDataObject( WxDataFormat format ) : _format = format;

  final WxDataFormat _format;
  Uint8List _bytes = Uint8List( 0 );

  /// Returns the format of the data
  WxDataFormat getFormat( ) {
    return _format;
  }

  /// Sets the contents of this data object. The data is copied.
  void setCustomData( Uint8List data ) {
    _bytes = Uint8List.fromList( data );
  }

  /// Returns the contents of this data object, empty if there are none
  Uint8List getCustomData( ) {
    return _bytes;
  }

  /// Returns the size of the data in bytes
  int getSize( ) {
    return _bytes.length;
  }

  /// Sets the contents if [format] is the format of this object
  @override
  void setData( WxDataFormat format, Uint8List data )
  {
    if (!isSupported( format )) {
      wxLogError( "Wrong data transferred to WxCustomDataObject (${format.getId()})." );
      return;
    }
    setCustomData( data );
  }

  /// Returns the contents, null if there are none
  @override
  Uint8List? getData( WxDataFormat format ) {
    if (!isSupported( format )) {
      wxLogError( "Wrong data format request." );
      return null;
    }
    return _bytes.isEmpty ? null : _bytes;
  }

  /// Returns the format given in the constructor
  @override
  List<WxDataFormat> getFormats( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return [ _format ];
  }

  /// Returns the format given in the constructor
  @override
  WxDataFormat getPreferredFormat( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return _format;
  }

  /// Returns true if [format] has the same id as the format of this object
  @override
  bool isSupported( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    return _wxSameFormat( format, _format );
  }
}

// ------------------------- wxHTMLDataObject ----------------------

/// Specialized [WxDataObject] to hold formatted text as HTML, the format
/// that browsers and word processors exchange.
///
/// ```dart
/// final data = WxDataObjectComposite();
/// data.add( WxHTMLDataObject( '<p>This is <b>so</b> cool</p>' ), preferred: true );
/// data.add( WxTextDataObject( 'This is so cool' ) );
/// ```
///
/// HTML from other applications may be a whole document or only a part of
/// one, and may contain anything: never show it without checking it.
///
/// To be used with [WxClipboard], [WxDropSource], [WxDropTarget]

class WxHTMLDataObject extends WxDataObject {
  /// Creates a data object containing [html]
  WxHTMLDataObject( String html ) : _html = html;

  String _html;

  /// Sets the contents of this data object
  void setHTML( String html ) {
    _html = html;
  }

  /// Returns the contents of this data object
  String getHTML( ) {
    return _html;
  }

  /// Sets the contents from raw data (UTF8)
  @override
  void setData( WxDataFormat format, Uint8List data )
  {
    if (!isSupported( format )) {
      wxLogError( "Wrong data transferred to WxHTMLDataObject (${format.getId()})." );
      return;
    }
    _html = utf8.decode( data, allowMalformed: true );
  }

  /// Returns the contents as raw data (in UTF8)
  @override
  Uint8List? getData( WxDataFormat format ) {
    if (!isSupported( format )) {
      wxLogError( "Wrong data format request." );
      return null;
    }
    return utf8.encode( _html );
  }

  /// Returns WxDataFormat( wxDF_HTML )
  @override
  List<WxDataFormat> getFormats( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return [ WxDataFormat( wxDF_HTML ) ];
  }

  /// Returns WxDataFormat( wxDF_HTML )
  @override
  WxDataFormat getPreferredFormat( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return WxDataFormat( wxDF_HTML );
  }

  /// Returns true if [format] is WxDataFormat( wxDF_HTML )
  @override
  bool isSupported( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    return format.getType() == wxDF_HTML;
  }
}

// ------------------------- wxDataObjectComposite ----------------------

/// Combines several data objects, to offer the same data in several formats
/// or to accept any of several formats.
///
/// ```dart
/// // offer: the receiver takes the best format it knows
/// final data = WxDataObjectComposite();
/// data.add( WxCustomDataObject( myFormat )..setCustomData( bytes ), preferred: true );
/// data.add( WxTextDataObject( text ) );
/// clipboard.setData( data );
///
/// // accept
/// final custom = WxCustomDataObject( myFormat );
/// final text = WxTextDataObject( '' );
/// final data = WxDataObjectComposite();
/// data.add( custom, preferred: true );
/// data.add( text );
/// if (await clipboard.getDataAsync( data )) {
///   if (data.getReceivedFormat().getId() == myFormat.getId()) {
///     insertDrawing( custom.getCustomData() );
///   } else {
///     insertText( text.getText() );
///   }
/// }
/// ```
///
/// When receiving, exactly one of the objects gets data, the others stay as
/// they are; [getReceivedFormat] tells which one. If several formats are
/// there, the preferred one is taken, then those of the objects in the order
/// in which they were added. Add the best format first and as the preferred
/// one: wxDart Native leaves the choice to the system, which goes by the
/// order.
///
/// The data objects belong to the composite after [add]: do not add them to
/// another one. In wxDart Native, a composite (like any data object) belongs
/// to the clipboard after [WxClipboard.setData] and to the drop target after
/// it was given to a [WxDropTarget]: create a new one for each use.
///
/// To be used with [WxClipboard], [WxDropSource], [WxDropTarget]

class WxDataObjectComposite extends WxDataObject {
  /// Creates an empty composite
  WxDataObjectComposite( );

  final List<WxDataObject> _objects = [];
  WxDataObject? _preferred;
  WxDataFormat _received = WxDataFormat( wxDF_INVALID );

  /// Adds [object]. Its format is the preferred one if [preferred], or if
  /// it is the first.
  void add( WxDataObject object, { bool preferred = false } ) {
    _objects.add( object );
    if (preferred || _preferred == null) _preferred = object;
  }

  /// Returns the format of the data received last, from the clipboard or by
  /// drag and drop. Its type is wxDF_INVALID if there was none.
  ///
  /// Compare the type of the standard formats, and the name of your own: the
  /// name of HTML, for example, is "text/html" here and "public.html" in
  /// wxDart Native on macOS.
  WxDataFormat getReceivedFormat( ) {
    return _received;
  }

  /// Returns the object that holds data in [format], null if there is none
  WxDataObject? getObject( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    for (final object in _objects) {
      if (object.isSupported( format, direction: direction )) return object;
    }
    return null;
  }

  /// Passes the data to the object for [format]
  @override
  void setData( WxDataFormat format, Uint8List data )
  {
    final object = getObject( format, direction: wxDATAOBJECT_DIR_SET );
    if (object == null) {
      wxLogError( "Wrong data transferred to WxDataObjectComposite (${format.getId()})." );
      return;
    }
    object.setData( format, data );
    _received = format;
  }

  /// Returns the data of the object for [format]
  @override
  Uint8List? getData( WxDataFormat format ) {
    return getObject( format )?.getData( format );
  }

  /// Returns the formats of all objects, in the order in which they were added
  @override
  List<WxDataFormat> getFormats( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return [ for (final object in _objects) ...object.getFormats( direction: direction ) ];
  }

  /// Returns the format of the preferred object
  @override
  WxDataFormat getPreferredFormat( { int direction = wxDATAOBJECT_DIR_GET } ) {
    return _preferred?.getPreferredFormat( direction: direction ) ?? WxDataFormat( wxDF_INVALID );
  }

  /// Returns true if one of the objects supports [format]
  @override
  bool isSupported( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    return getObject( format, direction: direction ) != null;
  }

  @override
  bool _takeFrom( WxDataObject source, WxDataFormat format ) {
    final object = getObject( format, direction: wxDATAOBJECT_DIR_SET );
    if (object == null || !object._takeFrom( source, format )) return false;
    _received = format;
    return true;
  }

  @override
  WxDataObject _objectFor( WxDataFormat format ) => getObject( format )?._objectFor( format ) ?? this;
}

// ------------------------- choosing a format ----------------------

bool _wxSameFormat( WxDataFormat a, WxDataFormat b ) => a.getId().isNotEmpty && a.getId() == b.getId();

// The formats that data can receive: the preferred one first
List<WxDataFormat> _wxFormatsToReceive( WxDataObject data ) {
  final preferred = data.getPreferredFormat( direction: wxDATAOBJECT_DIR_SET );
  return [
    if (preferred.getType() != wxDF_INVALID) preferred,
    for (final format in data.getFormats( direction: wxDATAOBJECT_DIR_SET ))
      if (!_wxSameFormat( format, preferred )) format
  ];
}

// The format in which target gets data from source, null if they have none
// in common
WxDataFormat? _wxCommonFormat( WxDataObject target, WxDataObject source ) {
  for (final format in _wxFormatsToReceive( target )) {
    if (source.isSupported( format )) return format;
  }
  return null;
}

// Copies the data for a drop (WxDropTarget.getData)
bool _wxTransferData( WxDataObject target, WxDataObject? source ) {
  if (source == null) return false;
  for (final format in _wxFormatsToReceive( target )) {
    if (source.isSupported( format ) && target._takeFrom( source._objectFor( format ), format )) return true;
  }
  return false;
}
