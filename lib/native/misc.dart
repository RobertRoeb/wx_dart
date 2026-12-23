// -------------------------------------------------------------
// Purpose:     Dart bindings for wxWidgets
// Author:      Robert Roebling
// Modified by: The magic C++ to Dart code generator
// Created:     07/01/2025
// Copyright:   (c) Robert Roebling
// Licence:     wxWindows licence 3.1
// -------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- wxDataFormat ----------------------

typedef _WxDataFormatConstructorNative = Pointer Function( Int32  );
typedef _WxDataFormatConstructor = Pointer Function( int  );
late _WxDataFormatConstructor _wxDataFormatConstructor;

typedef _WxDataFormatConstructorFromIdNative = Pointer Function( Pointer<Utf8>  );
typedef _WxDataFormatConstructorFromId = Pointer Function( Pointer<Utf8>  );
late _WxDataFormatConstructorFromId _wxDataFormatConstructorFromId;
typedef _WxDataFormatGetIdNative = Pointer<Utf8> Function( Pointer  );
typedef _WxDataFormatGetId = Pointer<Utf8> Function( Pointer  );
late _WxDataFormatGetId _wxDataFormatGetId;

typedef _WxDataFormatGetTypeNative = Int32 Function( Pointer  );
typedef _WxDataFormatGetType = int Function( Pointer  );
late _WxDataFormatGetType _wxDataFormatGetType;

class WxDataFormat extends WxClass {
  WxDataFormat( int id ) : super._defaultConstructor() {
    nativeHandle = _wxDataFormatConstructor( id );
    attachFinalizer();
  }
  WxDataFormat.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    attachFinalizer();
  }
  WxDataFormat.fromId( String id ) : super._defaultConstructor() {
    final idUtf8 = id.toNativeUtf8();
    nativeHandle = _wxDataFormatConstructorFromId( idUtf8 );
    malloc.free( idUtf8 );
    attachFinalizer();
  }

  String getId( ) {
    Pointer<Utf8> ptrReturn = _wxDataFormatGetId( nativeHandle  );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  int getType( ) {
    return _wxDataFormatGetType( nativeHandle  );
  }
}

// ------------------------- wxDataFormatArray ----------------------

typedef _WxDataFormatArrayConstructorNative = Pointer Function( Pointer, Int32  );
typedef _WxDataFormatArrayConstructor = Pointer Function( Pointer, int  );
late _WxDataFormatArrayConstructor _wxDataFormatArrayConstructor;

typedef _WxDataFormatArrayGetCountNative = Int32 Function( Pointer  );
typedef _WxDataFormatArrayGetCount = int Function( Pointer  );
late _WxDataFormatArrayGetCount _wxDataFormatArrayGetCount;

typedef _WxDataFormatArrayGetFormatNative = Pointer Function( Pointer, Int32  );
typedef _WxDataFormatArrayGetFormat = Pointer Function( Pointer, int  );
late _WxDataFormatArrayGetFormat _wxDataFormatArrayGetFormat;

class WxDataFormatArray extends WxClass {
  WxDataFormatArray( WxDataObject object, int direction ) : super._defaultConstructor() {
    nativeHandle = _wxDataFormatArrayConstructor( object.nativeHandle, direction );
    attachFinalizer();
  }
  WxDataFormatArray.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }

  int getCount( ) {
    return _wxDataFormatArrayGetCount( nativeHandle  );
  }

  WxDataFormat getFormat( int index ) {
    final returnedNativeHandle = _wxDataFormatArrayGetFormat( nativeHandle, index );
    return WxDataFormat.fromHandle( returnedNativeHandle );
  }
}

// ------------------------- wxDataObject ----------------------

typedef _WxDataObject_getDataSizeNative = Int32 Function( Pointer, Pointer  );
typedef _WxDataObject_getDataSize = int Function( Pointer, Pointer  );
late _WxDataObject_getDataSize _wxDataObject_getDataSize;

typedef _WxDataObject_getDataHereNative = Bool Function( Pointer, Pointer, Pointer  );
typedef _WxDataObject_getDataHere = bool Function( Pointer, Pointer, Pointer  );
late _WxDataObject_getDataHere _wxDataObject_getDataHere;

typedef _WxDataObject_setDataNative = Bool Function( Pointer, Pointer, Int32, Pointer  );
typedef _WxDataObject_setData = bool Function( Pointer, Pointer, int, Pointer  );
late _WxDataObject_setData _wxDataObject_setData;

typedef _WxDataObjectIsSupportedNative = Bool Function( Pointer, Pointer, Int32  );
typedef _WxDataObjectIsSupported = bool Function( Pointer, Pointer, int  );
late _WxDataObjectIsSupported _wxDataObjectIsSupported;

typedef _WxDataObjectGetPreferredFormatNative = Pointer Function( Pointer, Int32  );
typedef _WxDataObjectGetPreferredFormat = Pointer Function( Pointer, int  );
late _WxDataObjectGetPreferredFormat _wxDataObjectGetPreferredFormat;

/// # Constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxDATAOBJECT_DIR_GET | 0 |
/// | wxDATAOBJECT_DIR_SET | 1 |
/// | wxDATAOBJECT_DIR_BOTH | 2 |

const int wxDATAOBJECT_DIR_GET = 0;
const int wxDATAOBJECT_DIR_SET = 1;
const int wxDATAOBJECT_DIR_BOTH = 2;

class WxDataObject extends WxClass {
  WxDataObject._defaultConstructor() : super._defaultConstructor();
  WxDataObject.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }
  List<WxDataFormat> getFormats( { int direction = wxDATAOBJECT_DIR_GET } ) {
    final array = WxDataFormatArray( this, direction );
    final List<WxDataFormat> res = [];
    for (int i = 0; i < array.getCount(); i++) {
      res.add( array.getFormat(i) );
    }
    return res;
  }

  Uint8List? getData( WxDataFormat format )
  {
    final size = _getDataSize( format );
    if (size < 1) return null;
    final Pointer<Uint8> ptr = calloc<Uint8>(size);
    if (!_getDataHere(format,ptr)) {
      wxLogError( "Could not retrieve data from wxDataObject" );
      calloc.free(ptr);
      return null;
    }
    final cdata = ptr.asTypedList(size);
    final data = Uint8List.fromList(cdata);
    calloc.free(ptr);
    return data;
  }

  bool setData( WxDataFormat format, Uint8List data )
  {
    final size = data.lengthInBytes;
    final Pointer<Uint8> ptr = calloc<Uint8>(size);
    ptr.asTypedList(size).setAll(0, List<int>.from(data));
    final res = _setData( format, size, ptr );
    calloc.free(ptr);
    return res;
  }

  int _getDataSize( WxDataFormat format ) {
    return _wxDataObject_getDataSize( nativeHandle, format.nativeHandle );
  }

  bool _getDataHere( WxDataFormat format, Pointer dataPtr ) {
    return _wxDataObject_getDataHere( nativeHandle, format.nativeHandle, dataPtr );
  }

  bool _setData( WxDataFormat format, int size, Pointer dataPtr ) {
    return _wxDataObject_setData( nativeHandle, format.nativeHandle, size, dataPtr );
  }

  bool isSupported( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    return _wxDataObjectIsSupported( nativeHandle, format.nativeHandle, direction );
  }

  WxDataFormat getPreferredFormat( { int direction = wxDATAOBJECT_DIR_GET } ) {
    final returnedNativeHandle = _wxDataObjectGetPreferredFormat( nativeHandle, direction );
    return WxDataFormat.fromHandle( returnedNativeHandle );
  }
}

// ------------------------- wxTextDataObject ----------------------

typedef _WxTextDataObjectConstructorNative = Pointer Function( Pointer<Utf8>  );
typedef _WxTextDataObjectConstructor = Pointer Function( Pointer<Utf8>  );
late _WxTextDataObjectConstructor _wxTextDataObjectConstructor;

typedef _WxTextDataObjectSetTextNative = Void Function( Pointer, Pointer<Utf8>  );
typedef _WxTextDataObjectSetText = void Function( Pointer, Pointer<Utf8>  );
late _WxTextDataObjectSetText _wxTextDataObjectSetText;

typedef _WxTextDataObjectGetTextNative = Pointer<Utf8> Function( Pointer  );
typedef _WxTextDataObjectGetText = Pointer<Utf8> Function( Pointer  );
late _WxTextDataObjectGetText _wxTextDataObjectGetText;

