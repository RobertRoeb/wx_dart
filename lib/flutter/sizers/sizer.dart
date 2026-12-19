// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxSizer ----------------------

const int wxLEFT = 0x0010;
const int wxRIGHT = 0x0020;
const int wxUP = 0x0040;
const int wxDOWN = 0x0080;
const int wxTOP = wxUP;
const int wxBOTTOM = wxDOWN;
const int wxNORTH = wxUP;
const int wxSOUTH = wxDOWN;
const int wxWEST = wxLEFT;
const int wxEAST = wxRIGHT;
const int wxALL = (wxUP | wxDOWN | wxRIGHT | wxLEFT);
const int wxDIRECTION_MASK = wxALL;

const int wxALIGN_INVALID = -1;
const int wxALIGN_NOT = 0x0000;
const int wxALIGN_CENTER_HORIZONTAL = 0x0100;
const int wxALIGN_CENTRE_HORIZONTAL = wxALIGN_CENTER_HORIZONTAL;
const int wxALIGN_LEFT = wxALIGN_NOT;
const int wxALIGN_TOP = wxALIGN_NOT;
const int wxALIGN_RIGHT = 0x0200;
const int wxALIGN_BOTTOM = 0x0400;
const int wxALIGN_CENTER_VERTICAL = 0x0800;
const int wxALIGN_CENTRE_VERTICAL = wxALIGN_CENTER_VERTICAL;
const int wxALIGN_CENTER = (wxALIGN_CENTER_HORIZONTAL | wxALIGN_CENTER_VERTICAL);
const int wxALIGN_CENTRE = wxALIGN_CENTER;
const int wxALIGN_MASK = 0x0f00;

const int wxSTRETCH_NOT = 0x0000;
const int wxSHRINK = 0x1000;
const int wxGROW = 0x2000;
const int wxEXPAND = wxGROW;
const int wxSHAPED = 0x4000;
const int wxTILE = 0xc000;
const int wxSTRETCH_MASK = 0x7000;


/// Base class for the layout system in wxDart. You can add windows, other sizers or
/// just empty space to a sizer and they will then get layed out in a specific
/// order by the sizer. Please go to [WxBoxSizer] for a discussion of the parameters
/// and flags used.
/// 
/// All sizer handle their child items (windows, spacers or further sizers) 
/// through a list of [WxSizerItem]s in both wxDart Flutter and wxDart Native.
/// 
/// Note that all windows are owned by their parent windows (not the sizers)
/// so when you choose to remove a window from a sizer using e.g. [remove]
/// you still need to call [WxWindow.destroy] to actually delete the window
/// from the parent window.
/// 
/// Adding items
/// * [add]
/// * [addSizer]
/// * [addSpacer]
/// * [addStretchSpacer]
/// * [insert]
/// * [insertSizer]
/// * [insertSpacer]
/// * [insertStretchSpacer]
/// * [prepend]
/// * [prependSizer]
/// * [prependSpacer]
/// * [prependStretchSpacer]
/// 
/// Handling of child items
/// * [getItemCount]
/// * [getItem]
/// * [getSizerItem]
/// * [getWindowItem]
/// 
/// Removing (but not deleting) items
/// * [remove]
/// * [removeWindow]
/// * [removeSizer]
/// 
/// Size and position
/// * [getSize]
/// * [getPosition]
/// * [layout]

class WxSizer extends WxObject {
  /// This class is abstract. Do not create it directly.
  WxSizer();

  final List<WxSizerItem> _items = [];
  WxWindow? _owningWindow;
  bool _childOfWrapSizer = false;

  WxPoint _position = wxDefaultPosition;
  WxSize _size = wxDefaultSize;


  /// Returns the number of sizer items (either windows,
  /// child sizers or spaces).
  int getItemCount() {
    return _items.length;
  }

  /// Returns the [WxSizerItem] at the position given by [index] or
  /// null if the index is our of bounds. 
  WxSizerItem? getItem( int index )
  {
    if ((index < 0) || (index >= _items.length)) {
      return null;
    }
    return _items[index];
  }

  /// Returns the [WxSizerItem] that holds the [window] or
  /// null if not found.
  WxSizerItem? getWindowItem( WxWindow window )
  {
    for (final item in _items) {
      if (item._kind == WxSizerKind.window) {
        if (item._window == window) {
          return item;
        }
      }
    }
    return null;
  }

