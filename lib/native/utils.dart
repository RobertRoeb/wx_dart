// -------------------------------------------------------------
// Purpose:     Dart bindings for wxWidgets
// Author:      Robert Roebling
// Modified by:
// Created:     07/01/2025
// Copyright:   (c) Robert Roebling
// Licence:     wxWindows licence 3.1
// -------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------ Operating system -----------------

bool wxUsesNative() {
   return true;
}

bool wxUsesFlutter() {
   return false;
}

bool wxUsesHTML() {
   return false;
}

bool wxIsWeb() {
  return false;
}

bool wxIsLinux() {
  return Platform.isLinux;
}

bool wxIsMac() {
  return Platform.isMacOS;
}

bool wxIsMSW() {
  return Platform.isWindows;
}

bool wxIsAndroid() {
  return false;
}

bool wxIsIOS() {
  return Platform.isIOS;
}

// ------------------------ wxTimer ---------------------------

class WxTimer extends WxNativeTimer {
  WxTimer( ) : super()
  {
    bindTimerEvent( (_)=>notify() );
  }

  /// As in wxDart Flutter and wxDart Web, [notify] is called first and then
  /// the timer event is sent to [owner].
  ///
  /// The native timer belongs to this object, not to [owner]: wxWidgets
  /// would otherwise send the event directly to [owner], and [notify] of a
  /// derived class would never be called.
  WxTimer.withOwner( WxEvtHandler owner, { int id = -1 } ) : _ownerOfTimer = owner, _idOfTimer = id, super()
  {
    bindTimerEvent( (event) {
      notify();
      final owner = _ownerOfTimer;
      if (owner != null) {
        wxTimerEventHandlerList[owner.nativeHandle]?.call( event );
      }
    } );
  }

  WxEvtHandler? _ownerOfTimer;
  int _idOfTimer = -1;

  /// Sets the [WxEvtHandler] to which the timer event will get sent
  @override
  void setOwner( WxEvtHandler owner ) {
    _ownerOfTimer = owner;
  }

  /// Returns the ID given in the constructor (only relevant when using events)
  @override
  int getId() {
    return _idOfTimer;
  }

  void notify() {
  }
}

// ----------------- WxFont.addPrivate ------------------

typedef _WxFontAddPrivateFontNative = Bool Function( Pointer<Utf8> );
typedef _WxFontAddPrivateFont = bool Function( Pointer<Utf8> );
late _WxFontAddPrivateFont _wxFontAddPrivateFont;

// -------------------- wxClipboard -----------------------

typedef _WxClipboardGetNative = Pointer Function();
typedef _WxClipboardGet = Pointer Function();
late _WxClipboardGet _wxClipboardGet;


WxClipboard wxGetClipboard() {
  final handle = _wxClipboardGet();
  return WxClipboard.fromHandle( handle );
}

// -------------------- wxUILocale -----------------------

typedef _WxUILocaleGetNative = Pointer Function();
typedef _WxUILocaleGet = Pointer Function();
late _WxUILocaleGet _wxUILocaleGet;

const int wxLayout_Default = 0;
const int wxLayout_LeftToRight = 1;
const int wxLayout_RightToLeft = 2;
const int wxCompare_CaseSensitive = 0;
const int wxCompare_CaseInsensitive = 1;

WxUILocale wxGetUILocale() {
  final handle = _wxUILocaleGet();
  return WxUILocale.fromHandle( handle );
}

// -------------------- wxSystemSettings -----------------------

typedef _WxSystemSettingsConstructorNative = Pointer Function();
typedef _WxSystemSettingsConstructor = Pointer Function();
late _WxSystemSettingsConstructor _wxSystemSettingsConstructor;

WxSystemSettings? _theSystemSettings;

WxSystemSettings wxGetSystemSettings() {
  if (_theSystemSettings != null) {
    return _theSystemSettings!;
  }

  _theSystemSettings = WxSystemSettings.fromHandle( _wxSystemSettingsConstructor() );
  return _theSystemSettings!;
}

// -------------------- wxStandardPaths -----------------------

typedef _WxStandardPathsConstructorNative = Pointer Function();
typedef _WxStandardPathsConstructor = Pointer Function();
late _WxStandardPathsConstructor _wxStandardPathsConstructor;

WxStandardPaths? _theStandardPaths;

WxStandardPaths wxGetStandardPaths() {
  if (_theStandardPaths != null) {
    return _theStandardPaths!;
  }

  _theStandardPaths = WxStandardPaths.fromHandle( _wxStandardPathsConstructor() );
  return _theStandardPaths!;
}

String _wxConvertToAssetPath( String path )
{
  if (wxIsMSW()) {
    path.replaceAll("/", "\\");
    path = "${wxGetStandardPaths().getResourcesDir()}\\$path";
  } else {
    path = "${wxGetStandardPaths().getResourcesDir()}/$path";
  }
  return path;
}

// ------------------ wxLoadRGBAFromResource -------------------