class WxTextDataObject extends WxDataObject {
  WxTextDataObject( String text ) : super._defaultConstructor() {
    final textUtf8 = text.toNativeUtf8();
    nativeHandle = _wxTextDataObjectConstructor( textUtf8 );
    malloc.free( textUtf8 );
    attachFinalizer();
  }
  WxTextDataObject.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }

  void setText( String text ) {
    final textUtf8 = text.toNativeUtf8();
    _wxTextDataObjectSetText( nativeHandle, textUtf8 );
    malloc.free( textUtf8 );
  }

  String getText( ) {
    Pointer<Utf8> ptrReturn = _wxTextDataObjectGetText( nativeHandle  );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }
}

// ------------------------- wxFileDataObject ----------------------

typedef _WxFileDataObjectConstructorNative = Pointer Function(  );
typedef _WxFileDataObjectConstructor = Pointer Function(  );
late _WxFileDataObjectConstructor _wxFileDataObjectConstructor;

typedef _WxFileDataObjectAddFileNative = Void Function( Pointer, Pointer<Utf8>  );
typedef _WxFileDataObjectAddFile = void Function( Pointer, Pointer<Utf8>  );
late _WxFileDataObjectAddFile _wxFileDataObjectAddFile;

typedef _WxFileDataObjectGetFilenamesNative = Pointer<Utf8> Function( Pointer  );
typedef _WxFileDataObjectGetFilenames = Pointer<Utf8> Function( Pointer  );
late _WxFileDataObjectGetFilenames _wxFileDataObjectGetFilenames;

class WxFileDataObject extends WxDataObject {
  WxFileDataObject( ) : super._defaultConstructor() {
    nativeHandle = _wxFileDataObjectConstructor(  );
    attachFinalizer();
  }
  WxFileDataObject.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }

  void addFile( String file ) {
    final fileUtf8 = file.toNativeUtf8();
    _wxFileDataObjectAddFile( nativeHandle, fileUtf8 );
    malloc.free( fileUtf8 );
  }

  List<String> getFilenames( ) {
    Pointer<Utf8> ptrReturn = _wxFileDataObjectGetFilenames( nativeHandle  );
    final List dynValues = jsonDecode(ptrReturn.toDartString());
    malloc.free( ptrReturn );
    final List<String> values = [];
    for ( final value in dynValues) { values.add( value as String ); }
    return values;
  }
}

// ------------------------- wxBitmapDataObject ----------------------

typedef _WxBitmapDataObjectConstructorNative = Pointer Function( Pointer  );
typedef _WxBitmapDataObjectConstructor = Pointer Function( Pointer  );
late _WxBitmapDataObjectConstructor _wxBitmapDataObjectConstructor;

typedef _WxBitmapDataObjectSetBitmapNative = Void Function( Pointer, Pointer  );
typedef _WxBitmapDataObjectSetBitmap = void Function( Pointer, Pointer  );
late _WxBitmapDataObjectSetBitmap _wxBitmapDataObjectSetBitmap;

typedef _WxBitmapDataObjectGetBitmapNative = Pointer Function( Pointer  );
typedef _WxBitmapDataObjectGetBitmap = Pointer Function( Pointer  );
late _WxBitmapDataObjectGetBitmap _wxBitmapDataObjectGetBitmap;

class WxBitmapDataObject extends WxDataObject {
  WxBitmapDataObject( WxBitmap bitmap ) : super._defaultConstructor() {
    nativeHandle = _wxBitmapDataObjectConstructor( bitmap.nativeHandle );
    attachFinalizer();
  }
  WxBitmapDataObject.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }

  void setBitmap( WxBitmap bitmap ) {
    _wxBitmapDataObjectSetBitmap( nativeHandle, bitmap.nativeHandle );
  }

  WxBitmap? getBitmap( ) {
    final returnedNativeHandle = _wxBitmapDataObjectGetBitmap( nativeHandle  );
    if (returnedNativeHandle == nullptr) return null;
    return WxBitmap.fromHandle( returnedNativeHandle );
  }
}

// ------------------------- wxCustomDataObject ----------------------

typedef _WxCustomDataObjectConstructorNative = Pointer Function( Pointer  );
typedef _WxCustomDataObjectConstructor = Pointer Function( Pointer  );
late _WxCustomDataObjectConstructor _wxCustomDataObjectConstructor;

typedef _WxCustomDataObjectGetFormatNative = Pointer Function( Pointer  );
typedef _WxCustomDataObjectGetFormat = Pointer Function( Pointer  );
late _WxCustomDataObjectGetFormat _wxCustomDataObjectGetFormat;

typedef _WxCustomDataObjectGetSizeNative = Int32 Function( Pointer  );
typedef _WxCustomDataObjectGetSize = int Function( Pointer  );
late _WxCustomDataObjectGetSize _wxCustomDataObjectGetSize;

class WxCustomDataObject extends WxDataObject {
  WxCustomDataObject( WxDataFormat format ) : super._defaultConstructor() {
    nativeHandle = _wxCustomDataObjectConstructor( format.nativeHandle );
    attachFinalizer();
  }
  WxCustomDataObject.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }
  void setCustomData( Uint8List data ) {
    setData( getFormat(), data );
  }

  Uint8List getCustomData( ) {
    return getData( getFormat() ) ?? Uint8List( 0 );
  }

  WxDataFormat getFormat( ) {
    final returnedNativeHandle = _wxCustomDataObjectGetFormat( nativeHandle  );
    return WxDataFormat.fromHandle( returnedNativeHandle );
  }

  int getSize( ) {
    return _wxCustomDataObjectGetSize( nativeHandle  );
  }
}

// ------------------------- wxHTMLDataObject ----------------------

typedef _WxHTMLDataObjectConstructorNative = Pointer Function( Pointer<Utf8>  );
typedef _WxHTMLDataObjectConstructor = Pointer Function( Pointer<Utf8>  );
late _WxHTMLDataObjectConstructor _wxHTMLDataObjectConstructor;

typedef _WxHTMLDataObjectSetHTMLNative = Void Function( Pointer, Pointer<Utf8>  );
typedef _WxHTMLDataObjectSetHTML = void Function( Pointer, Pointer<Utf8>  );
late _WxHTMLDataObjectSetHTML _wxHTMLDataObjectSetHTML;

typedef _WxHTMLDataObjectGetHTMLNative = Pointer<Utf8> Function( Pointer  );
typedef _WxHTMLDataObjectGetHTML = Pointer<Utf8> Function( Pointer  );
late _WxHTMLDataObjectGetHTML _wxHTMLDataObjectGetHTML;

class WxHTMLDataObject extends WxDataObject {
  WxHTMLDataObject( String html ) : super._defaultConstructor() {
    final htmlUtf8 = html.toNativeUtf8();
    nativeHandle = _wxHTMLDataObjectConstructor( htmlUtf8 );
    malloc.free( htmlUtf8 );
    attachFinalizer();
  }
  WxHTMLDataObject.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }

  void setHTML( String html ) {
    final htmlUtf8 = html.toNativeUtf8();
    _wxHTMLDataObjectSetHTML( nativeHandle, htmlUtf8 );
    malloc.free( htmlUtf8 );
  }

  String getHTML( ) {
    Pointer<Utf8> ptrReturn = _wxHTMLDataObjectGetHTML( nativeHandle  );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }
}

// ------------------------- wxDataObjectComposite ----------------------

typedef _WxDataObjectCompositeConstructorNative = Pointer Function(  );
typedef _WxDataObjectCompositeConstructor = Pointer Function(  );
late _WxDataObjectCompositeConstructor _wxDataObjectCompositeConstructor;

typedef _WxDataObjectComposite_addNative = Void Function( Pointer, Pointer, Bool  );
typedef _WxDataObjectComposite_add = void Function( Pointer, Pointer, bool  );
late _WxDataObjectComposite_add _wxDataObjectComposite_add;

typedef _WxDataObjectCompositeGetReceivedFormatNative = Pointer Function( Pointer  );
typedef _WxDataObjectCompositeGetReceivedFormat = Pointer Function( Pointer  );
late _WxDataObjectCompositeGetReceivedFormat _wxDataObjectCompositeGetReceivedFormat;

