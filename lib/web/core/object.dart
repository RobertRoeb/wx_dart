// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxClass ----------------------

/// The base class for all wxDart classes that have a C++ counterpart
/// in wxDart Native. 
/// 
/// Implements the [Finalizable](https://api.flutter.dev/flutter/dart-ffi/Finalizable-class.html)
/// interface in wxDart Native in order to
/// manage the memory of the underlying C++ classes (given that these
/// are not managed directly by the Dart garbage collector).
/// 
/// [WxClass] manages memory of C++ classes _not_ deriving from wxObject in
/// wxDart Native where it acts as a shadow class for its C++ counterpart.
/// [WxObject], on the other hand, manages memory of C++ classes that do derive
/// from wxObject
/// 
/// Since C++ classes that do not derive from wxObject do not
/// have a common virtual destructor, a new [WxClass] shadow class has
/// to be created for every C++ class not deriving from wxObject.

class WxClass {
  WxClass();

  /// Gets called when the C++ object is about to be destroyed in
  /// wxDart Native.
  /// 
  /// Override to do clean up like closing network or database
  /// connections or stopping timers.
  /// 
  /// Can also be called to release an object that is not a window and was
  /// created in Dart, such as a [WxInfoDC], a [WxBitmap] or a [WxImage], without
  /// waiting for the garbage collector. The object must not be used
  /// afterwards; a second call does nothing. To destroy a window, call
  /// [WxWindow.destroy] instead.
  void dispose() {
  }

  /// Prints the name of the Dart class in wxDart Flutter and the
  /// name of the C++ class in wxDart Native 
  void printName() {
    print( (this).runtimeType );
  }
}

// ------------------------- wxObject ----------------------

/// Base class for all window and drawing related classes in
/// wxDart.
/// 
/// Corresponds to a wxObject class in wxWidgets and acts
/// as a shadow class for its C++ counterpart.
/// 
/// The key function of [WxObject] in wxDart Native is to
/// correctly delete the C++ class instance when the garbage
/// collector destroys the Dart class and to make sure that 
/// [dispose] is called before the C++ has been deleted.
/// 
/// When dealing with window classes deriving from [WxWindow]
/// call [WxWindow.destroy] to delete/destroy the window
/// safely and override [WxWindow.dispose] to clean up, e.g.
/// closing network connections or other resource use.

class WxObject extends WxClass {
  WxObject();

  /// Gets called when the C++ object is about to be destroyed in
  /// wxDart Native.
  /// 
  /// Override to do clean up like closing network or database
  /// connections or stopping timers.
  /// 
  /// Can also be called to release an object that is not a window and was
  /// created in Dart, such as a [WxInfoDC], a [WxBitmap] or a [WxImage], without
  /// waiting for the garbage collector. The object must not be used
  /// afterwards; a second call does nothing. To destroy a window, call
  /// [WxWindow.destroy] instead.
  @override
  void dispose() {
  }
}