void _wxLoadRGBAFromResourceSync( String assetPath, void Function( Uint8List rgba, int width, int height ) returnRGBA,
 { int format = wxBITMAP_TYPE_PNG } )
{
  final image = WxImage.fromFile( assetPath, format );
  if (!image.isOk()) {
    wxLogError( "Could not decode image $assetPath" );
    return;
  }
  returnRGBA( image.getRGBA(), image.getWidth(), image.getHeight() );
}

void _wxLoadRGBAFromResourceAsync( String assetPath, void Function( Uint8List rgba, int width, int height ) returnRGBA,
 { int format = wxBITMAP_TYPE_PNG } ) async
{
  // give scheduler a chance to postpone
  await Future.delayed( const Duration( milliseconds: 0 ));

  final image = WxImage.fromFile( assetPath, format );
  if (!image.isOk()) {
    wxLogError( "Could not decode image $assetPath" );
    return;
  }
  returnRGBA( image.getRGBA(), image.getWidth(), image.getHeight() );
}

void wxLoadRGBAFromResource( String filename, void Function( Uint8List rgba, int width, int height ) returnRGBA,
 { int format = wxBITMAP_TYPE_PNG, String subdir = "" } )
{
    String assetPath = wxGetStandardPaths().getResourcesDir();
    if (wxIsMSW()) {
      if (subdir.isEmpty) {
        assetPath += "\\$filename";
      } else {
        assetPath += "\\$subdir\\$filename";
      }
    } else {
      if (subdir.isEmpty) {
        assetPath += "/$filename";
      } else {
        assetPath += "/$subdir/$filename";
      }
    }
    final file = File(assetPath);
    if (file.existsSync()) {
      _wxLoadRGBAFromResourceAsync( assetPath, returnRGBA, format: format );
      return;
    }

    // the above code assumes we are installed on the final machine
    // below is testing locally in the assets folder

    if (wxIsMac()) {
      assetPath = wxGetStandardPaths().getExecutablePath();
      assetPath = assetPath.substring(0, assetPath.lastIndexOf("/")+1 ); // clip off exe filename
      assetPath = assetPath.substring(0, assetPath.length-6 ); // clip off MacOS/
      assetPath += 'Frameworks/App.framework/Resources/flutter_assets/lib/assets';
      if (subdir.isEmpty) {
        assetPath += "/$filename";
      } else {
        assetPath += "/$subdir/$filename";
      }
      final localFile = File(assetPath);
      if (localFile.existsSync()) {
        _wxLoadRGBAFromResourceAsync( assetPath, returnRGBA, format: format );
        return;
      }
    } else 
    if (wxIsLinux()) {
      assetPath = wxGetStandardPaths().getExecutablePath();
      assetPath = assetPath.substring(0, assetPath.lastIndexOf("/")+1 ); // clip off exe filename
      assetPath += 'data/flutter_assets/lib/assets';
      if (subdir.isEmpty) {
        assetPath += "/$filename";
      } else {
        assetPath += "/$subdir/$filename";
      }
      final localFile = File(assetPath);
      if (localFile.existsSync()) {
        _wxLoadRGBAFromResourceAsync( assetPath, returnRGBA, format: format );
        return;
      }
    } else 
    if (wxIsMSW()) {
      assetPath = wxGetStandardPaths().getExecutablePath();
      assetPath = assetPath.substring(0, assetPath.lastIndexOf("\\")+1 ); // clip off exe filename
      assetPath += 'data/flutter_assets/lib/assets';
      if (subdir.isEmpty) {
        assetPath += "\\$filename";
      } else {
        assetPath += "\\$subdir\\$filename";
      }
      final localFile = File(assetPath);
      if (localFile.existsSync()) {
        _wxLoadRGBAFromResourceAsync( assetPath, returnRGBA, format: format );
        return;
      }
    }
    wxLogError( "Resource file $filename not found" );
}


// ------------------ wxLoadBitmapFromData -------------------

Future<WxBitmap?> wxLoadBitmapFromData( Uint8List data ) async
{
  // wxImage reads from a file here, there is no binding for streams
  final folder = await Directory.systemTemp.createTemp( 'wxdart' );
  try {
    final file = File( '${folder.path}${Platform.pathSeparator}image' );
    await file.writeAsBytes( data );
    final image = WxImage.fromFile( file.path, wxBITMAP_TYPE_ANY );
    return image.isOk() ? WxBitmap.fromImage( image ) : null;
  } on FileSystemException {
    return null;
  } finally {
    await folder.delete( recursive: true );
  }
}

// ------------------ wxLoadImageFromResource -------------------

void _wxLoadImageFromResourceSync( String assetPath, void Function( WxImage image ) returnImage, { int format = wxBITMAP_TYPE_PNG } ) 
{
      final image = WxImage.fromFile( assetPath, format );
      
      if (!image.isOk()) {
        wxLogError( "Could not decode image $assetPath" );
        return;
      }
      returnImage( image );
}