  /// Returns the [WxSizerItem] that holds the [sizer] or
  /// null if not found.
  WxSizerItem? getSizerItem( WxSizer sizer )
  {
    for (final item in _items) {
      if (item._kind == WxSizerKind.sizer) {
        if (item._sizer == sizer) {
          return item;
        }
      }
    }
    return null;
  }

  /// Removes the item at the position given by [index] from the sizer. 
  /// This does not actually destroy the window if the item is a window
  /// of if the item is a sizer containing windows.
  /// Call [WxWindow.destroy] to delete the windows and
  /// remove them from the parent window.
  /// 
  /// Returns true on success.
  /// 
  /// Assuming that item 0 is a window and you do want to destroy it
  /// ```dart
  ///  // Get the first [WxSizerItem]
  ///  final item = sizer.getItem(0);
  ///  // Get the window from it
  ///  final win = item!.getWindow();
  /// 
  ///  // Now remove the first sizer item from the size
  ///  sizer.remove(0);
  /// 
  ///  // Now destroy the window
  ///  win!.destroy();
  /// ```
  bool remove( int index ) {
    if ((index < 0) || (index >= _items.length)) return false;
    _items.removeAt( index );
    return true;
  }

  /// Removes the [sizer] from the sizer and deletes [sizer]
  /// This does not actually destroy the windows handled by that
  /// sizer (if any) as they are owned by the parent window and they
  /// remain child windows of that parent window until they are
  /// deleted. Call [WxWindow.destroy] to delete the windows and
  /// remove them from the parent window.
  /// 
  /// Returns true if [sizer] was found and removed.
  bool removeSizer( WxSizer sizer )
  {
    WxSizerItem? found;
    for (final item in _items) {
      if (item._kind == WxSizerKind.sizer) {
        if (item._sizer == sizer) {
          found = item;
          break;
        }
      }
    }
    if (found != null) {
      _items.remove( found );
      return true;
    }
    return false;
  }

  /// Removes the [window] from the sizer. This does not actually
  /// destroy the window as it is owned by the parent window and it
  /// remains a child window of that parent window until it is
  /// deleted. Call [WxWindow.destroy] to delete the window and
  /// remove it from the parent window.
  /// 
  /// Returns true if [window] was found and removed.
  bool removeWindow( WxWindow window )
  {
    WxSizerItem? found;
    for (final item in _items) {
      if (item._kind == WxSizerKind.window) {
        if (item._window == window) {
          found = item;
          break;
        }
      }
    }
    if (found != null) {
      _items.remove( found );
      return true;
    }
    return false;
  }


  void _setOwningWindowRecursive( WxSizer parent, WxWindow window ) {
    parent._owningWindow = window;
    for (final item in parent._items) {
      if (item._kind == WxSizerKind.sizer) {
        _setOwningWindowRecursive( item._sizer!, window);
      }
    }
  }

  void _setOwningWindow( WxWindow window ) {
    _setOwningWindowRecursive( this, window );
  }

  /// Tells the sizer to layout its children and update the 
  /// screen.
  void layout() {
    if (_owningWindow != null) {
      _owningWindow!._setState();
    } else {
      wxTheApp._setState();
    }
  }