class WxDataObjectComposite extends WxDataObject {
  WxDataObjectComposite( ) : super._defaultConstructor() {
    nativeHandle = _wxDataObjectCompositeConstructor(  );
    attachFinalizer();
  }
  WxDataObjectComposite.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }
  final List<WxDataObject> _objects = [];

  void add( WxDataObject object, { bool preferred = false } ) {
    _objects.add( object );
    _add( object, preferred );
  }

  WxDataObject? getObject( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
    for (final object in _objects) {
      if (object.isSupported( format, direction: direction )) return object;
    }
    return null;
  }

  void _add( WxDataObject object, bool preferred ) {
    _wxDataObjectComposite_add( nativeHandle, object.nativeHandle, preferred );
  }

  WxDataFormat getReceivedFormat( ) {
    final returnedNativeHandle = _wxDataObjectCompositeGetReceivedFormat( nativeHandle  );
    return WxDataFormat.fromHandle( returnedNativeHandle );
  }
}

// ------------------------- wxDropSource ----------------------

typedef _WxDropSourceConstructorNative = Pointer Function( Pointer, Pointer  );
typedef _WxDropSourceConstructor = Pointer Function( Pointer, Pointer  );
late _WxDropSourceConstructor _wxDropSourceConstructor;

typedef _WxDropSource_doDragDropSyncNative = Int32 Function( Pointer, Int32  );
typedef _WxDropSource_doDragDropSync = int Function( Pointer, int  );
late _WxDropSource_doDragDropSync _wxDropSource_doDragDropSync;

/// # Constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxDRAG_COPY_ONLY | 0 |
/// | wxDRAG_ALLOW_MOVE | 1 |
/// | wxDRAG_DEFAULT_MOVE | 3 |
/// | wxDRAG_RESULT_ERROR | 0 |
/// | wxDRAG_RESULT_NONE | 1 |
/// | wxDRAG_RESULT_COPY | 2 |
/// | wxDRAG_RESULT_MOVE | 3 |
/// | wxDRAG_RESULT_LINK | 4 |
/// | wxDRAG_RESULT_CANCEL | 5 |

const int wxDRAG_COPY_ONLY = 0;
const int wxDRAG_ALLOW_MOVE = 1;
const int wxDRAG_DEFAULT_MOVE = 3;
const int wxDRAG_RESULT_ERROR = 0;
const int wxDRAG_RESULT_NONE = 1;
const int wxDRAG_RESULT_COPY = 2;
const int wxDRAG_RESULT_MOVE = 3;
const int wxDRAG_RESULT_LINK = 4;
const int wxDRAG_RESULT_CANCEL = 5;

class WxDropSource extends WxClass {
  WxDropSource( WxDataObject data, WxWindow win ) : super._defaultConstructor() {
    nativeHandle = _wxDropSourceConstructor( data.nativeHandle, win.nativeHandle );
    attachFinalizer();
  }
  WxDropSource.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }
  void doDragDrop( { int flags = 0, void Function( int result )? onDone } )
  {
    int result = _doDragDropSync( flags: flags );
    if (onDone != null) {
      onDone( result );
    }
  }
  
  int _doDragDropSync( { int flags = 0 } ) {
    return _wxDropSource_doDragDropSync( nativeHandle, flags );
  }
}

// ------------------------- wxDropTarget ----------------------

typedef _WxDropTargetConstructorNative = Pointer Function( Pointer  );
typedef _WxDropTargetConstructor = Pointer Function( Pointer  );
late _WxDropTargetConstructor _wxDropTargetConstructor;

typedef _WxDropTargetGetDataNative = Bool Function( Pointer  );
typedef _WxDropTargetGetData = bool Function( Pointer  );
late _WxDropTargetGetData _wxDropTargetGetData;

typedef _WxDropTargetSetDefaultActionNative = Void Function( Pointer, Int32  );
typedef _WxDropTargetSetDefaultAction = void Function( Pointer, int  );
late _WxDropTargetSetDefaultAction _wxDropTargetSetDefaultAction;

class WxDropTarget extends WxClass {
  WxDropTarget( WxDataObject data ) : super._defaultConstructor() {
    nativeHandle = _wxDropTargetConstructor( data.nativeHandle );
    attachFinalizer();
  }
  WxDropTarget.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }

  bool getData( ) {
    return _wxDropTargetGetData( nativeHandle  );
  }

  void setDefaultAction( int action ) {
    _wxDropTargetSetDefaultAction( nativeHandle, action );
  }
}

// ------------------------- wxClipboard ----------------------

typedef _WxClipboardOpenNative = Bool Function( Pointer  );
typedef _WxClipboardOpen = bool Function( Pointer  );
late _WxClipboardOpen _wxClipboardOpen;

typedef _WxClipboardFlushNative = Bool Function( Pointer  );
typedef _WxClipboardFlush = bool Function( Pointer  );
late _WxClipboardFlush _wxClipboardFlush;

typedef _WxClipboardCloseNative = Void Function( Pointer  );
typedef _WxClipboardClose = void Function( Pointer  );
late _WxClipboardClose _wxClipboardClose;

typedef _WxClipboardClearNative = Void Function( Pointer  );
typedef _WxClipboardClear = void Function( Pointer  );
late _WxClipboardClear _wxClipboardClear;

typedef _WxClipboardGetDataNative = Bool Function( Pointer, Pointer  );
typedef _WxClipboardGetData = bool Function( Pointer, Pointer  );
late _WxClipboardGetData _wxClipboardGetData;

typedef _WxClipboardSetDataNative = Bool Function( Pointer, Pointer  );
typedef _WxClipboardSetData = bool Function( Pointer, Pointer  );
late _WxClipboardSetData _wxClipboardSetData;

typedef _WxClipboardIsSupportedNative = Bool Function( Pointer, Pointer  );
typedef _WxClipboardIsSupported = bool Function( Pointer, Pointer  );
late _WxClipboardIsSupported _wxClipboardIsSupported;

class WxClipboard extends WxObject {
  WxClipboard.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }
  Future<bool> getDataAsync( WxDataObject data ) {
    return Future<bool>.value( getData( data ) );
  }
  bool open( ) {
    return _wxClipboardOpen( nativeHandle  );
  }

  bool flush( ) {
    return _wxClipboardFlush( nativeHandle  );
  }

  void close( ) {
    _wxClipboardClose( nativeHandle  );
  }

  void clear( ) {
    _wxClipboardClear( nativeHandle  );
  }

  bool getData( WxDataObject data ) {
    return _wxClipboardGetData( nativeHandle, data.nativeHandle );
  }

  bool setData( WxDataObject data ) {
    return _wxClipboardSetData( nativeHandle, data.nativeHandle );
  }

  bool isSupported( WxDataFormat format ) {
    return _wxClipboardIsSupported( nativeHandle, format.nativeHandle );
  }
}

// ------------------------- wxUILocale ----------------------

typedef _WxUILocaleUsesMetricSystemNative = Int32 Function( Pointer  );
typedef _WxUILocaleUsesMetricSystem = int Function( Pointer  );
late _WxUILocaleUsesMetricSystem _wxUILocaleUsesMetricSystem;

typedef _WxUILocaleUseDefaultNative = Bool Function( Pointer  );
typedef _WxUILocaleUseDefault = bool Function( Pointer  );
late _WxUILocaleUseDefault _wxUILocaleUseDefault;

typedef _WxUILocaleUseLocaleNameNative = Bool Function( Pointer, Pointer<Utf8>  );
typedef _WxUILocaleUseLocaleName = bool Function( Pointer, Pointer<Utf8>  );
late _WxUILocaleUseLocaleName _wxUILocaleUseLocaleName;

typedef _WxUILocaleIsSetNative = Bool Function( Pointer  );
typedef _WxUILocaleIsSet = bool Function( Pointer  );
late _WxUILocaleIsSet _wxUILocaleIsSet;

typedef _WxUILocaleGetSystemLocaleTagNative = Pointer<Utf8> Function( Pointer, Int32  );
typedef _WxUILocaleGetSystemLocaleTag = Pointer<Utf8> Function( Pointer, int  );
late _WxUILocaleGetSystemLocaleTag _wxUILocaleGetSystemLocaleTag;

typedef _WxUILocaleIsSupportedNative = Bool Function( Pointer  );
typedef _WxUILocaleIsSupported = bool Function( Pointer  );
late _WxUILocaleIsSupported _wxUILocaleIsSupported;

typedef _WxUILocaleIsDefaultNative = Bool Function( Pointer  );
typedef _WxUILocaleIsDefault = bool Function( Pointer  );
late _WxUILocaleIsDefault _wxUILocaleIsDefault;

typedef _WxUILocaleGetNameNative = Pointer<Utf8> Function( Pointer  );
typedef _WxUILocaleGetName = Pointer<Utf8> Function( Pointer  );
late _WxUILocaleGetName _wxUILocaleGetName;