void _wxLoadImageFromResourceAsync( String assetPath, void Function( WxImage image ) returnImage, { int format = wxBITMAP_TYPE_PNG } ) async
{
  // give scheduler a chance to postpone
  await Future.delayed( const Duration( milliseconds: 0 ));

  final image = WxImage.fromFile( assetPath, format );
  if (!image.isOk()) {
    wxLogError( "Could not decode image $assetPath" );
    return;
  }
  returnImage( image );
}

void wxLoadImageFromResource( String filename, void Function( WxImage image ) returnImage, { int format = wxBITMAP_TYPE_PNG, String subdir = "" } ) 
{
    String assetPath = wxGetStandardPaths().getResourcesDir();
    if (wxIsMSW()) {
      if (subdir.isEmpty) {
        assetPath += "\\$filename";
      } else {
        assetPath += "\\$subdir\\$filename";
      }
    } else {
      if (subdir.isEmpty) {
        assetPath += "/$filename";
      } else {
        assetPath += "/$subdir/$filename";
      }
    }
    final file = File(assetPath);
    if (file.existsSync()) {
      _wxLoadImageFromResourceAsync( assetPath, returnImage, format: format );
      return;
    }

    // the above code assumes we are installed on the final machine
    // below is testing the locally in the assets folder

    if (wxIsMac()) {
      assetPath = wxGetStandardPaths().getExecutablePath();
      assetPath = assetPath.substring(0, assetPath.lastIndexOf("/")+1 ); // clip off exe filename
      assetPath = assetPath.substring(0, assetPath.length-6 ); // clip off MacOS/
      assetPath += 'Frameworks/App.framework/Resources/flutter_assets/lib/assets';
      if (subdir.isEmpty) {
        assetPath += "/$filename";
      } else {
        assetPath += "/$subdir/$filename";
      }
      final localFile = File(assetPath);
      if (localFile.existsSync()) {
        _wxLoadImageFromResourceAsync( assetPath, returnImage, format: format );
        return;
      }
    } else 
    if (wxIsLinux()) {
      assetPath = wxGetStandardPaths().getExecutablePath();
      assetPath = assetPath.substring(0, assetPath.lastIndexOf("/")+1 );   // clip off exe filename
      assetPath += 'data/flutter_assets/lib/assets';
      if (subdir.isEmpty) {
        assetPath += "/$filename";
      } else {
        assetPath += "/$subdir/$filename";
      }
      final localFile = File(assetPath);
      if (localFile.existsSync()) {
        _wxLoadImageFromResourceAsync( assetPath, returnImage, format: format );
        return;
      }
    } else 
    if (wxIsMSW()) {
      assetPath = wxGetStandardPaths().getExecutablePath();
      assetPath = assetPath.substring(0, assetPath.lastIndexOf("\\")+1 ); // clip off exe filename
      assetPath += 'data/flutter_assets/lib/assets';
      if (subdir.isEmpty) {
        assetPath += "\\$filename";
      } else {
        assetPath += "\\$subdir\\$filename";
      }
      final localFile = File(assetPath);
      if (localFile.existsSync()) {
        _wxLoadImageFromResourceAsync( assetPath, returnImage, format: format );
        return;
      }
    }
    wxLogError( "Resource file $filename not found" );
}

// ------------------ wxLoadStringFromResource -------------------

void wxLoadStringFromResource( String filename, void Function( String data ) returnString, { String subdir = "" } ) 
{
    String assetPath = wxGetStandardPaths().getResourcesDir();
    if (wxIsMSW()) {
      if (subdir.isEmpty) {
        assetPath += "\\$filename";
      } else {
        assetPath += "\\$subdir\\$filename";
      }
    } else {
      if (subdir.isEmpty) {
        assetPath += "/$filename";
      } else {
        assetPath += "/$subdir/$filename";
      }
    }
    final file = File(assetPath);
    if (file.existsSync()) {
      // returnString( file.readAsStringSync() );
      file.readAsString().then( (str) {
        returnString( str );
      } );
      return;
    }

    // the above code assumes we are installed on the final machine
    // below is testing the locally in the assets folder

    if (wxIsMac()) {
      assetPath = wxGetStandardPaths().getExecutablePath();
      assetPath = assetPath.substring(0, assetPath.lastIndexOf("/")+1 ); // clip off exe filename
      assetPath = assetPath.substring(0, assetPath.length-6 ); // clip off MacOS/
      assetPath += 'Frameworks/App.framework/Resources/flutter_assets/lib/assets';
      if (subdir.isEmpty) {
        assetPath += "/$filename";
      } else {
        assetPath += "/$subdir/$filename";
      } 
      final localFile = File(assetPath);
      if (localFile.existsSync()) {
        localFile.readAsString().then( (str) {
          returnString( str );
        } );
        return;
      }
    } else
    if (wxIsLinux()) {
      assetPath = wxGetStandardPaths().getExecutablePath();
      assetPath = assetPath.substring(0, assetPath.lastIndexOf("/")+1 ); // clip off exe filename
      assetPath += 'data/flutter_assets/lib/assets';
      if (subdir.isEmpty) {
        assetPath += "/$filename";
      } else {
        assetPath += "/$subdir/$filename";
      }
      final localFile = File(assetPath);
      if (localFile.existsSync()) {
        localFile.readAsString().then( (str) {
          returnString( str );
        } );
        return;
      }
    } else 
    if (wxIsMSW()) {
      assetPath = wxGetStandardPaths().getExecutablePath();
      assetPath = assetPath.substring(0, assetPath.lastIndexOf("\\")+1 ); // clip off exe filename
      assetPath += 'data/flutter_assets/lib/assets';
      if (subdir.isEmpty) {
        assetPath += "\\$filename";
      } else {
        assetPath += "\\$subdir\\$filename";
      }
      final localFile = File(assetPath);
      if (localFile.existsSync()) {
        // returnString( file.readAsStringSync() );
        localFile.readAsString().then( (str) {
          returnString( str );
        } );
        return;
      }
    }
    wxLogError( "Resource file $filename not found" );
}

