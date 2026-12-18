// ---------------------------------------------------------------------------
// Name:        ribbon_control.dart
// Name:        include/wx/ribbon/control.h from wxWidgets
// Purpose:     Base class for all ribbon controls
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// Implementation notes:
// Base class for all ribbon controls
//
// PORT STATUS: Interface from control.h (master). The base implementations
// (doGetNext...Size, getAncestorRibbonBar) were added from my memory of
// control.cpp and need to be checked against the file. Keytips and
// keyboard navigation are stubs, the static helpers focusFirstItemIn and
// focusNextItemIn are still missing.

/// Base class of all ribbon controls: [WxRibbonBar], [WxRibbonPage],
/// [WxRibbonPanel], [WxRibbonButtonBar], [WxRibbonToolBar] and [WxRibbonGallery].
///
/// A ribbon control knows its art provider and can tell the next smaller and
/// larger sizes it can take. The page uses this to make its panels fit.
///
/// Use this class directly only when writing a new ribbon control.
///
/// Main interface
/// * [realize]
/// * [artProvider]
/// * [setArtProvider]
/// * [getAncestorRibbonBar]
/// * [getBestSize]
/// * [getNextSmallerSize]
/// * [getNextLargerSize]
/// * [isSizingContinuous]
class WxRibbonControl extends WxWindow {
  WxRibbonControl( WxWindow parent, int id,
      { WxPoint? pos, WxSize? size, int style = 0 } )
      : super( parent, id, pos ?? wxDefaultPosition, size ?? wxDefaultSize, style )
  {
    // C++: wxRibbonControl::Create() takes the art provider of a ribbon
    // control parent. wxDart also looks further up, so that a ribbon control
    // inside an ordinary window (e.g. a WxPanel in a WxRibbonPanel) gets it.
    _art = _ribbonFindArt( parent );
  }

  WxRibbonArtProvider? _art;

  /// The art provider (C++: GetArtProvider)
  WxRibbonArtProvider? get artProvider => _art;

  /// Sets the art provider. Controls with children pass it on to all ribbon
  /// controls below them, also through ordinary windows in between.
  /// A control created later takes the art provider of its ribbon ancestor.
  void setArtProvider( WxRibbonArtProvider art ) { _art = art; }

  /// Returns true if the control can take any size, false if it only has
  /// some sizes (e.g. the layouts of a button bar). Then [getNextSmallerSize]
  /// and [getNextLargerSize] tell these sizes.
  bool isSizingContinuous() => true;

  /// Returns the next smaller size the control can take, in the [direction]
  /// wxHORIZONTAL, wxVERTICAL or wxBOTH, starting from [relativeTo] or the
  /// current size. Returns [relativeTo] if there is no smaller size.
  WxSize getNextSmallerSize( int direction, [ WxSize? relativeTo ] ) =>
      doGetNextSmallerSize( direction, relativeTo ?? getSize() );

  /// Returns the next larger size the control can take, see [getNextSmallerSize]
  WxSize getNextLargerSize( int direction, [ WxSize? relativeTo ] ) =>
      doGetNextLargerSize( direction, relativeTo ?? getSize() );

  /// Layout after adding all elements
  bool realize() => true;

  /// Only true for controls with multiple pages (WxRibbonBar)
  bool hasMultiplePages() => false;

  /// Closest WxRibbonBar in the parent chain, otherwise null
  WxRibbonBar? getAncestorRibbonBar() {
    for (WxWindow? win = getParent(); win != null; win = win.getParent()) {
      if (win is WxRibbonBar) return win;
    }
    return null;
  }

  /// Ends the keytip mode of the bar if active (deferred)
  void dismissKeyTips() {}

  /// Preferred size (C++: wxWindow::GetBestSize), computed by
  /// [doGetBestSize]. For any window, ribbon control or not, use
  /// [_ribbonBestSize].
  @override
  WxSize getBestSize() => doGetBestSize();

  /// Calculates the preferred size. Default: [getMinSize]. Subclasses
  /// override this (C++: DoGetBestSize).
  WxSize doGetBestSize() => getMinSize();

  /// Best size for a given size of the parent window
  WxSize getBestSizeForParentSize( WxSize parentSize ) => getBestSize();

  // --- Keyboard navigation (deferred) ---
  /// Returns true if the control has items that can get the keyboard focus
  bool hasFocusableItems() => false;
  /// Gives the keyboard focus to the first item
  bool focusFirstItem() => false;
  /// Gives the keyboard focus to the last item
  bool focusLastItem() => false;
  /// Gives the keyboard focus to the next or previous item
  bool focusNextItem( bool forward ) => false;
  /// Gives the keyboard focus to the item above or below (wxUP, wxDOWN)
  bool focusItemInDirection( int direction ) => false;   // wxUP / wxDOWN
  /// Removes the keyboard focus from the item
  void clearFocusedItem() {}
  /// Does what a click on the item with the keyboard focus does
  void activateFocusedItem( {bool dropdown = false} ) {}

  // protected in C++
  /// Calculates the next smaller size, see [getNextSmallerSize]. Override this
  /// in new ribbon controls.
  WxSize doGetNextSmallerSize( int direction, WxSize relativeTo ) => relativeTo;
  /// Calculates the next larger size, see [getNextLargerSize]. Override this
  /// in new ribbon controls.
  WxSize doGetNextLargerSize( int direction, WxSize relativeTo ) => relativeTo;
}