typedef _WxUILocaleGetLocaleTagNative = Pointer<Utf8> Function( Pointer, Int32  );
typedef _WxUILocaleGetLocaleTag = Pointer<Utf8> Function( Pointer, int  );
late _WxUILocaleGetLocaleTag _wxUILocaleGetLocaleTag;

typedef _WxUILocaleGetInfoNative = Pointer<Utf8> Function( Pointer, Int32, Int32  );
typedef _WxUILocaleGetInfo = Pointer<Utf8> Function( Pointer, int, int  );
late _WxUILocaleGetInfo _wxUILocaleGetInfo;

typedef _WxUILocaleGetLocalizedNameNative = Pointer<Utf8> Function( Pointer, Int32, Int32  );
typedef _WxUILocaleGetLocalizedName = Pointer<Utf8> Function( Pointer, int, int  );
late _WxUILocaleGetLocalizedName _wxUILocaleGetLocalizedName;

typedef _WxUILocaleGetLayoutDirectionNative = Int32 Function( Pointer  );
typedef _WxUILocaleGetLayoutDirection = int Function( Pointer  );
late _WxUILocaleGetLayoutDirection _wxUILocaleGetLayoutDirection;

typedef _WxUILocaleCompareStringsNative = Int32 Function( Pointer, Pointer<Utf8>, Pointer<Utf8>, Int32  );
typedef _WxUILocaleCompareStrings = int Function( Pointer, Pointer<Utf8>, Pointer<Utf8>, int  );
late _WxUILocaleCompareStrings _wxUILocaleCompareStrings;

/// # Constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxLOCALE_CAT_NUMBER | 0 |
/// | wxLOCALE_CAT_DATE | 1 |
/// | wxLOCALE_CAT_MONEY | 2 |
/// | wxLOCALE_CAT_DEFAULT | 3 |
/// | wxLOCALE_THOUSANDS_SEP | 0 |
/// | wxLOCALE_DECIMAL_POINT | 1 |
/// | wxLOCALE_SHORT_DATE_FMT | 2 |
/// | wxLOCALE_LONG_DATE_FMT | 3 |
/// | wxLOCALE_DATE_TIME_FMT | 4 |
/// | wxLOCALE_TIME_FMT | 5 |
/// | wxLOCALE_NAME_LOCALE | 0 |
/// | wxLOCALE_NAME_LANGUAGE | 1 |
/// | wxLOCALE_NAME_COUNTRY | 2 |
/// | wxLOCALE_FORM_NATIVE | 0 |
/// | wxLOCALE_FORM_ENGLISH | 1 |
/// | wxLOCALE_TAGTYPE_DEFAULT | 0 |
/// | wxLOCALE_TAGTYPE_SYSTEM | 1 |
/// | wxLOCALE_TAGTYPE_BCP47 | 2 |
/// | wxLOCALE_TAGTYPE_MACOS | 3 |
/// | wxLOCALE_TAGTYPE_POSIX | 4 |
/// | wxLOCALE_TAGTYPE_WINDOWS | 5 |
/// | wxMEASUREMENT_UNKNOWN | 0 |
/// | wxMEASUREMENT_METRIC | 1 |
/// | wxMEASUREMENT_NON_METRIC | 2 |

const int wxLOCALE_CAT_NUMBER = 0;
const int wxLOCALE_CAT_DATE = 1;
const int wxLOCALE_CAT_MONEY = 2;
const int wxLOCALE_CAT_DEFAULT = 3;
const int wxLOCALE_THOUSANDS_SEP = 0;
const int wxLOCALE_DECIMAL_POINT = 1;
const int wxLOCALE_SHORT_DATE_FMT = 2;
const int wxLOCALE_LONG_DATE_FMT = 3;
const int wxLOCALE_DATE_TIME_FMT = 4;
const int wxLOCALE_TIME_FMT = 5;
const int wxLOCALE_NAME_LOCALE = 0;
const int wxLOCALE_NAME_LANGUAGE = 1;
const int wxLOCALE_NAME_COUNTRY = 2;
const int wxLOCALE_FORM_NATIVE = 0;
const int wxLOCALE_FORM_ENGLISH = 1;
const int wxLOCALE_TAGTYPE_DEFAULT = 0;
const int wxLOCALE_TAGTYPE_SYSTEM = 1;
const int wxLOCALE_TAGTYPE_BCP47 = 2;
const int wxLOCALE_TAGTYPE_MACOS = 3;
const int wxLOCALE_TAGTYPE_POSIX = 4;
const int wxLOCALE_TAGTYPE_WINDOWS = 5;
const int wxMEASUREMENT_UNKNOWN = 0;
const int wxMEASUREMENT_METRIC = 1;
const int wxMEASUREMENT_NON_METRIC = 2;