void wxLoadBytesFromResource( String filename, void Function( Uint8List data ) returnBytes, { String subdir = "" } )
{
    final sep = wxIsMSW() ? "\\" : "/";
    final relative = subdir.isEmpty ? filename : "$subdir$sep$filename";
    final candidates = <String>[ "${wxGetStandardPaths().getResourcesDir()}$sep$relative" ];
    // not installed on the final machine: the assets of the Flutter bundle
    String exe = wxGetStandardPaths().getExecutablePath();
    exe = exe.substring(0, exe.lastIndexOf(sep)+1 ); // clip off exe filename
    if (wxIsMac()) {
      candidates.add( "${exe.substring(0, exe.length-6)}Frameworks/App.framework/Resources/flutter_assets/lib/assets/$relative" );
    } else {
      candidates.add( "${exe}data${sep}flutter_assets${sep}lib${sep}assets$sep$relative" );
    }
    for (final path in candidates) {
      final file = File(path);
      if (file.existsSync()) {
        file.readAsBytes().then( (bytes) {
          returnBytes( bytes );
        } );
        return;
      }
    }
    wxLogError( "Resource file $filename not found" );
}

// -------------------- wxRendererNative -----------------------

const int wxHDR_SORT_ICON_NONE = 0;
const int wxHDR_SORT_ICON_UP = 1;
const int wxHDR_SORT_ICON_DOWN = 2;

const int wxCONTROL_NONE       = 0x00000000;
const int wxCONTROL_DISABLED   = 0x00000001;
const int wxCONTROL_FOCUSED    = 0x00000002;
const int wxCONTROL_PRESSED    = 0x00000004;
const int wxCONTROL_SPECIAL    = 0x00000008;
const int wxCONTROL_ISDEFAULT  = wxCONTROL_SPECIAL;
const int wxCONTROL_ISSUBMENU  = wxCONTROL_SPECIAL;
const int wxCONTROL_EXPANDED   = wxCONTROL_SPECIAL;
const int wxCONTROL_SIZEGRIP   = wxCONTROL_SPECIAL;
const int wxCONTROL_FLAT       = wxCONTROL_SPECIAL;
const int wxCONTROL_CELL       = wxCONTROL_SPECIAL;
const int wxCONTROL_CURRENT    = 0x00000010;
const int wxCONTROL_SELECTED   = 0x00000020;
const int wxCONTROL_CHECKED    = 0x00000040;
const int wxCONTROL_CHECKABLE  = 0x00000080;
const int wxCONTROL_UNDETERMINED = wxCONTROL_CHECKABLE;
const int wxCONTROL_FLAGS_MASK = 0x000000ff;
const int wxCONTROL_DIRTY      = 0x80000000;

const int wxCONTROL_SELECTION_GROUP  = 0x20000000;
const int wxCONTROL_ITEM_FIRST       = 0x40000000;
const int wxCONTROL_ITEM_LAST        = wxCONTROL_DIRTY;

typedef _WxRendererNativeConstructorNative = Pointer Function();
typedef _WxRendererNativeConstructor = Pointer Function();
late _WxRendererNativeConstructor _wxRendererNativeConstructor;

WxRendererNative? theRendererNative;

WxRendererNative wxGetRendererNative() {
  if (theRendererNative != null) {
    return theRendererNative!;
  }

  theRendererNative = WxRendererNative.fromHandle( _wxRendererNativeConstructor() );
  return theRendererNative!;
}

// ------------------------- WxUIAnimation ----------------------

const int _millisecsPerStep = 50;

class WxUIAnimationTimer extends WxTimer {
  WxUIAnimationTimer( WxUIAnimation owner, int millisecs, int curve ) : super()
  {
    _millisecs = millisecs;
    _owner = owner;
    _curve = curve;
  }

  late WxUIAnimation _owner;
  int _counter = 0;
  late int _millisecs;
  late int _curve;

  void setDuration( int millisecs ) {
    _millisecs = millisecs;
  }

  double _easeInEaseOut(double source)
  {
      final square = source * source;
      return square / (2.0 * (square - source) + 1.0);
  }

  double _easeIn(double source)
  {
      return source * source;
  }