  /// Returns the minimal size of the sizer: the minimal sizes of its
  /// items with their borders, plus the gaps of a grid.
  ///
  /// In wxDart Flutter this is an estimate made before the widgets are
  /// built (the real layout is done by Flutter): windows count with
  /// [WxWindow.getEffectiveMinSize], hidden windows and stretch spacers
  /// with 0. A [WxWrapSizer] counts as one line without wrapping, the
  /// frame and label of a [WxStaticBoxSizer] are not included.
  WxSize getMinSize() {
    final self = this;
    final horizontal = self is WxBoxSizer && self._orientation == wxHORIZONTAL;
    WxSize itemMin( WxSizerItem item ) {
      WxSize size;
      switch (item._kind) {
        case WxSizerKind.window:
          if (!item._window!.isShown()) return WxSize.zero;
          size = item._window!.getEffectiveMinSize();
          break;
        case WxSizerKind.sizer:
          size = item._sizer!.getMinSize();
          break;
        case WxSizerKind.spacer:
          // in a box sizer only in its direction, as wxBoxSizer::AddSpacer
          size = self is! WxBoxSizer ? WxSize( item._width, item._height )
              : horizontal ? WxSize( item._width, 0 ) : WxSize( 0, item._height );
          break;
        default:
          size = WxSize.zero;
      }
      final f = item._flag;
      final b = item._border;
      return WxSize(
          max( 0, size.x ) + ((f & wxLEFT) != 0 ? b : 0) + ((f & wxRIGHT) != 0 ? b : 0),
          max( 0, size.y ) + ((f & wxTOP) != 0 ? b : 0) + ((f & wxBOTTOM) != 0 ? b : 0) );
    }

    final sizes = [ for (final item in _items) itemMin( item ) ];
    if (self is WxGridSizer) {
      final cols = max( 1, self._cols );
      final rows = (sizes.length + cols - 1) ~/ cols;
      if (rows == 0) return WxSize.zero;
      final colWidths = List<int>.filled( cols, 0 );
      final rowHeights = List<int>.filled( rows, 0 );
      for (var i = 0; i < sizes.length; i++) {
        colWidths[i % cols] = max( colWidths[i % cols], sizes[i].x );
        rowHeights[i ~/ cols] = max( rowHeights[i ~/ cols], sizes[i].y );
      }
      int w, h;
      if (self is WxFlexGridSizer) {
        w = colWidths.fold( 0, (a, b) => a + b );
        h = rowHeights.fold( 0, (a, b) => a + b );
      } else {
        // all cells as large as the largest one
        w = cols * colWidths.reduce( max );
        h = rows * rowHeights.reduce( max );
      }
      return WxSize( w + (cols - 1) * self._hgap, h + (rows - 1) * self._vgap );
    }
    var w = 0, h = 0;
    for (final s in sizes) {
      if (horizontal) {
        w += s.x;
        h = max( h, s.y );
      } else {
        w = max( w, s.x );
        h += s.y;
      }
    }
    return WxSize( w, h );
  }

  void _setPositionInternal( WxPoint pos ) {
    _position = pos;
  }

  void _setSizeInternal( WxSize size ) {
    _size = size;
  }

  /// Returns the current position of this sizer on the owning
  /// window, if known already.
  WxPoint getPosition() {
    if (_items.isEmpty) {
      return _position;
    }
    WxPoint pos = _items[0].getPosition();
    for (final item in _items) {
      final itemPos = item.getPosition();
      if (itemPos.x < pos.x) pos = WxPoint( itemPos.x, pos.y );
      if (itemPos.y < pos.y) pos = WxPoint( pos.x, itemPos.y );
    }
    return pos;
  }

  /// Returns the current size of this sizer, if known already.
  WxSize getSize() {
    return _size;
  }

  void _testParentWindow()
  {
    if (_owningWindow == null) return;
    for (final item in _items) {
      if (item._kind == WxSizerKind.window) {
        if (item._window!.getParent() != _owningWindow) {
          wxLogError( "${(this).runtimeType} has ${item._window!.runtimeType} owned by wrong parent window" );
          return;
        }
        else if (item._kind == WxSizerKind.sizer)
        {
          for (final subitem in item._sizer!._items) {
            if (subitem._kind == WxSizerKind.window) 
            {
              if (subitem._window!.getParent() != _owningWindow) {
                wxLogError( "${(this).runtimeType} has ${subitem._window!.runtimeType} owned by wrong parent window" );
                return;
              }
            }
          }
        }
      }
    }
  }

  void _testIfSizerAlreadyInList( WxSizer sizer )
  {
    for (final item in _items) {
      if (item._kind == WxSizerKind.sizer) {
        if (item._sizer == sizer) {
          wxLogError( "${(this).runtimeType}: ${sizer.runtimeType} aleady added" );
          return;
        }
      }
    }
  }

  void _testIfWindowAlreadyInList( WxWindow window )
  {
    for (final item in _items) {
      if (item._kind == WxSizerKind.window) {
        if (item._window == window) {
          wxLogError( "window aleady added" );
          return;
        }
      } 
    }
  }