class WxUILocale extends WxClass {
  WxUILocale.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }

  int usesMetricSystem( ) {
    return _wxUILocaleUsesMetricSystem( nativeHandle  );
  }

  bool useDefault( ) {
    return _wxUILocaleUseDefault( nativeHandle  );
  }

  bool useLocaleName( String localeName ) {
    final localeNameUtf8 = localeName.toNativeUtf8();
    final result = _wxUILocaleUseLocaleName( nativeHandle, localeNameUtf8 );
    malloc.free( localeNameUtf8 );
    return result;
  }

  bool isSet( ) {
    return _wxUILocaleIsSet( nativeHandle  );
  }

  String getSystemLocaleTag( { int tagType = wxLOCALE_TAGTYPE_DEFAULT } ) {
    Pointer<Utf8> ptrReturn = _wxUILocaleGetSystemLocaleTag( nativeHandle, tagType );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  bool isSupported( ) {
    return _wxUILocaleIsSupported( nativeHandle  );
  }

  bool isDefault( ) {
    return _wxUILocaleIsDefault( nativeHandle  );
  }

  String getName( ) {
    Pointer<Utf8> ptrReturn = _wxUILocaleGetName( nativeHandle  );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  String getLocaleTag( { int tagType = wxLOCALE_TAGTYPE_DEFAULT } ) {
    Pointer<Utf8> ptrReturn = _wxUILocaleGetLocaleTag( nativeHandle, tagType );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  String getInfo( int index, { int cat = wxLOCALE_CAT_DEFAULT } ) {
    Pointer<Utf8> ptrReturn = _wxUILocaleGetInfo( nativeHandle, index, cat );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  String getLocalizedName( int name, int form ) {
    Pointer<Utf8> ptrReturn = _wxUILocaleGetLocalizedName( nativeHandle, name, form );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  int getLayoutDirection( ) {
    return _wxUILocaleGetLayoutDirection( nativeHandle  );
  }

  int compareStrings( String lhs, String rhs, { int flags = 0 } ) {
    final lhsUtf8 = lhs.toNativeUtf8();
    final rhsUtf8 = rhs.toNativeUtf8();
    final result = _wxUILocaleCompareStrings( nativeHandle, lhsUtf8, rhsUtf8, flags );
    malloc.free( lhsUtf8 );
    malloc.free( rhsUtf8 );
    return result;
  }
}

// ------------------------- wxSystemSettings ----------------------

typedef _WxSystemSettingsGetColourNative = Uint32 Function( Pointer, Int32  );
typedef _WxSystemSettingsGetColour = int Function( Pointer, int  );
late _WxSystemSettingsGetColour _wxSystemSettingsGetColour;

typedef _WxSystemSettingsGetFontNative = Pointer Function( Pointer, Int32  );
typedef _WxSystemSettingsGetFont = Pointer Function( Pointer, int  );
late _WxSystemSettingsGetFont _wxSystemSettingsGetFont;

typedef _WxSystemSettingsGetMetricNative = Int32 Function( Pointer, Int32  );
typedef _WxSystemSettingsGetMetric = int Function( Pointer, int  );
late _WxSystemSettingsGetMetric _wxSystemSettingsGetMetric;

typedef _WxSystemSettingsSelectLightDarkNative = Uint32 Function( Pointer, Uint32, Uint32  );
typedef _WxSystemSettingsSelectLightDark = int Function( Pointer, int, int  );
late _WxSystemSettingsSelectLightDark _wxSystemSettingsSelectLightDark;

/// # Constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxSYS_DEFAULT_GUI_FONT | 17 |
/// | wxSYS_COLOUR_WINDOW | 5 |
/// | wxSYS_COLOUR_WINDOWTEXT | 8 |
/// | wxSYS_COLOUR_HIGHLIGHT | 13 |
/// | wxSYS_COLOUR_HIGHLIGHTTEXT | 14 |
/// | wxSYS_COLOUR_BTNTEXT | 18 |
/// | wxSYS_COLOUR_LISTBOX | 25 |
/// | wxSYS_COLOUR_LISTBOXTEXT | 31 |
/// | wxSYS_COLOUR_LISTBOXHIGHLIGHTTEXT | 32 |
/// | wxSYS_COLOUR_LISTBOXHIGHLIGHT | 34 |
/// | wxSYS_COLOUR_GRIDLINES | 33 |
/// | wxSYS_MOUSE_BUTTONS | 1 |
/// | wxSYS_SCREEN_X | 21 |
/// | wxSYS_SCREEN_Y | 22 |

const int wxSYS_DEFAULT_GUI_FONT = 17;
const int wxSYS_COLOUR_WINDOW = 5;
const int wxSYS_COLOUR_WINDOWTEXT = 8;
const int wxSYS_COLOUR_HIGHLIGHT = 13;
const int wxSYS_COLOUR_HIGHLIGHTTEXT = 14;
const int wxSYS_COLOUR_BTNTEXT = 18;
const int wxSYS_COLOUR_LISTBOX = 25;
const int wxSYS_COLOUR_LISTBOXTEXT = 31;
const int wxSYS_COLOUR_LISTBOXHIGHLIGHTTEXT = 32;
const int wxSYS_COLOUR_LISTBOXHIGHLIGHT = 34;
const int wxSYS_COLOUR_GRIDLINES = 33;
const int wxSYS_MOUSE_BUTTONS = 1;
const int wxSYS_SCREEN_X = 21;
const int wxSYS_SCREEN_Y = 22;

class WxSystemSettings extends WxClass {
  WxSystemSettings.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }

  WxColour getColour( int colour ) {
    final int rgba = _wxSystemSettingsGetColour( nativeHandle, colour );
    return WxColour.fromRGBA( rgba );
  }

  WxFont getFont( { int font = wxSYS_DEFAULT_GUI_FONT } ) {
    final returnedNativeHandle = _wxSystemSettingsGetFont( nativeHandle, font );
    return WxFont.fromHandle( returnedNativeHandle );
  }

  int getMetric( int metric ) {
    return _wxSystemSettingsGetMetric( nativeHandle, metric );
  }

  WxColour selectLightDark( WxColour colForLight, WxColour colForDark ) {
    final int rgba = _wxSystemSettingsSelectLightDark( nativeHandle, colForLight.getRGBA(), colForDark.getRGBA() );
    return WxColour.fromRGBA( rgba );
  }
}

// ------------------------- wxStandardPaths ----------------------

typedef _WxStandardPathsGetExecutablePathNative = Pointer<Utf8> Function( Pointer  );
typedef _WxStandardPathsGetExecutablePath = Pointer<Utf8> Function( Pointer  );
late _WxStandardPathsGetExecutablePath _wxStandardPathsGetExecutablePath;

typedef _WxStandardPaths_getResourcesDirNative = Pointer<Utf8> Function( Pointer  );
typedef _WxStandardPaths_getResourcesDir = Pointer<Utf8> Function( Pointer  );
late _WxStandardPaths_getResourcesDir _wxStandardPaths_getResourcesDir;

typedef _WxStandardPathsGetConfigDirNative = Pointer<Utf8> Function( Pointer  );
typedef _WxStandardPathsGetConfigDir = Pointer<Utf8> Function( Pointer  );
late _WxStandardPathsGetConfigDir _wxStandardPathsGetConfigDir;

typedef _WxStandardPathsGetDocumentsDirNative = Pointer<Utf8> Function( Pointer  );
typedef _WxStandardPathsGetDocumentsDir = Pointer<Utf8> Function( Pointer  );
late _WxStandardPathsGetDocumentsDir _wxStandardPathsGetDocumentsDir;

typedef _WxStandardPathsGetTempDirNative = Pointer<Utf8> Function( Pointer  );
typedef _WxStandardPathsGetTempDir = Pointer<Utf8> Function( Pointer  );
late _WxStandardPathsGetTempDir _wxStandardPathsGetTempDir;

class WxStandardPaths extends WxClass {
  WxStandardPaths.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }

  String getResourcesDir( { bool useInstalledDirectory = false } )
  {
    if (!useInstalledDirectory)
    {
      String path = getExecutablePath();
      if (wxIsLinux()) {
        path = path.substring(0, path.lastIndexOf("/")+1 );
        path += "data/flutter_assets/lib/";
      } else 
      if (wxIsMac()) {
        path = path.substring(0, path.lastIndexOf("/")+1 ); // clip off exe filename
        path = path.substring(0, path.length-6 ); // clip off MacOS
        path += "Frameworks/App.framework/Resources/flutter_assets/lib/";
      } else 
      if (wxIsMSW()) {
        path = path.substring(0, path.lastIndexOf("\\")+1 );
        path += "data\\flutter_assets\\lib\\";
      } else {
        wxLogError( "no platform" );
      }
      return "${path}assets";
    }
    return _getResourcesDir();
  }

  String getExecutablePath( ) {
    Pointer<Utf8> ptrReturn = _wxStandardPathsGetExecutablePath( nativeHandle  );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  String _getResourcesDir( ) {
    Pointer<Utf8> ptrReturn = _wxStandardPaths_getResourcesDir( nativeHandle  );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  String getConfigDir( ) {
    Pointer<Utf8> ptrReturn = _wxStandardPathsGetConfigDir( nativeHandle  );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  String getDocumentsDir( ) {
    Pointer<Utf8> ptrReturn = _wxStandardPathsGetDocumentsDir( nativeHandle  );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }

  String getTempDir( ) {
    Pointer<Utf8> ptrReturn = _wxStandardPathsGetTempDir( nativeHandle  );
    final String textReturn = ptrReturn.toDartString();
    malloc.free( ptrReturn );
    return textReturn;
  }
}

// ------------------------- wxNativeTimer ----------------------

typedef _WxNativeTimerConstructorNative = Pointer Function(  );
typedef _WxNativeTimerConstructor = Pointer Function(  );
late _WxNativeTimerConstructor _wxNativeTimerConstructor;

typedef _WxNativeTimerConstructorWithOwnerNative = Pointer Function( Pointer, Int32  );
typedef _WxNativeTimerConstructorWithOwner = Pointer Function( Pointer, int  );
late _WxNativeTimerConstructorWithOwner _wxNativeTimerConstructorWithOwner;
typedef _WxNativeTimerSetOwnerNative = Void Function( Pointer, Pointer  );
typedef _WxNativeTimerSetOwner = void Function( Pointer, Pointer  );
late _WxNativeTimerSetOwner _wxNativeTimerSetOwner;

typedef _WxNativeTimerGetIdNative = Int32 Function( Pointer  );
typedef _WxNativeTimerGetId = int Function( Pointer  );
late _WxNativeTimerGetId _wxNativeTimerGetId;

typedef _WxNativeTimerGetIntervalNative = Int32 Function( Pointer  );
typedef _WxNativeTimerGetInterval = int Function( Pointer  );
late _WxNativeTimerGetInterval _wxNativeTimerGetInterval;

typedef _WxNativeTimerIsOneShotNative = Bool Function( Pointer  );
typedef _WxNativeTimerIsOneShot = bool Function( Pointer  );
late _WxNativeTimerIsOneShot _wxNativeTimerIsOneShot;

typedef _WxNativeTimerIsRunningNative = Bool Function( Pointer  );
typedef _WxNativeTimerIsRunning = bool Function( Pointer  );
late _WxNativeTimerIsRunning _wxNativeTimerIsRunning;

typedef _WxNativeTimerStartNative = Bool Function( Pointer, Int32, Bool  );
typedef _WxNativeTimerStart = bool Function( Pointer, int, bool  );
late _WxNativeTimerStart _wxNativeTimerStart;

typedef _WxNativeTimerStartOnceNative = Void Function( Pointer, Int32  );
typedef _WxNativeTimerStartOnce = void Function( Pointer, int  );
late _WxNativeTimerStartOnce _wxNativeTimerStartOnce;

typedef _WxNativeTimerStopNative = Void Function( Pointer  );
typedef _WxNativeTimerStop = void Function( Pointer  );
late _WxNativeTimerStop _wxNativeTimerStop;

class WxNativeTimer extends WxEvtHandler {
  WxNativeTimer( ) : super._defaultConstructor() {
    nativeHandle = _wxNativeTimerConstructor(  );
  }
  WxNativeTimer.fromHandle( Pointer handle ) : super._defaultConstructor() {
    nativeHandle = handle;
    ownsHandle = false;
  }
  WxNativeTimer.withOwner( WxEvtHandler owner, { int id = -1 } ) : super._defaultConstructor() {
    nativeHandle = _wxNativeTimerConstructorWithOwner( owner.nativeHandle, id );
  }

  void setOwner( WxEvtHandler owner ) {
    _wxNativeTimerSetOwner( nativeHandle, owner.nativeHandle );
  }

  int getId( ) {
    return _wxNativeTimerGetId( nativeHandle  );
  }

  int getInterval( ) {
    return _wxNativeTimerGetInterval( nativeHandle  );
  }

  bool isOneShot( ) {
    return _wxNativeTimerIsOneShot( nativeHandle  );
  }

  bool isRunning( ) {
    return _wxNativeTimerIsRunning( nativeHandle  );
  }

  bool start( { int milliseconds = -1, bool oneShot = false } ) {
    return _wxNativeTimerStart( nativeHandle, milliseconds, oneShot );
  }

  void startOnce( { int milliseconds = -1 } ) {
    _wxNativeTimerStartOnce( nativeHandle, milliseconds );
  }

  void stop( ) {
    _wxNativeTimerStop( nativeHandle  );
  }
}


void setupWxMisc( DynamicLibrary dylib )
{
  // ------------------------- wxDataFormat ----------------------

  final wxDataFormatConstructorPtr = dylib.lookup <NativeFunction<_WxDataFormatConstructorNative>>('wxDataFormatConstructor');
  _wxDataFormatConstructor = wxDataFormatConstructorPtr.asFunction<_WxDataFormatConstructor>();

  final wxDataFormatConstructorFromIdPtr = dylib.lookup <NativeFunction<_WxDataFormatConstructorFromIdNative>>('wxDataFormatConstructorFromId');
  _wxDataFormatConstructorFromId = wxDataFormatConstructorFromIdPtr.asFunction<_WxDataFormatConstructorFromId>();

  final wxDataFormatGetIdPtr = dylib.lookup <NativeFunction<_WxDataFormatGetIdNative>>('wxDataFormatGetId');
  _wxDataFormatGetId = wxDataFormatGetIdPtr.asFunction<_WxDataFormatGetId>();

  final wxDataFormatGetTypePtr = dylib.lookup <NativeFunction<_WxDataFormatGetTypeNative>>('wxDataFormatGetType');
  _wxDataFormatGetType = wxDataFormatGetTypePtr.asFunction<_WxDataFormatGetType>();

  // ------------------------- wxDataFormatArray ----------------------

  final wxDataFormatArrayConstructorPtr = dylib.lookup <NativeFunction<_WxDataFormatArrayConstructorNative>>('wxDataFormatArrayConstructor');
  _wxDataFormatArrayConstructor = wxDataFormatArrayConstructorPtr.asFunction<_WxDataFormatArrayConstructor>();

  final wxDataFormatArrayGetCountPtr = dylib.lookup <NativeFunction<_WxDataFormatArrayGetCountNative>>('wxDataFormatArrayGetCount');
  _wxDataFormatArrayGetCount = wxDataFormatArrayGetCountPtr.asFunction<_WxDataFormatArrayGetCount>();

  final wxDataFormatArrayGetFormatPtr = dylib.lookup <NativeFunction<_WxDataFormatArrayGetFormatNative>>('wxDataFormatArrayGetFormat');
  _wxDataFormatArrayGetFormat = wxDataFormatArrayGetFormatPtr.asFunction<_WxDataFormatArrayGetFormat>();

  // ------------------------- wxDataObject ----------------------

  final wxDataObject_getDataSizePtr = dylib.lookup <NativeFunction<_WxDataObject_getDataSizeNative>>('wxDataObject_getDataSize');
  _wxDataObject_getDataSize = wxDataObject_getDataSizePtr.asFunction<_WxDataObject_getDataSize>();

  final wxDataObject_getDataHerePtr = dylib.lookup <NativeFunction<_WxDataObject_getDataHereNative>>('wxDataObject_getDataHere');
  _wxDataObject_getDataHere = wxDataObject_getDataHerePtr.asFunction<_WxDataObject_getDataHere>();

  final wxDataObject_setDataPtr = dylib.lookup <NativeFunction<_WxDataObject_setDataNative>>('wxDataObject_setData');
  _wxDataObject_setData = wxDataObject_setDataPtr.asFunction<_WxDataObject_setData>();

  final wxDataObjectIsSupportedPtr = dylib.lookup <NativeFunction<_WxDataObjectIsSupportedNative>>('wxDataObjectIsSupported');
  _wxDataObjectIsSupported = wxDataObjectIsSupportedPtr.asFunction<_WxDataObjectIsSupported>();

  final wxDataObjectGetPreferredFormatPtr = dylib.lookup <NativeFunction<_WxDataObjectGetPreferredFormatNative>>('wxDataObjectGetPreferredFormat');
  _wxDataObjectGetPreferredFormat = wxDataObjectGetPreferredFormatPtr.asFunction<_WxDataObjectGetPreferredFormat>();

  // ------------------------- wxTextDataObject ----------------------

  final wxTextDataObjectConstructorPtr = dylib.lookup <NativeFunction<_WxTextDataObjectConstructorNative>>('wxTextDataObjectConstructor');
  _wxTextDataObjectConstructor = wxTextDataObjectConstructorPtr.asFunction<_WxTextDataObjectConstructor>();

  final wxTextDataObjectSetTextPtr = dylib.lookup <NativeFunction<_WxTextDataObjectSetTextNative>>('wxTextDataObjectSetText');
  _wxTextDataObjectSetText = wxTextDataObjectSetTextPtr.asFunction<_WxTextDataObjectSetText>();

  final wxTextDataObjectGetTextPtr = dylib.lookup <NativeFunction<_WxTextDataObjectGetTextNative>>('wxTextDataObjectGetText');
  _wxTextDataObjectGetText = wxTextDataObjectGetTextPtr.asFunction<_WxTextDataObjectGetText>();

  // ------------------------- wxFileDataObject ----------------------

  final wxFileDataObjectConstructorPtr = dylib.lookup <NativeFunction<_WxFileDataObjectConstructorNative>>('wxFileDataObjectConstructor');
  _wxFileDataObjectConstructor = wxFileDataObjectConstructorPtr.asFunction<_WxFileDataObjectConstructor>();

  final wxFileDataObjectAddFilePtr = dylib.lookup <NativeFunction<_WxFileDataObjectAddFileNative>>('wxFileDataObjectAddFile');
  _wxFileDataObjectAddFile = wxFileDataObjectAddFilePtr.asFunction<_WxFileDataObjectAddFile>();

  final wxFileDataObjectGetFilenamesPtr = dylib.lookup <NativeFunction<_WxFileDataObjectGetFilenamesNative>>('wxFileDataObjectGetFilenames');
  _wxFileDataObjectGetFilenames = wxFileDataObjectGetFilenamesPtr.asFunction<_WxFileDataObjectGetFilenames>();

  // ------------------------- wxBitmapDataObject ----------------------

  final wxBitmapDataObjectConstructorPtr = dylib.lookup <NativeFunction<_WxBitmapDataObjectConstructorNative>>('wxBitmapDataObjectConstructor');
  _wxBitmapDataObjectConstructor = wxBitmapDataObjectConstructorPtr.asFunction<_WxBitmapDataObjectConstructor>();

  final wxBitmapDataObjectSetBitmapPtr = dylib.lookup <NativeFunction<_WxBitmapDataObjectSetBitmapNative>>('wxBitmapDataObjectSetBitmap');
  _wxBitmapDataObjectSetBitmap = wxBitmapDataObjectSetBitmapPtr.asFunction<_WxBitmapDataObjectSetBitmap>();

  final wxBitmapDataObjectGetBitmapPtr = dylib.lookup <NativeFunction<_WxBitmapDataObjectGetBitmapNative>>('wxBitmapDataObjectGetBitmap');
  _wxBitmapDataObjectGetBitmap = wxBitmapDataObjectGetBitmapPtr.asFunction<_WxBitmapDataObjectGetBitmap>();

  // ------------------------- wxCustomDataObject ----------------------

  final wxCustomDataObjectConstructorPtr = dylib.lookup <NativeFunction<_WxCustomDataObjectConstructorNative>>('wxCustomDataObjectConstructor');
  _wxCustomDataObjectConstructor = wxCustomDataObjectConstructorPtr.asFunction<_WxCustomDataObjectConstructor>();

  final wxCustomDataObjectGetFormatPtr = dylib.lookup <NativeFunction<_WxCustomDataObjectGetFormatNative>>('wxCustomDataObjectGetFormat');
  _wxCustomDataObjectGetFormat = wxCustomDataObjectGetFormatPtr.asFunction<_WxCustomDataObjectGetFormat>();

  final wxCustomDataObjectGetSizePtr = dylib.lookup <NativeFunction<_WxCustomDataObjectGetSizeNative>>('wxCustomDataObjectGetSize');
  _wxCustomDataObjectGetSize = wxCustomDataObjectGetSizePtr.asFunction<_WxCustomDataObjectGetSize>();

  // ------------------------- wxHTMLDataObject ----------------------

  final wxHTMLDataObjectConstructorPtr = dylib.lookup <NativeFunction<_WxHTMLDataObjectConstructorNative>>('wxHTMLDataObjectConstructor');
  _wxHTMLDataObjectConstructor = wxHTMLDataObjectConstructorPtr.asFunction<_WxHTMLDataObjectConstructor>();

  final wxHTMLDataObjectSetHTMLPtr = dylib.lookup <NativeFunction<_WxHTMLDataObjectSetHTMLNative>>('wxHTMLDataObjectSetHTML');
  _wxHTMLDataObjectSetHTML = wxHTMLDataObjectSetHTMLPtr.asFunction<_WxHTMLDataObjectSetHTML>();

  final wxHTMLDataObjectGetHTMLPtr = dylib.lookup <NativeFunction<_WxHTMLDataObjectGetHTMLNative>>('wxHTMLDataObjectGetHTML');
  _wxHTMLDataObjectGetHTML = wxHTMLDataObjectGetHTMLPtr.asFunction<_WxHTMLDataObjectGetHTML>();

  // ------------------------- wxDataObjectComposite ----------------------

  final wxDataObjectCompositeConstructorPtr = dylib.lookup <NativeFunction<_WxDataObjectCompositeConstructorNative>>('wxDataObjectCompositeConstructor');
  _wxDataObjectCompositeConstructor = wxDataObjectCompositeConstructorPtr.asFunction<_WxDataObjectCompositeConstructor>();

  final wxDataObjectComposite_addPtr = dylib.lookup <NativeFunction<_WxDataObjectComposite_addNative>>('wxDataObjectComposite_add');
  _wxDataObjectComposite_add = wxDataObjectComposite_addPtr.asFunction<_WxDataObjectComposite_add>();

  final wxDataObjectCompositeGetReceivedFormatPtr = dylib.lookup <NativeFunction<_WxDataObjectCompositeGetReceivedFormatNative>>('wxDataObjectCompositeGetReceivedFormat');
  _wxDataObjectCompositeGetReceivedFormat = wxDataObjectCompositeGetReceivedFormatPtr.asFunction<_WxDataObjectCompositeGetReceivedFormat>();

  // ------------------------- wxDropSource ----------------------

  final wxDropSourceConstructorPtr = dylib.lookup <NativeFunction<_WxDropSourceConstructorNative>>('wxDropSourceConstructor');
  _wxDropSourceConstructor = wxDropSourceConstructorPtr.asFunction<_WxDropSourceConstructor>();

  final wxDropSource_doDragDropSyncPtr = dylib.lookup <NativeFunction<_WxDropSource_doDragDropSyncNative>>('wxDropSource_doDragDropSync');
  _wxDropSource_doDragDropSync = wxDropSource_doDragDropSyncPtr.asFunction<_WxDropSource_doDragDropSync>();

  // ------------------------- wxDropTarget ----------------------

  final wxDropTargetConstructorPtr = dylib.lookup <NativeFunction<_WxDropTargetConstructorNative>>('wxDropTargetConstructor');
  _wxDropTargetConstructor = wxDropTargetConstructorPtr.asFunction<_WxDropTargetConstructor>();

  final wxDropTargetGetDataPtr = dylib.lookup <NativeFunction<_WxDropTargetGetDataNative>>('wxDropTargetGetData');
  _wxDropTargetGetData = wxDropTargetGetDataPtr.asFunction<_WxDropTargetGetData>();

  final wxDropTargetSetDefaultActionPtr = dylib.lookup <NativeFunction<_WxDropTargetSetDefaultActionNative>>('wxDropTargetSetDefaultAction');
  _wxDropTargetSetDefaultAction = wxDropTargetSetDefaultActionPtr.asFunction<_WxDropTargetSetDefaultAction>();

  // ------------------------- wxClipboard ----------------------

  final wxClipboardOpenPtr = dylib.lookup <NativeFunction<_WxClipboardOpenNative>>('wxClipboardOpen');
  _wxClipboardOpen = wxClipboardOpenPtr.asFunction<_WxClipboardOpen>();

  final wxClipboardFlushPtr = dylib.lookup <NativeFunction<_WxClipboardFlushNative>>('wxClipboardFlush');
  _wxClipboardFlush = wxClipboardFlushPtr.asFunction<_WxClipboardFlush>();

  final wxClipboardClosePtr = dylib.lookup <NativeFunction<_WxClipboardCloseNative>>('wxClipboardClose');
  _wxClipboardClose = wxClipboardClosePtr.asFunction<_WxClipboardClose>();

  final wxClipboardClearPtr = dylib.lookup <NativeFunction<_WxClipboardClearNative>>('wxClipboardClear');
  _wxClipboardClear = wxClipboardClearPtr.asFunction<_WxClipboardClear>();

  final wxClipboardGetDataPtr = dylib.lookup <NativeFunction<_WxClipboardGetDataNative>>('wxClipboardGetData');
  _wxClipboardGetData = wxClipboardGetDataPtr.asFunction<_WxClipboardGetData>();

  final wxClipboardSetDataPtr = dylib.lookup <NativeFunction<_WxClipboardSetDataNative>>('wxClipboardSetData');
  _wxClipboardSetData = wxClipboardSetDataPtr.asFunction<_WxClipboardSetData>();

  final wxClipboardIsSupportedPtr = dylib.lookup <NativeFunction<_WxClipboardIsSupportedNative>>('wxClipboardIsSupported');
  _wxClipboardIsSupported = wxClipboardIsSupportedPtr.asFunction<_WxClipboardIsSupported>();

  // ------------------------- wxUILocale ----------------------

  final wxUILocaleUsesMetricSystemPtr = dylib.lookup <NativeFunction<_WxUILocaleUsesMetricSystemNative>>('wxUILocaleUsesMetricSystem');
  _wxUILocaleUsesMetricSystem = wxUILocaleUsesMetricSystemPtr.asFunction<_WxUILocaleUsesMetricSystem>();

  final wxUILocaleUseDefaultPtr = dylib.lookup <NativeFunction<_WxUILocaleUseDefaultNative>>('wxUILocaleUseDefault');
  _wxUILocaleUseDefault = wxUILocaleUseDefaultPtr.asFunction<_WxUILocaleUseDefault>();

  final wxUILocaleUseLocaleNamePtr = dylib.lookup <NativeFunction<_WxUILocaleUseLocaleNameNative>>('wxUILocaleUseLocaleName');
  _wxUILocaleUseLocaleName = wxUILocaleUseLocaleNamePtr.asFunction<_WxUILocaleUseLocaleName>();

  final wxUILocaleIsSetPtr = dylib.lookup <NativeFunction<_WxUILocaleIsSetNative>>('wxUILocaleIsSet');
  _wxUILocaleIsSet = wxUILocaleIsSetPtr.asFunction<_WxUILocaleIsSet>();

  final wxUILocaleGetSystemLocaleTagPtr = dylib.lookup <NativeFunction<_WxUILocaleGetSystemLocaleTagNative>>('wxUILocaleGetSystemLocaleTag');
  _wxUILocaleGetSystemLocaleTag = wxUILocaleGetSystemLocaleTagPtr.asFunction<_WxUILocaleGetSystemLocaleTag>();

  final wxUILocaleIsSupportedPtr = dylib.lookup <NativeFunction<_WxUILocaleIsSupportedNative>>('wxUILocaleIsSupported');
  _wxUILocaleIsSupported = wxUILocaleIsSupportedPtr.asFunction<_WxUILocaleIsSupported>();

  final wxUILocaleIsDefaultPtr = dylib.lookup <NativeFunction<_WxUILocaleIsDefaultNative>>('wxUILocaleIsDefault');
  _wxUILocaleIsDefault = wxUILocaleIsDefaultPtr.asFunction<_WxUILocaleIsDefault>();

  final wxUILocaleGetNamePtr = dylib.lookup <NativeFunction<_WxUILocaleGetNameNative>>('wxUILocaleGetName');
  _wxUILocaleGetName = wxUILocaleGetNamePtr.asFunction<_WxUILocaleGetName>();

  final wxUILocaleGetLocaleTagPtr = dylib.lookup <NativeFunction<_WxUILocaleGetLocaleTagNative>>('wxUILocaleGetLocaleTag');
  _wxUILocaleGetLocaleTag = wxUILocaleGetLocaleTagPtr.asFunction<_WxUILocaleGetLocaleTag>();

  final wxUILocaleGetInfoPtr = dylib.lookup <NativeFunction<_WxUILocaleGetInfoNative>>('wxUILocaleGetInfo');
  _wxUILocaleGetInfo = wxUILocaleGetInfoPtr.asFunction<_WxUILocaleGetInfo>();

  final wxUILocaleGetLocalizedNamePtr = dylib.lookup <NativeFunction<_WxUILocaleGetLocalizedNameNative>>('wxUILocaleGetLocalizedName');
  _wxUILocaleGetLocalizedName = wxUILocaleGetLocalizedNamePtr.asFunction<_WxUILocaleGetLocalizedName>();

  final wxUILocaleGetLayoutDirectionPtr = dylib.lookup <NativeFunction<_WxUILocaleGetLayoutDirectionNative>>('wxUILocaleGetLayoutDirection');
  _wxUILocaleGetLayoutDirection = wxUILocaleGetLayoutDirectionPtr.asFunction<_WxUILocaleGetLayoutDirection>();

  final wxUILocaleCompareStringsPtr = dylib.lookup <NativeFunction<_WxUILocaleCompareStringsNative>>('wxUILocaleCompareStrings');
  _wxUILocaleCompareStrings = wxUILocaleCompareStringsPtr.asFunction<_WxUILocaleCompareStrings>();

  // ------------------------- wxSystemSettings ----------------------

  final wxSystemSettingsGetColourPtr = dylib.lookup <NativeFunction<_WxSystemSettingsGetColourNative>>('wxSystemSettingsGetColour');
  _wxSystemSettingsGetColour = wxSystemSettingsGetColourPtr.asFunction<_WxSystemSettingsGetColour>();

  final wxSystemSettingsGetFontPtr = dylib.lookup <NativeFunction<_WxSystemSettingsGetFontNative>>('wxSystemSettingsGetFont');
  _wxSystemSettingsGetFont = wxSystemSettingsGetFontPtr.asFunction<_WxSystemSettingsGetFont>();

  final wxSystemSettingsGetMetricPtr = dylib.lookup <NativeFunction<_WxSystemSettingsGetMetricNative>>('wxSystemSettingsGetMetric');
  _wxSystemSettingsGetMetric = wxSystemSettingsGetMetricPtr.asFunction<_WxSystemSettingsGetMetric>();

  final wxSystemSettingsSelectLightDarkPtr = dylib.lookup <NativeFunction<_WxSystemSettingsSelectLightDarkNative>>('wxSystemSettingsSelectLightDark');
  _wxSystemSettingsSelectLightDark = wxSystemSettingsSelectLightDarkPtr.asFunction<_WxSystemSettingsSelectLightDark>();

  // ------------------------- wxStandardPaths ----------------------

  final wxStandardPathsGetExecutablePathPtr = dylib.lookup <NativeFunction<_WxStandardPathsGetExecutablePathNative>>('wxStandardPathsGetExecutablePath');
  _wxStandardPathsGetExecutablePath = wxStandardPathsGetExecutablePathPtr.asFunction<_WxStandardPathsGetExecutablePath>();

  final wxStandardPaths_getResourcesDirPtr = dylib.lookup <NativeFunction<_WxStandardPaths_getResourcesDirNative>>('wxStandardPaths_getResourcesDir');
  _wxStandardPaths_getResourcesDir = wxStandardPaths_getResourcesDirPtr.asFunction<_WxStandardPaths_getResourcesDir>();

  final wxStandardPathsGetConfigDirPtr = dylib.lookup <NativeFunction<_WxStandardPathsGetConfigDirNative>>('wxStandardPathsGetConfigDir');
  _wxStandardPathsGetConfigDir = wxStandardPathsGetConfigDirPtr.asFunction<_WxStandardPathsGetConfigDir>();

  final wxStandardPathsGetDocumentsDirPtr = dylib.lookup <NativeFunction<_WxStandardPathsGetDocumentsDirNative>>('wxStandardPathsGetDocumentsDir');
  _wxStandardPathsGetDocumentsDir = wxStandardPathsGetDocumentsDirPtr.asFunction<_WxStandardPathsGetDocumentsDir>();

  final wxStandardPathsGetTempDirPtr = dylib.lookup <NativeFunction<_WxStandardPathsGetTempDirNative>>('wxStandardPathsGetTempDir');
  _wxStandardPathsGetTempDir = wxStandardPathsGetTempDirPtr.asFunction<_WxStandardPathsGetTempDir>();

  // ------------------------- wxNativeTimer ----------------------

  final wxNativeTimerConstructorPtr = dylib.lookup <NativeFunction<_WxNativeTimerConstructorNative>>('wxNativeTimerConstructor');
  _wxNativeTimerConstructor = wxNativeTimerConstructorPtr.asFunction<_WxNativeTimerConstructor>();

  final wxNativeTimerConstructorWithOwnerPtr = dylib.lookup <NativeFunction<_WxNativeTimerConstructorWithOwnerNative>>('wxNativeTimerConstructorWithOwner');
  _wxNativeTimerConstructorWithOwner = wxNativeTimerConstructorWithOwnerPtr.asFunction<_WxNativeTimerConstructorWithOwner>();

  final wxNativeTimerSetOwnerPtr = dylib.lookup <NativeFunction<_WxNativeTimerSetOwnerNative>>('wxNativeTimerSetOwner');
  _wxNativeTimerSetOwner = wxNativeTimerSetOwnerPtr.asFunction<_WxNativeTimerSetOwner>();

  final wxNativeTimerGetIdPtr = dylib.lookup <NativeFunction<_WxNativeTimerGetIdNative>>('wxNativeTimerGetId');
  _wxNativeTimerGetId = wxNativeTimerGetIdPtr.asFunction<_WxNativeTimerGetId>();

  final wxNativeTimerGetIntervalPtr = dylib.lookup <NativeFunction<_WxNativeTimerGetIntervalNative>>('wxNativeTimerGetInterval');
  _wxNativeTimerGetInterval = wxNativeTimerGetIntervalPtr.asFunction<_WxNativeTimerGetInterval>();

  final wxNativeTimerIsOneShotPtr = dylib.lookup <NativeFunction<_WxNativeTimerIsOneShotNative>>('wxNativeTimerIsOneShot');
  _wxNativeTimerIsOneShot = wxNativeTimerIsOneShotPtr.asFunction<_WxNativeTimerIsOneShot>();

  final wxNativeTimerIsRunningPtr = dylib.lookup <NativeFunction<_WxNativeTimerIsRunningNative>>('wxNativeTimerIsRunning');
  _wxNativeTimerIsRunning = wxNativeTimerIsRunningPtr.asFunction<_WxNativeTimerIsRunning>();

  final wxNativeTimerStartPtr = dylib.lookup <NativeFunction<_WxNativeTimerStartNative>>('wxNativeTimerStart');
  _wxNativeTimerStart = wxNativeTimerStartPtr.asFunction<_WxNativeTimerStart>();

  final wxNativeTimerStartOncePtr = dylib.lookup <NativeFunction<_WxNativeTimerStartOnceNative>>('wxNativeTimerStartOnce');
  _wxNativeTimerStartOnce = wxNativeTimerStartOncePtr.asFunction<_WxNativeTimerStartOnce>();

  final wxNativeTimerStopPtr = dylib.lookup <NativeFunction<_WxNativeTimerStopNative>>('wxNativeTimerStop');
  _wxNativeTimerStop = wxNativeTimerStopPtr.asFunction<_WxNativeTimerStop>();

}

void releaseWxMisc()
{
}