  double _easeOut(double source)
  {
      return source * (2 - source);
  }

  double _bounce(double source)
  {
    const n1 = 7.5625;
    const d1 = 2.75;

    if (source < 1 / d1) {
        return n1 * source * source;
    } else if (source < 2 / d1) {
        return n1 * (source -= 1.5 / d1) * source + 0.75;
    } else if (source < 2.5 / d1) {
        return n1 * (source -= 2.25 / d1) * source + 0.9375;
    } else {
        return n1 * (source -= 2.625 / d1) * source + 0.984375;
    }
  }

  @override
  void notify()
  {
    _counter++;

    if (_counter*_millisecsPerStep >= _millisecs)
    {
      _counter = 0;
      // Call stop before the callback as the callback might restart
      // the animation as an infinite loop
      stop();
      _owner._callback( 1.0 );
      if (_owner._callbackCompleted != null) {
        _owner._callbackCompleted!();
      }
      return;
    }
    double value = (_counter * _millisecsPerStep) / _millisecs;
    switch (_curve) {
      case wxCURVE_EASE_IN_EASE_OUT:  value = _easeInEaseOut(value);
      case wxCURVE_EASE_IN:           value = _easeIn(value);
      case wxCURVE_EASE_OUT:          value = _easeOut(value);
      case wxCURVE_BOUNCE:            value = _bounce(value);
    }
    _owner._callback( value );
  }
}

const int wxCURVE_LINEAR = 1;
const int wxCURVE_EASE_IN_EASE_OUT = 2;
const int wxCURVE_EASE_IN = 3;
const int wxCURVE_EASE_OUT = 4;
const int wxCURVE_BOUNCE = 5;

class WxUIAnimation extends WxObject {
  WxUIAnimation( void Function( double value ) callback, int millisecs, { void Function ()? callbackCompleted,
   int curve = wxCURVE_LINEAR } )
  {
    _callback = callback;
    _callbackCompleted = callbackCompleted;
    _timer = WxUIAnimationTimer( this, millisecs, curve );
  }

  void setDuration( int millisecs ) {
    _timer.setDuration( millisecs );
  }

  void start() {
    _timer._counter = 0;
    _timer.start( milliseconds: _millisecsPerStep );
  }

  void stop() {
    _timer.stop();
  }

  bool isRunning() {
    return _timer.isRunning();
  }

  late void Function( double value ) _callback;
  void Function()? _callbackCompleted;
  late WxUIAnimationTimer _timer;
}

// -------------------- wxFindWindowAtPoint -----------------------

typedef _WxFindWindowAtPointNative = Pointer Function( Int32, Int32 );
typedef _WxFindWindowAtPoint = Pointer Function( int, int );
late _WxFindWindowAtPoint _wxFindWindowAtPoint;

WxWindow? wxFindWindowAtPoint( WxPoint point ) {
  final result = _wxFindWindowAtPoint( point.x, point.y );
  if (result == nullptr) {
    return null;
  }
  WxEvtHandler? eh = _evtHandlerList[result];
  if (eh != null) {
    // There already is a Dart class associated with this C++ object
    return eh as WxWindow;
  }
  return wxCreateBestMatchingClassFromWxWindowHandle( result );
}

// -------------------- wxLaunchDefaultBrowser -----------------------

typedef _WxLaunchDefaultBrowserNative = Bool Function( Pointer<Utf8>, Int32 );
typedef _WxLaunchDefaultBrowser = bool Function( Pointer<Utf8>, int );
late _WxLaunchDefaultBrowser _wxLaunchDefaultBrowser;

const int wxBROWSER_NEW_WINDOW = 0x01;
const int wxBROWSER_NOBUSYCURSOR = 0x02;


bool wxLaunchDefaultBrowser( String url, { int flags = 0 } ) {
  final str = url.toNativeUtf8();
  final result = _wxLaunchDefaultBrowser( str, flags );
  malloc.free( str );
  return result;
}

// -------------------- wxAboutBox -----------------------

typedef _WxAboutBoxNative = Void Function( Pointer, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8> );
typedef _WxAboutBox = void Function( Pointer, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8> );
late _WxAboutBox _wxAboutBox;

void wxAboutBox( WxAboutDialogInfo info, [ WxWindow? parent ] ) {
  final texts = [
    info.getName(), info.getVersion(), info.getDescription(), info.getCopyright(), info.getLicence(),
    info.getWebSiteURL(), info.getWebSiteDescription(), info.getDevelopers().join( '\n' ),
  ].map( (text) => text.toNativeUtf8() ).toList();
  _wxAboutBox( parent == null ? nullptr : parent.nativeHandle,
    texts[0], texts[1], texts[2], texts[3], texts[4], texts[5], texts[6], texts[7] );
  texts.forEach( malloc.free );
}

// -------------------- wxLogging -----------------------

typedef _WxLogErrorNative = Void Function( Pointer<Utf8> );
typedef _WxLogError = void Function( Pointer<Utf8> );
late _WxLogError _wxLogError;