  /// Adds a [window] with the 
  /// given parameters that control aligment, stretch behaviour and borders.
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem add( WxWindow window, { int proportion = 0, int flag = 0, int border = 0 } )
  {
    _testIfWindowAlreadyInList( window );
    WxSizerItem item = WxSizerItem._asWindow(window, proportion, flag, border);
    _items.add( item );
    _testParentWindow();
    return item;
  }

  /// Prepends a [window] with the 
  /// given parameters that control aligment, stretch behaviour and borders.
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem prepend( WxWindow window, { int proportion = 0, int flag = 0, int border = 0 } )
  {
    _testIfWindowAlreadyInList( window );
    WxSizerItem item = WxSizerItem._asWindow(window, proportion, flag, border);
    _items.insert( 0, item );
    return item;
  }

  /// Inserts a [window] at the position given by [index] with the 
  /// given parameters that control aligment, stretch behaviour and borders.
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem insert( int index, WxWindow window, { int proportion = 0, int flag = 0, int border = 0 } )
  {
    _testIfWindowAlreadyInList( window );
    WxSizerItem item = WxSizerItem._asWindow(window, proportion, flag, border);
    _items.insert( index, item );
    return item;
  }

  /// Adds a sizer with the given parameters that control aligment,
  /// stretch behaviour and borders.
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem addSizer( WxSizer sizer, { int proportion = 0, int flag = 0, int border = 0 } )
  {
    _testIfSizerAlreadyInList( sizer );
    WxSizerItem item = WxSizerItem._asSizer(sizer, proportion, flag, border);
    _items.add( item );
    sizer._owningWindow ??= _owningWindow;
    return item;
  }

  /// Adds a spacer with the given [size] 
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem addSpacer( int size )
  {
    WxSizerItem item = WxSizerItem._asSpacer(size);
    _items.add( item );
    return item;
  }

  /// Adds a stretchable spacer with the given relative proportion
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem addStretchSpacer( { int prop = 1 } )
  {
    WxSizerItem item = WxSizerItem._asSpacer(1);
    item._proportion = prop;
    _items.add( item );
    return item;
  }

  /// Prepends a sizer with the given parameters that control aligment,
  /// stretch behaviour and borders.
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem prependSizer( WxSizer sizer, { int proportion = 0, int flag = 0, int border = 0 } )
  {
    _testIfSizerAlreadyInList( sizer );
    WxSizerItem item = WxSizerItem._asSizer(sizer, proportion, flag, border);
    _items.insert( 0, item );
    sizer._owningWindow ??= _owningWindow;
    return item;
  }

  /// Prepends a spacer with the given [size] 
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem prependSpacer( int size )
  {
    WxSizerItem item = WxSizerItem._asSpacer(size);
    _items.insert( 0, item );
    return item;
  }

  /// Prepends a stretchable spacer with the given relative proportion
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem prependStretchSpacer( { int prop = 1 } )
  {
    WxSizerItem item = WxSizerItem._asSpacer(1);
    item._proportion = prop;
    _items.insert( 0, item );
    return item;
  }

  /// Inserts a [sizer] at the position given by [index] with the 
  /// given parameters that control aligment, stretch behaviour and borders.
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem insertSizer( int index, WxSizer sizer, { int proportion = 0, int flag = 0, int border = 0 } )
  {
    _testIfSizerAlreadyInList( sizer );
    WxSizerItem item = WxSizerItem._asSizer(sizer, proportion, flag, border);
    _items.insert( index, item );
    sizer._owningWindow ??= _owningWindow;
    return item;
  }

  /// Inserts a spacer with the given [size] at the position given by [index]
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem insertSpacer( int index, int size )
  {
    WxSizerItem item = WxSizerItem._asSpacer(size);
    _items.insert( index, item );
    return item;
  }

  /// Inserts a stretchable spacer with the given relative proportion at [index]
  /// 
  /// Returns the newly created [WxSizerItem]
  WxSizerItem insertStretchSpacer( int index, { int prop = 1 } )
  {
    WxSizerItem item = WxSizerItem._asSpacer(1);
    item._proportion = prop;
    _items.insert( index, item );
    return item;
  }

  Widget _build( BuildContext context, WxWindow owner ) {
    return Text( 'empty WxSizer created');
  }

  Widget _buildInWrapSizer( BuildContext context, WxWindow owner ) {
    _childOfWrapSizer = true;
    final widget = _build( context, owner );
    _childOfWrapSizer = false;
    return widget;
  }
}