void wxLogError( String text ) {
  final textUtf8 = text.toNativeUtf8();
  _wxLogError( textUtf8 );
  malloc.free( textUtf8 );
}

typedef _WxLogWarningNative = Void Function( Pointer<Utf8> );
typedef _WxLogWarning = void Function( Pointer<Utf8> );
late _WxLogWarning _wxLogWarning;

void wxLogWarning( String text ) {
  final textUtf8 = text.toNativeUtf8();
  _wxLogWarning( textUtf8 );
  malloc.free( textUtf8 );
}

typedef _WxLogMessageNative = Void Function( Pointer<Utf8> );
typedef _WxLogMessage = void Function( Pointer<Utf8> );
late _WxLogMessage _wxLogMessage;

void wxLogMessage( String text ) {
  final textUtf8 = text.toNativeUtf8();
  _wxLogMessage( textUtf8 );
  malloc.free( textUtf8 );
}

typedef _WxLogStatusNative = Void Function( Pointer, Pointer<Utf8> );
typedef _WxLogStatus = void Function( Pointer, Pointer<Utf8> );
late _WxLogStatus _wxLogStatus;

void wxLogStatus( WxFrame frame, String text ) {
  final textUtf8 = text.toNativeUtf8();
  _wxLogStatus( frame.nativeHandle, textUtf8 );
  malloc.free( textUtf8 );
}

typedef _WxLogDebugNative = Void Function( Pointer<Utf8> );
typedef _WxLogDebug = void Function( Pointer<Utf8> );
late _WxLogDebug _wxLogDebug;

void wxLogDebug( String text ) {
  final textUtf8 = text.toNativeUtf8();
  _wxLogDebug( text.toNativeUtf8() );
}

typedef _WxSetLogTargetTextCtrlNative = Void Function( Pointer );
typedef _WxSetLogTargetTextCtrl = void Function( Pointer );
late _WxSetLogTargetTextCtrl _wxSetLogTargetTextCtrl;

typedef _WxSetLogTargetDefaultNative = Void Function();
typedef _WxSetLogTargetDefault = void Function();
late _WxSetLogTargetDefault _wxSetLogTargetDefault;

void wxSetLogTarget( WxTextCtrl? textCtrl ) {
  if (textCtrl != null) {
    _wxSetLogTargetTextCtrl( textCtrl.nativeHandle );
  } else {
    _wxSetLogTargetDefault();
  }
}

typedef _WxSetLogTargetNullNative = Void Function();
typedef _WxSetLogTargetNull = void Function();
late _WxSetLogTargetNull _wxSetLogTargetNull;

void wxSetLogTargetNull() {
    _wxSetLogTargetNull();
}

typedef _WxUnsetLogTargetNullNative = Void Function();
typedef _WxUnsetLogTargetNull = void Function();
late _WxUnsetLogTargetNull _wxUnsetLogTargetNull;

void wxUnsetLogTargetNull() {
    _wxUnsetLogTargetNull();
}


void setupWxUtils( DynamicLibrary dylib )
{
  final wxFontAddPrivateFontPtr = dylib.lookup <NativeFunction<_WxFontAddPrivateFontNative>>('wxFontAddPrivateFont');
  _wxFontAddPrivateFont = wxFontAddPrivateFontPtr.asFunction<_WxFontAddPrivateFont>();

  // -------------------- wxBitmap with RGBA data -----------------------

  final wxBitmapConstructorFromRGBAPtr = dylib.lookup <NativeFunction<_WxBitmapConstructorFromRGBANative>>('wxBitmapConstructorFromRGBA');
  _wxBitmapConstructorFromRGBA = wxBitmapConstructorFromRGBAPtr.asFunction<_WxBitmapConstructorFromRGBA>();

  final wxBitmapUpdateRGBAPtr = dylib.lookup <NativeFunction<_WxBitmapUpdateRGBANative>>('wxBitmapUpdateRGBA');
  _wxBitmapUpdateRGBA = wxBitmapUpdateRGBAPtr.asFunction<_WxBitmapUpdateRGBA>();

  // -------------------- wxGraphicsContextSetBrushWith -----------------------

  final wxGraphicsContextSetBrushWithLinearGradientPtr = dylib.lookup <NativeFunction<_WxGraphicsContextSetBrushWithLinearGradientNative>>('wxGraphicsContextSetBrushWithLinearGradient');
  _wxGraphicsContextSetBrushWithLinearGradient = wxGraphicsContextSetBrushWithLinearGradientPtr.asFunction<_WxGraphicsContextSetBrushWithLinearGradient>();

  final wxGraphicsContextSetBrushWithRadialGradientPtr = dylib.lookup <NativeFunction<_WxGraphicsContextSetBrushWithRadialGradientNative>>('wxGraphicsContextSetBrushWithRadialGradient');
  _wxGraphicsContextSetBrushWithRadialGradient = wxGraphicsContextSetBrushWithRadialGradientPtr.asFunction<_WxGraphicsContextSetBrushWithRadialGradient>();

  // -------------------- wxUILocaleGet -----------------------

  final wxUILocaleGetPtr = dylib.lookup <NativeFunction<_WxUILocaleGetNative>>('wxUILocaleGet');
  _wxUILocaleGet = wxUILocaleGetPtr.asFunction<_WxUILocaleGet>();

  // -------------------- wxClipboardGet -----------------------

  final wxClipboardGetPtr = dylib.lookup <NativeFunction<_WxClipboardGetNative>>('wxClipboardGet');
  _wxClipboardGet = wxClipboardGetPtr.asFunction<_WxClipboardGet>();

  // -------------------- wxSystemSettings -----------------------

  final wxSystemSettingsConstructorPtr = dylib.lookup <NativeFunction<_WxSystemSettingsConstructorNative>>('wxSystemSettingsGet');
  _wxSystemSettingsConstructor = wxSystemSettingsConstructorPtr.asFunction<_WxSystemSettingsConstructor>();

  // -------------------- wxStandardPaths -----------------------

  final wxStandardPathsConstructorPtr = dylib.lookup <NativeFunction<_WxStandardPathsConstructorNative>>('wxStandardPathsGet');
  _wxStandardPathsConstructor = wxStandardPathsConstructorPtr.asFunction<_WxStandardPathsConstructor>();

  // -------------------- wxRendererNative -----------------------

  final wxRendererNativeConstructorPtr = dylib.lookup <NativeFunction<_WxRendererNativeConstructorNative>>('wxRendererNativeGet');
  _wxRendererNativeConstructor = wxRendererNativeConstructorPtr.asFunction<_WxRendererNativeConstructor>();

  // -------------------- wxLaunchDefaultBrowser -----------------------

  final wxLaunchDefaultBrowserPtr = dylib.lookup <NativeFunction<_WxLaunchDefaultBrowserNative>>('wxDartLaunchDefaultBrowser');
  _wxLaunchDefaultBrowser = wxLaunchDefaultBrowserPtr.asFunction<_WxLaunchDefaultBrowser>();

  // -------------------- wxAboutBox -----------------------

  final wxAboutBoxPtr = dylib.lookup <NativeFunction<_WxAboutBoxNative>>('wxDartAboutBox');
  _wxAboutBox = wxAboutBoxPtr.asFunction<_WxAboutBox>();

  // -------------------- wxFindWindowAtPoint -----------------------

  final wxFindWindowAtPointPtr = dylib.lookup <NativeFunction<_WxFindWindowAtPointNative>>('wxDartFindWindowAtPoint');
  _wxFindWindowAtPoint = wxFindWindowAtPointPtr.asFunction<_WxFindWindowAtPoint>();

  // -------------------- wxLogging -----------------------

  final wxLogErrorPtr = dylib.lookup <NativeFunction<_WxLogErrorNative>>('wxDartLogError');
  _wxLogError = wxLogErrorPtr.asFunction<_WxLogError>();

  final wxLogWarningPtr = dylib.lookup <NativeFunction<_WxLogWarningNative>>('wxDartLogWarning');
  _wxLogWarning = wxLogWarningPtr.asFunction<_WxLogWarning>();

  final wxLogMessagePtr = dylib.lookup <NativeFunction<_WxLogMessageNative>>('wxDartLogMessage');
  _wxLogMessage = wxLogMessagePtr.asFunction<_WxLogMessage>();

  final wxLogStatusPtr = dylib.lookup <NativeFunction<_WxLogStatusNative>>('wxDartLogStatus');
  _wxLogStatus = wxLogStatusPtr.asFunction<_WxLogStatus>();

  final wxLogDebugPtr = dylib.lookup <NativeFunction<_WxLogDebugNative>>('wxDartLogDebug');
  _wxLogDebug = wxLogDebugPtr.asFunction<_WxLogDebug>();

  final wxSetLogTargetTextCtrlPtr = dylib.lookup <NativeFunction<_WxSetLogTargetTextCtrlNative>>('wxSetLogTargetTextCtrl');
  _wxSetLogTargetTextCtrl = wxSetLogTargetTextCtrlPtr.asFunction<_WxSetLogTargetTextCtrl>();

  final wxSetLogTargetDefaultPtr = dylib.lookup <NativeFunction<_WxSetLogTargetDefaultNative>>('wxSetLogTargetDefault');
  _wxSetLogTargetDefault = wxSetLogTargetDefaultPtr.asFunction<_WxSetLogTargetDefault>();

  final wxSetLogTargetNullPtr = dylib.lookup <NativeFunction<_WxSetLogTargetNullNative>>('wxSetLogTargetNull');
  _wxSetLogTargetNull = wxSetLogTargetNullPtr.asFunction<_WxSetLogTargetNull>();

  final wxUnsetLogTargetNullPtr = dylib.lookup <NativeFunction<_WxUnsetLogTargetNullNative>>('wxUnsetLogTargetNull');
  _wxUnsetLogTargetNull = wxUnsetLogTargetNullPtr.asFunction<_WxUnsetLogTargetNull>();
}


// ------------------------- wxExportDocument -------------------------

/// Hands a document the application created to the user, in the way the
/// platform expects it, e.g. a PDF from [WxPDFGraphicsContext].
///
/// | style | |
/// | -------- | -------- |
/// | wxEXPORT_DEFAULT | the share sheet on devices operated with fingers, saving elsewhere |
/// | wxEXPORT_SAVE | save under a name and in a folder chosen by the user |
/// | wxEXPORT_SHARE | the share sheet of the system (mail, messenger, "save to files", print) |
/// | wxEXPORT_OPEN | also open the document with the default application |
///
/// In wxDart Native, the document is saved with the save dialog of the
/// system ([WxFileDialog]), which starts in the downloads folder. Since the
/// user chooses the file, this also works in a sandboxed app on macOS
/// (with the entitlement com.apple.security.files.user-selected.read-write).
/// wxWidgets has no share sheet, so [wxEXPORT_SHARE] saves, too. [message]
/// is the title of the dialog.
///
/// For very large documents, ask for the path with [WxFileDialog] and let
/// [WxPDFFileOutput] write the PDF page by page instead.
///
/// Returns wxID_OK if the document was saved or shared, wxID_CANCEL if the
/// user cancelled, and wxID_ANY if it is not known.
///
/// ```dart
/// final out = WxPDFUint8ListOutput();
/// final gc = WxPDFGraphicsContext( out, title: "Menu" );
/// await gc.generate( pageCount: 2, renderPage: drawPage );
/// await wxExportDocument( this, await out.result, "Menu.pdf", mimeType: "application/pdf" );
/// ```
Future<int> wxExportDocument( WxWindow? parent, Uint8List data, String fileName,
    { String mimeType = '', String message = '', int style = wxEXPORT_DEFAULT } ) async {
  final dot = fileName.lastIndexOf('.');
  final ext = dot > 0 ? fileName.substring(dot + 1) : '';
  final home = Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'] ?? '';
  final downloads = home.isEmpty ? '' : '$home${Platform.pathSeparator}Downloads';
  int result = wxID_CANCEL;
  final dialog = WxFileDialog( parent, message.isNotEmpty ? message : "Save",
      defaultDir: Directory(downloads).existsSync() ? downloads : '',
      defaultFile: fileName,
      defaultWildCard: ext.isEmpty ? '*.*' : '${ext.toUpperCase()} (*.$ext)|*.$ext',
      style: wxFD_SAVE | wxFD_OVERWRITE_PROMPT );
  // synchronous in wxDart Native: the callback runs before showModal returns
  dialog.showModal( (ret, path) {
    if (ret != wxID_OK) return;
    try {
      File(path as String).writeAsBytesSync(data, flush: true);
      result = wxID_OK;
      if ((style & wxEXPORT_OPEN) != 0) {
        wxLaunchDefaultBrowser( Uri.file(path).toString() );
      }
    } catch (e) {
      wxLogError("wxExportDocument: $e");
      result = wxID_ANY;
    }
  });
  return result;
}

// ----------------- wxBitmap.fromRGBA and .updateRGBA -------------------

typedef _WxBitmapConstructorFromRGBANative = Pointer Function( Int32, Int32, Pointer<Uint8> );
typedef _WxBitmapConstructorFromRGBA = Pointer Function( int, int, Pointer<Uint8> );
late _WxBitmapConstructorFromRGBA _wxBitmapConstructorFromRGBA;

typedef _WxBitmapUpdateRGBANative = Bool Function( Pointer, Int32, Int32, Int32, Int32, Pointer<Uint8> );
typedef _WxBitmapUpdateRGBA = bool Function( Pointer, int, int, int, int, Pointer<Uint8> );
late _WxBitmapUpdateRGBA _wxBitmapUpdateRGBA;

// ------------------------- wxGraphicsContext ----------------------

typedef _WxGraphicsContextSetBrushWithLinearGradientNative = Void Function( Pointer, Double, Double, Double, Double, Int32, Pointer<Uint32>, Pointer<Double> );
typedef _WxGraphicsContextSetBrushWithLinearGradient = void Function( Pointer, double, double, double, double, int, Pointer<Uint32>, Pointer<Double> );
late _WxGraphicsContextSetBrushWithLinearGradient _wxGraphicsContextSetBrushWithLinearGradient;

typedef _WxGraphicsContextSetBrushWithRadialGradientNative = Void Function( Pointer, Double, Double, Double, Double, Double, Int32, Pointer<Uint32>, Pointer<Double> );
typedef _WxGraphicsContextSetBrushWithRadialGradient = void Function( Pointer, double, double, double, double, double, int, Pointer<Uint32>, Pointer<Double> );
late _WxGraphicsContextSetBrushWithRadialGradient _wxGraphicsContextSetBrushWithRadialGradient;


// the dropped files, as in the other ports
extension WxFileDataObjectStoreFiles on WxFileDataObject {
  List<WxFileStoreFile> getStoreFiles( ) {
    return getFilenames().map( WxLocalFileStore.fileOf ).toList();
  }
}
