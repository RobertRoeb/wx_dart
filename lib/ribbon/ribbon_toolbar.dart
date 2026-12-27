// ---------------------------------------------------------------------------
// Name:        ribbon_toolbar.dart
// Name:        src/ribbon/toolbar.cpp, include/wx/ribbon/toolbar.h from wxWidgets
// Purpose:     Ribbon-style tool bar
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

const int _intMax = 0x7fffffff;

// Implementation notes:
// A tool of a [WxRibbonToolBar]
//
// In C++ the class is only defined in toolbar.cpp, from the outside it is used as an
// opaque pointer. Here the reading accessors are public, the
// writing ones only inside the library.

/// A tool of a [WxRibbonToolBar], returned by [WxRibbonToolBar.addTool] and
/// similar methods. Use the methods of the tool bar to change it.
class WxRibbonToolBarToolBase {
  WxRibbonToolBarToolBase._( { this.id = 0, this.kind = WxRibbonButtonKind.normal,
      this.bitmap, this.bitmapDisabled, this.helpString = '', this.clientData } );

  String helpString;
  WxBitmapBundle? bitmap;

  /// null only for separators; always set for real tools
  WxBitmapBundle? bitmapDisabled;
  WxRect dropdown = WxRect( 0, 0, 0, 0 );
  WxPoint position = WxPoint( 0, 0 );
  WxSize size = WxSize( 0, 0 );
  Object? clientData;
  int id;
  int kind;
  int state = 0;

  /// Returns the help string, shown as tool tip
  String getHelpString() => helpString;
  /// Returns the data associated with the tool
  Object? getClientData() => clientData;
  /// Returns the id of the tool
  int getId() => id;
  /// Returns the kind of the tool, see [WxRibbonButtonKind]
  int getKind() => kind;
  /// Returns the state of the tool, a combination of [WxRibbonToolBarToolState] flags
  int getState() => state;
}

/// Group of tools. [dummyTool] identifies the group as a tool, so
/// addSeparator/insertSeparator return it.
class _WxRibbonToolBarToolGroup {
  final WxRibbonToolBarToolBase dummyTool = WxRibbonToolBarToolBase._();
  final List<WxRibbonToolBarToolBase> tools = [];
  WxPoint position = WxPoint( 0, 0 );
  WxSize size = WxSize( 0, 0 );
}

// Implementation notes:
// Ribbon-style Toolbar
//
// PORT STATUS: toolbar.cpp ported, with the following exceptions:
//
// * Accessibility (wxRibbonToolBarAccessible)
// * updateWindowUI (tool state via update UI events): missing until it is clear how
//   wxDart maps update UI
// * drawKeyTipsFor of the bar (keytips themselves are stored)
//
// ASSUMPTIONS about wxDart (please check):
//  * setToolTip(String) / unsetToolTip()
//  * WxCommandEvent.setInt(int)
//  * WxBitmapBundle.makeDisabled() (returns a WxBitmapBundle)

/// A ribbon control with small tools that only show a bitmap, arranged in
/// groups, as typically used for many related commands in a small space, e.g.
/// bold, italic and underline.
///
/// The tools are arranged in groups, separated with [addSeparator]. The tool bar
/// can show the groups in one row or, when there is not enough room, in several
/// rows ([setRows]).
///
/// There are four kinds of tools, as with [WxRibbonButtonBar]:
///
/// * normal: sends a [RibbonToolBarClicked](/wxdart/wxGetRibbonToolBarClickedEventType.html) event
/// * dropdown: sends a [RibbonToolBarDropdownClicked](/wxdart/wxGetRibbonToolBarDropdownClickedEventType.html) event
/// * hybrid: the main part sends a clicked event, the arrow a dropdown event
/// * toggle: stays pressed until clicked again, [WxCommandEvent.getInt] tells
///   the new state
///
/// After a dropdown event, call [WxRibbonToolBarEvent.popupMenu] in the event
/// handler to show a menu below the tool.
///
/// Example usage:
/// ```dart
/// final formatTools = WxRibbonToolBar( formatPanel );
/// formatTools.addToggleTool( idBold, boldBundle, helpString: "Bold" );
/// formatTools.addToggleTool( idItalic, italicBundle, helpString: "Italic" );
/// formatTools.addSeparator();
/// formatTools.addDropdownTool( idColour, colourBundle, helpString: "Font colour" );
///
/// formatTools.bindRibbonToolBarClickedEvent( (event) {
///   setBold( event.getInt() != 0 );
/// }, idBold );
/// formatTools.bindRibbonToolBarDropdownClickedEvent( (event) {
///   final menu = WxMenu();
///   menu.appendItem( idRed, "Red" );
///   menu.appendItem( idBlue, "Blue" );
///   event.popupMenu( menu );
/// }, idColour );
/// ```
///
/// Adding and removing tools
/// * [addTool]
/// * [addDropdownTool]
/// * [addHybridTool]
/// * [addToggleTool]
/// * [addSeparator]
/// * [insertTool]
/// * [insertDropdownTool]
/// * [insertHybridTool]
/// * [insertToggleTool]
/// * [insertSeparator]
/// * [deleteTool]
/// * [deleteToolByPos]
/// * [clearTools]
/// * [setRows]
/// * [realize]
///
/// Accessing tools
/// * [getToolCount]
/// * [findById]
/// * [getToolByPos]
/// * [getToolAtPoint]
/// * [getToolId]
/// * [getToolPos]
/// * [getToolRect]
/// * [getToolDropdownRect]
/// * [getActiveTool]
///
/// Changing tools
/// * [enableTool]
/// * [getToolEnabled]
/// * [toggleTool]
/// * [getToolState]
/// * [setToolNormalBitmap]
/// * [setToolDisabledBitmap]
/// * [setToolHelpString]
/// * [getToolHelpString]
/// * [setToolClientData]
/// * [getToolClientData]
///
/// # Events emitted
///
/// [RibbonToolBarClicked](/wxdart/wxGetRibbonToolBarClickedEventType.html) event gets sent when a tool (or the main part of a hybrid tool) has been clicked. |
/// | ----------------- |
/// | void bindRibbonToolBarClickedEvent( void function( [WxRibbonToolBarEvent] event ), int id ) |
/// | void unbindRibbonToolBarClickedEvent( int id ) |
///
/// [RibbonToolBarDropdownClicked](/wxdart/wxGetRibbonToolBarDropdownClickedEventType.html) event gets sent when the dropdown part of a tool has been clicked. |
/// | ----------------- |
/// | void bindRibbonToolBarDropdownClickedEvent( void function( [WxRibbonToolBarEvent] event ), int id ) |
/// | void unbindRibbonToolBarDropdownClickedEvent( int id ) |
class WxRibbonToolBar extends WxRibbonControl {
  /// Creates the tool bar in the panel [parent]
  WxRibbonToolBar( WxWindow parent,
      { int id = wxID_ANY, WxPoint? pos, WxSize? size, int style = 0 } )
      : super( parent, id, pos: pos, size: size, style: wxBORDER_NONE )
  {
    _commonInit( style );
    _bindEvents();
  }

  // ------------------------------ State --------------------------------

  final List<_WxRibbonToolBarToolGroup> _groups = [];
  WxRibbonToolBarToolBase? _hoverTool;
  WxRibbonToolBarToolBase? _activeTool;
  WxRibbonToolBarToolBase? _focusedTool;
  int _nrowsMin = 1;
  int _nrowsMax = 1;
  List<WxSize> _sizes = [ WxSize( 0, 0 ) ];
  bool _hasToolTip = false;

  // Keytips: always upper case, for case-insensitive comparison
  final Map<int, String> _keyTips = {};
  final Map<int, String> _dropdownKeyTips = {};

  // ------------------------------ Helpers ---------------------------------

  static bool _contains( WxRect r, WxPoint p ) =>
      p.x >= r.x && p.y >= r.y && p.x < r.x + r.width && p.y < r.y + r.height;
  static bool _isEmptyRect( WxRect r ) => r.width <= 0 || r.height <= 0;

  static int _sizeInOrientation( WxSize size, int orientation ) {
    if (orientation == wxHORIZONTAL) return size.width;
    if (orientation == wxVERTICAL) return size.height;
    if (orientation == wxBOTH) return size.width * size.height;
    return 0;
  }

  bool get _flowVertical =>
      _art != null && (_art!.flags & WxRibbonBarOption.flowVertical) != 0;

  bool get _parentIsFlexiblePanel {
    final panel = getParent();
    return panel is WxRibbonPanel &&
        (panel.getFlags() & WxRibbonPanelOption.flexible) != 0;
  }

  // ------------------------------ Initialisation ------------------------

  void _commonInit( int style ) {
    _appendGroup();
    _hoverTool = null;
    _activeTool = null;
    _nrowsMin = 1;
    _nrowsMax = 1;
    _sizes = [ WxSize( 0, 0 ) ];

    final parent = getParent();
    if (_art == null && parent is WxRibbonControl) {
      _art = parent.artProvider;
    }
  }

  void _bindEvents() {
    bindEnterWindowEvent( _onMouseEnter );
    bindLeaveWindowEvent( _onMouseLeave );
    bindLeftDownEvent( _onMouseDown );
    bindLeftDClickEvent( _onMouseDown );
    bindLeftUpEvent( _onMouseUp );
    bindMotionEvent( _onMouseMove );
    bindPaintEvent( _onPaint );
    bindSizeEvent( _onSize );
    bindDPIChangedEvent( _onDPIChanged );
    bindSysColourChangedEvent( _onSysColourChanged );
  }

  // ------------------------------ Adding tools -----------------------

  /// Appends a tool with the id [toolId] and the [bitmap].
  ///
  /// Without [bitmapDisabled] the disabled bitmap is derived from [bitmap].
  /// [kind] is one of [WxRibbonButtonKind], [helpString] is shown as tool tip,
  /// [clientData] can be any data associated with the tool.
  ///
  /// Call [WxRibbonBar.realize] after adding tools.
  WxRibbonToolBarToolBase? addTool( int toolId, WxBitmapBundle bitmap,
      { WxBitmapBundle? bitmapDisabled, String helpString = '',
        int kind = WxRibbonButtonKind.normal, Object? clientData } )
  {
    return insertTool( _getToolCount(), toolId, bitmap,
        bitmapDisabled: bitmapDisabled, helpString: helpString,
        kind: kind, clientData: clientData );
  }

  /// Appends a tool that only sends dropdown events, see [addTool]
  WxRibbonToolBarToolBase? addDropdownTool( int toolId, WxBitmapBundle bitmap,
      { String helpString = '' } ) =>
      addTool( toolId, bitmap, helpString: helpString, kind: WxRibbonButtonKind.dropdown );

  /// Appends a tool with a main part and a dropdown part, see [addTool]
  WxRibbonToolBarToolBase? addHybridTool( int toolId, WxBitmapBundle bitmap,
      { String helpString = '' } ) =>
      addTool( toolId, bitmap, helpString: helpString, kind: WxRibbonButtonKind.hybrid );

  /// Appends a tool that stays pressed until clicked again, see [addTool]
  WxRibbonToolBarToolBase? addToggleTool( int toolId, WxBitmapBundle bitmap,
      { String helpString = '' } ) =>
      addTool( toolId, bitmap, helpString: helpString, kind: WxRibbonButtonKind.toggle );

  /// Ends the current group of tools and starts a new one
  WxRibbonToolBarToolBase? addSeparator() {
    if (_groups.last.tools.isEmpty) return null;

    _appendGroup();
    return _groups.last.dummyTool;
  }

  /// Inserts a tool at the position [pos], see [addTool]. Separators count
  /// as positions as well.
  WxRibbonToolBarToolBase? insertTool( int pos, int toolId, WxBitmapBundle bitmap,
      { WxBitmapBundle? bitmapDisabled, String helpString = '',
        int kind = WxRibbonButtonKind.normal, Object? clientData } )
  {
    final tool = WxRibbonToolBarToolBase._( id: toolId, kind: kind,
        bitmap: bitmap, helpString: helpString, clientData: clientData );
    if (bitmapDisabled != null) {
      assert( () {
        final a = _ribbonBundleSize( bitmap, this );
        final b = _ribbonBundleSize( bitmapDisabled, this );
        return a.width == b.width && a.height == b.height;
      }(), 'Normales und deaktiviertes Bitmap müssen gleich groß sein' );
      tool.bitmapDisabled = bitmapDisabled;
    } else {
      // Create the disabled bitmap from the normal one
      tool.bitmapDisabled = bitmap.makeDisabled();
    }

    // Find the position at which to insert
    for (final group in _groups) {
      final toolCount = group.tools.length;
      if (pos <= toolCount) {
        group.tools.insert( pos, tool );
        return tool;
      }
      pos -= toolCount + 1;
    }
    assert( false, 'Tool position out of toolbar bounds.' );
    return null;
  }

  /// Inserts a dropdown tool at the position [pos], see [addTool]
  WxRibbonToolBarToolBase? insertDropdownTool( int pos, int toolId, WxBitmapBundle bitmap,
      { String helpString = '' } ) =>
      insertTool( pos, toolId, bitmap, helpString: helpString, kind: WxRibbonButtonKind.dropdown );

  /// Inserts a hybrid tool at the position [pos], see [addTool]
  WxRibbonToolBarToolBase? insertHybridTool( int pos, int toolId, WxBitmapBundle bitmap,
      { String helpString = '' } ) =>
      insertTool( pos, toolId, bitmap, helpString: helpString, kind: WxRibbonButtonKind.hybrid );

  /// Inserts a toggle tool at the position [pos], see [addTool]
  WxRibbonToolBarToolBase? insertToggleTool( int pos, int toolId, WxBitmapBundle bitmap,
      { String helpString = '' } ) =>
      insertTool( pos, toolId, bitmap, helpString: helpString, kind: WxRibbonButtonKind.toggle );

  /// Inserts a separator at the position [pos]
  WxRibbonToolBarToolBase? insertSeparator( int pos ) {
    final groupCount = _groups.length;
    for (int g = 0; g < groupCount; ++g) {
      if (pos == 0) {
        // Prepend group
        return _insertGroup( g ).dummyTool;
      }
      if (pos == groupCount) {
        // Append group
        return _insertGroup( g + 1 ).dummyTool;
      }

      final group = _groups[g];
      final toolCount = group.tools.length;
      if (pos < toolCount) {
        final newGroup = _insertGroup( g + 1 );

        for (int t = pos; t < toolCount; t++) {
          newGroup.tools.add( group.tools[t] );
        }
        group.tools.removeRange( pos, toolCount );

        return group.dummyTool;
      }
      pos -= toolCount + 1;
    }
    // Append an empty group at the end of the bar
    if (_groups.last.tools.isEmpty) return null;
    _appendGroup();
    return _groups.last.dummyTool;
  }

  _WxRibbonToolBarToolGroup _insertGroup( int pos ) {
    final group = _WxRibbonToolBarToolGroup();
    _groups.insert( pos, group );
    return group;
  }

  void _appendGroup() {
    _groups.add( _WxRibbonToolBarToolGroup() );
  }

  // ------------------------------ Removing tools ------------------------

  /// Deletes all tools and separators
  void clearTools() {
    _groups.clear();

    _hoverTool = null;
    _activeTool = null;
    _focusedTool = null;
    _keyTips.clear();
    _dropdownKeyTips.clear();

    // At least one group must exist
    _appendGroup();
  }

  /// Deletes the tool with the id [toolId].
  ///
  /// Returns false if there is no such tool.
  bool deleteTool( int toolId ) {
    for (final group in _groups) {
      for (int t = 0; t < group.tools.length; ++t) {
        final tool = group.tools[t];
        if (tool.id == toolId) {
          group.tools.removeAt( t );
          _forgetTool( tool );
          return true;
        }
      }
    }
    return false;
  }

  /// Deletes the tool or separator at the position [pos].
  ///
  /// Returns false if there is none.
  bool deleteToolByPos( int pos ) {
    final groupCount = _groups.length;
    for (int g = 0; g < groupCount; ++g) {
      final group = _groups[g];
      final toolCount = group.tools.length;
      if (pos < toolCount) {
        // Remove tool
        final tool = group.tools.removeAt( pos );
        _forgetTool( tool );
        return true;
      } else if (pos == toolCount) {
        // Remove separator
        if (g < groupCount - 1) {
          final nextGroup = _groups[g + 1];
          group.tools.addAll( nextGroup.tools );
          _groups.removeAt( g + 1 );
        }
        return true;
      }
      pos -= toolCount + 1;
    }
    return false;
  }

  void _forgetTool( WxRibbonToolBarToolBase tool ) {
    if (identical( tool, _hoverTool )) _hoverTool = null;
    if (identical( tool, _activeTool )) _activeTool = null;
    if (identical( tool, _focusedTool )) _focusedTool = null;
    _keyTips.remove( tool.id );
    _dropdownKeyTips.remove( tool.id );
  }

  // ------------------------------ Accessors -------------------------------

  /// Returns the tool with the id [toolId] or null
  WxRibbonToolBarToolBase? findById( int toolId ) {
    for (final group in _groups) {
      for (final tool in group.tools) {
        if (tool.id == toolId) return tool;
      }
    }
    return null;
  }

  /// Returns the tool at the position [pos], null for a separator or an
  /// invalid position
  WxRibbonToolBarToolBase? getToolByPos( int pos ) {
    for (final group in _groups) {
      final toolCount = group.tools.length;
      if (pos < toolCount) {
        return group.tools[pos];
      } else if (pos == toolCount) {
        return null;
      }
      pos -= toolCount + 1;
    }
    return null;
  }

  /// Returns the tool at the point [x], [y] in window coordinates, or null
  WxRibbonToolBarToolBase? getToolAtPoint( int x, int y ) {
    final p = WxPoint( x, y );
    for (final group in _groups) {
      for (final tool in group.tools) {
        final rect = WxRect( group.position.x + tool.position.x,
            group.position.y + tool.position.y, tool.size.width, tool.size.height );
        if (_contains( rect, p )) return tool;
      }
    }
    return null;
  }

  /// Returns the number of tools and separators
  int getToolCount() => _getToolCount();

  int _getToolCount() {
    int count = 0;
    for (final group in _groups) {
      count += group.tools.length;
    }
    // There is a separator before each group except the first.
    // With only one group there is no separator.
    if (_groups.length > 1) {
      count += _groups.length - 1;
    }
    return count;
  }

  /// Returns the id of [tool]
  int getToolId( WxRibbonToolBarToolBase tool ) => tool.id;

  /// Returns the tool that is currently pressed, or null
  WxRibbonToolBarToolBase? getActiveTool() => _activeTool;

  /// Returns the data associated with the tool with the id [toolId]
  Object? getToolClientData( int toolId ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    return tool?.clientData;
  }

  /// Returns true if the tool with the id [toolId] is enabled
  bool getToolEnabled( int toolId ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    return tool != null && (tool.state & WxRibbonToolBarToolState.disabled) == 0;
  }

  /// Returns the help string of the tool with the id [toolId]
  String getToolHelpString( int toolId ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    return tool?.helpString ?? '';
  }

  /// Returns the kind of the tool with the id [toolId], see [WxRibbonButtonKind]
  int getToolKind( int toolId ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    return tool?.kind ?? WxRibbonButtonKind.normal;
  }

  /// Returns the position of the tool with the id [toolId] or wxNOT_FOUND.
  /// Separators count as positions as well.
  int getToolPos( int toolId ) {
    int pos = 0;
    for (final group in _groups) {
      for (final tool in group.tools) {
        if (tool.id == toolId) return pos;
        ++pos;
      }
      ++pos; // Separators between the groups
    }
    return -1;
  }

  /// Returns the rectangle of the tool with the id [toolId], an empty
  /// rectangle if there is no such tool
  WxRect getToolRect( int toolId ) {
    for (final group in _groups) {
      for (final tool in group.tools) {
        if (tool.id == toolId) {
          return WxRect( group.position.x + tool.position.x,
              group.position.y + tool.position.y, tool.size.width, tool.size.height );
        }
      }
    }
    return WxRect( 0, 0, 0, 0 );
  }

  /// Returns the rectangle of the dropdown part of the tool with the id
  /// [toolId], an empty rectangle if it has none
  WxRect getToolDropdownRect( int toolId ) {
    for (final group in _groups) {
      for (final tool in group.tools) {
        if (tool.id == toolId) {
          if (_isEmptyRect( tool.dropdown )) return WxRect( 0, 0, 0, 0 );

          return WxRect( tool.dropdown.x + group.position.x + tool.position.x,
              tool.dropdown.y + group.position.y + tool.position.y,
              tool.dropdown.width, tool.dropdown.height );
        }
      }
    }
    return WxRect( 0, 0, 0, 0 );
  }

  /// Returns true if the toggle tool with the id [toolId] is pressed
  bool getToolState( int toolId ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    return tool != null && (tool.state & WxRibbonToolBarToolState.toggled) != 0;
  }

  /// Associates any [clientData] with the tool with the id [toolId]
  void setToolClientData( int toolId, Object? clientData ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    tool?.clientData = clientData;
  }

  /// Sets the bitmap of the tool with the id [toolId] for the disabled state
  void setToolDisabledBitmap( int toolId, WxBitmapBundle? bitmap ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    tool?.bitmapDisabled = bitmap;
  }

  /// Sets the help string of the tool with the id [toolId], shown as tool tip
  void setToolHelpString( int toolId, String helpString ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    tool?.helpString = helpString;
  }

  /// Sets the bitmap of the tool with the id [toolId]
  void setToolNormalBitmap( int toolId, WxBitmapBundle bitmap ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    tool?.bitmap = bitmap;
  }

  /// Enables or disables the tool with the id [toolId]
  void enableTool( int toolId, [ bool enable = true ] ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    if (tool == null) return;
    if (enable) {
      if ((tool.state & WxRibbonToolBarToolState.disabled) != 0) {
        tool.state &= ~WxRibbonToolBarToolState.disabled;
        refresh();
      }
    } else {
      if ((tool.state & WxRibbonToolBarToolState.disabled) == 0) {
        tool.state |= WxRibbonToolBarToolState.disabled;
        refresh();
      }
    }
  }

  /// Sets the state of the toggle tool with the id [toolId]
  void toggleTool( int toolId, bool checked ) {
    final tool = findById( toolId );
    assert( tool != null, 'Invalid tool id' );
    if (tool == null) return;
    if (checked) {
      if ((tool.state & WxRibbonToolBarToolState.toggled) == 0) {
        tool.state |= WxRibbonToolBarToolState.toggled;
        refresh();
      }
    } else {
      if ((tool.state & WxRibbonToolBarToolState.toggled) != 0) {
        tool.state &= ~WxRibbonToolBarToolState.toggled;
        refresh();
      }
    }
  }

  // Keytips (access mode via keyboard)
  /// Sets the key tip of the tool for the keyboard access mode
  void setKeyTip( int toolId, String keytip ) {
    if (keytip.isEmpty) {
      _keyTips.remove( toolId );
    } else {
      _keyTips[toolId] = keytip.toUpperCase();
    }
  }

  /// Returns the key tip of the tool
  String getKeyTip( int toolId ) => _keyTips[toolId] ?? '';

  /// Sets the key tip of the dropdown part of a hybrid tool
  void setDropdownKeyTip( int toolId, String keytip ) {
    if (keytip.isEmpty) {
      _dropdownKeyTips.remove( toolId );
    } else {
      _dropdownKeyTips[toolId] = keytip.toUpperCase();
    }
  }

  /// Returns the key tip of the dropdown part of a hybrid tool
  String getDropdownKeyTip( int toolId ) => _dropdownKeyTips[toolId] ?? '';

  /// Does what a click on [tool] does: sends a clicked event, or a dropdown
  /// event if [dropdown] is true or the tool is a dropdown tool. Toggle tools
  /// change their state.
  void activateTool( WxRibbonToolBarToolBase tool, { bool dropdown = false } ) {
    if ((tool.state & WxRibbonToolBarToolState.disabled) != 0) return;

    final evtType = (dropdown || tool.kind == WxRibbonButtonKind.dropdown)
        ? wxGetRibbonToolBarDropdownClickedEventType()
        : wxGetRibbonToolBarClickedEventType();

    final notification = WxRibbonToolBarEvent( evtType, tool.id );
    if (!dropdown && tool.kind == WxRibbonButtonKind.toggle) {
      tool.state ^= WxRibbonToolBarToolState.toggled;
      notification.setInt( tool.state & WxRibbonToolBarToolState.toggled );
    }
    notification.setEventObject( this );
    notification.setBar( this );

    // popupMenu() positions the menu relative to _activeTool, so it is also set
    // here, otherwise a menu opened via keytip appears at the cursor.
    final oldActiveId = _activeTool?.id ?? wxID_ANY;
    _activeTool = tool;
    processEvent( notification );
    _activeTool = null;
    if (oldActiveId != wxID_ANY) {
      _activeTool = findById( oldActiveId );
    }

    final panel = getParent();
    if (panel is WxRibbonPanel) {
      panel.hideIfExpanded();
    }

    refresh();
  }

  // ------------------------------ Keyboard -------------------------------

  List<WxRibbonToolBarToolBase> _getEnabledTools() {
    final tools = <WxRibbonToolBarToolBase>[];
    for (final group in _groups) {
      for (final tool in group.tools) {
        if ((tool.state & WxRibbonToolBarToolState.disabled) == 0) {
          tools.add( tool );
        }
      }
    }
    return tools;
  }

  @override
  bool hasFocusableItems() => _getEnabledTools().isNotEmpty;

  @override
  bool focusFirstItem() {
    final tools = _getEnabledTools();
    if (tools.isEmpty) return false;

    _doFocusTool( tools.first );
    return true;
  }

  @override
  bool focusLastItem() {
    final tools = _getEnabledTools();
    if (tools.isEmpty) return false;

    _doFocusTool( tools.last );
    return true;
  }

  @override
  bool focusNextItem( bool forward ) {
    final tools = _getEnabledTools();
    if (tools.isEmpty) return false;

    int pos = 0;
    while (pos < tools.length && !identical( tools[pos], _focusedTool )) {
      ++pos;
    }

    if (pos == tools.length) {
      return forward ? focusFirstItem() : focusLastItem();
    }

    if (forward ? (pos + 1 == tools.length) : (pos == 0)) return false;

    _doFocusTool( tools[forward ? pos + 1 : pos - 1] );
    return true;
  }

  void _doFocusTool( WxRibbonToolBarToolBase tool ) {
    _focusedTool = tool;
    refresh();
  }

  @override
  void clearFocusedItem() {
    if (_focusedTool != null) {
      _focusedTool = null;
      refresh();
    }
  }

  @override
  void activateFocusedItem( {bool dropdown = false} ) {
    final tool = _focusedTool;
    if (tool == null) return;

    // Only tools with a dropdown have something to open
    if (dropdown && tool.kind != WxRibbonButtonKind.dropdown &&
        tool.kind != WxRibbonButtonKind.hybrid) {
      return;
    }

    activateTool( tool, dropdown: dropdown );
  }

  // ------------------------------ Size ----------------------------------

  @override
  bool isSizingContinuous() => false;

  @override
  WxSize doGetNextSmallerSize( int direction, WxSize relativeTo ) {
    WxSize result = relativeTo;
    int area = 0;
    for (int nrows = _nrowsMin; nrows <= _nrowsMax; ++nrows) {
      WxSize size = _sizes[nrows - _nrowsMin];
      final original = size;
      if (direction == wxHORIZONTAL) {
        if (size.width < relativeTo.width && size.height <= relativeTo.height) {
          size = WxSize( size.width, relativeTo.height );
        } else {
          continue;
        }
      } else if (direction == wxVERTICAL) {
        if (size.width <= relativeTo.width && size.height < relativeTo.height) {
          size = WxSize( relativeTo.width, size.height );
        } else {
          continue;
        }
      } else if (direction == wxBOTH) {
        if (!(size.width < relativeTo.width && size.height < relativeTo.height)) {
          continue;
        }
      }
      if (_sizeInOrientation( original, direction ) > area) {
        result = size;
        area = _sizeInOrientation( original, direction );
      }
    }
    return result;
  }

  @override
  WxSize doGetNextLargerSize( int direction, WxSize relativeTo ) {
    // Choose the smallest of our sizes that is larger than the given one
    WxSize result = relativeTo;
    int area = _intMax;
    for (int nrows = _nrowsMin; nrows <= _nrowsMax; ++nrows) {
      WxSize size = _sizes[nrows - _nrowsMin];
      final original = size;
      if (direction == wxHORIZONTAL) {
        if (size.width > relativeTo.width && size.height <= relativeTo.height) {
          size = WxSize( size.width, relativeTo.height );
        } else {
          continue;
        }
      } else if (direction == wxVERTICAL) {
        if (size.width <= relativeTo.width && size.height > relativeTo.height) {
          size = WxSize( relativeTo.width, size.height );
        } else {
          continue;
        }
      } else if (direction == wxBOTH) {
        if (!(size.width > relativeTo.width && size.height > relativeTo.height)) {
          continue;
        }
      }
      if (_sizeInOrientation( original, direction ) < area) {
        result = size;
        area = _sizeInOrientation( original, direction );
      }
    }
    return result;
  }

  /// Sets the number of rows in which the groups of tools can be arranged,
  /// between [nMin] and [nMax] (default: [nMin]). With more rows the tool bar
  /// needs less width.
  void setRows( int nMin, [ int nMax = -1 ] ) {
    if (nMax == -1) nMax = nMin;

    assert( 1 <= nMin );
    assert( nMin <= nMax );

    _nrowsMin = nMin;
    _nrowsMax = nMax;

    _sizes = List.generate( _nrowsMax - _nrowsMin + 1, (_) => WxSize( 0, 0 ) );

    realize();
  }

  /// Calculates the sizes of the tool bar for all numbers of rows. Done by
  /// [WxRibbonBar.realize].
  @override
  bool realize() {
    final art = _art;
    if (art == null) return false;

    // Calculate size of each group and position/size of each tool
    final tempDc = WxInfoDC( this );
    for (final group in _groups) {
      WxRibbonToolBarToolBase? prev;
      final toolCount = group.tools.length;
      int tallest = 0;
      for (int t = 0; t < toolCount; ++t) {
        final tool = group.tools[t];
        final r = art.getToolSize( tempDc, this,
            _ribbonBundleSizeIn( tool.bitmap!, this ), tool.kind,
            t == 0, t == toolCount - 1 );
        tool.size = r.size;
        tool.dropdown = r.dropdownRegion;
        // Set first and last state again
        tool.state &= ~WxRibbonToolBarToolState.positionMask;
        if (t == 0) tool.state |= WxRibbonToolBarToolState.first;
        if (t == toolCount - 1) tool.state |= WxRibbonToolBarToolState.last;
        if (tool.size.height > tallest) tallest = tool.size.height;
        if (prev != null) {
          tool.position = WxPoint( prev.position.x + prev.size.width, prev.position.y );
        } else {
          tool.position = WxPoint( 0, 0 );
        }
        prev = tool;
      }
      if (toolCount == 0) {
        group.size = WxSize( 0, 0 );
      } else {
        group.size = WxSize( prev!.position.x + prev.size.width, tallest );
        for (final tool in group.tools) {
          tool.size = WxSize( tool.size.width, tallest );
        }
      }
    }

    tempDc.dispose();

    // Calculate minimum size for every possible number of rows
    final sep = art.getMetric( WxRibbonArt.toolGroupSeparationSize );
    int smallestArea = _intMax;
    int majorAxis = _flowVertical ? wxVERTICAL : wxHORIZONTAL;

    setMinSize( WxSize( 0, 0 ) );
    int minX = _intMax;
    int minY = _intMax;

    // With flexible size change (wrapping) the min size is set differently
    final sizingFlexibly = _parentIsFlexiblePanel;

    // Without that there would be superfluous horizontal space, because setMinSize would use the
    // smallest possible height (and thus the largest width).
    if (sizingFlexibly) majorAxis = wxHORIZONTAL;

    for (int nrows = _nrowsMin; nrows <= _nrowsMax; ++nrows) {
      final rowW = List<int>.filled( nrows, 0 );
      final rowH = List<int>.filled( nrows, 0 );
      for (final group in _groups) {
        int shortestRow = 0;
        for (int r = 1; r < nrows; ++r) {
          if (rowW[r] < rowW[shortestRow]) shortestRow = r;
        }
        rowW[shortestRow] += group.size.width + sep;
        if (group.size.height > rowH[shortestRow]) {
          rowH[shortestRow] = group.size.height;
        }
      }
      int w = 0;
      int h = 0;
      for (int r = 0; r < nrows; ++r) {
        if (rowW[r] != 0) rowW[r] -= sep;
        if (rowW[r] > w) w = rowW[r];
        h += rowH[r];
      }
      final size = WxSize( w, h );
      _sizes[nrows - _nrowsMin] = size;

      if (_sizeInOrientation( size, majorAxis ) < smallestArea) {
        smallestArea = _sizeInOrientation( size, majorAxis );
        setMinSize( size );
      }

      if (sizingFlexibly) {
        if (size.width < minX) minX = size.width;
        if (size.height < minY) minY = size.height;
      }
    }

    if (sizingFlexibly) {
      // The min size in both directions independent of the number of rows, so that
      // the panel size can follow the space of the toolbar.
      setMinSize( WxSize( minX, minY ) );
    }

    // Position groups
    _layoutGroups( getSize() );

    return true;
  }

  void _onSize( WxSizeEvent evt ) {
    _layoutGroups( evt.getSize() );
  }

  /// C++: OnSize
  void _layoutGroups( WxSize size ) {
    final art = _art;
    if (art == null) return;

    // Choose the number of rows with the largest possible area
    int rowCount = _nrowsMax;
    int majorAxis = _flowVertical ? wxVERTICAL : wxHORIZONTAL;

    // See realize(): with flexible size change horizontal
    if (_parentIsFlexiblePanel) majorAxis = wxHORIZONTAL;

    if (_nrowsMax != _nrowsMin) {
      int area = 0;
      for (int i = 0; i <= _nrowsMax - _nrowsMin; ++i) {
        if (_sizes[i].width <= size.width && _sizes[i].height <= size.height &&
            _sizeInOrientation( _sizes[i], majorAxis ) > area) {
          area = _sizeInOrientation( _sizes[i], majorAxis );
          rowCount = _nrowsMin + i;
        }
      }
    }

    // Assign groups to the rows and calculate row widths
    final rowW = List<int>.filled( rowCount, 0 );
    final rowH = List<int>.filled( rowCount, 0 );
    final sep = art.getMetric( WxRibbonArt.toolGroupSeparationSize );

    for (final group in _groups) {
      int shortestRow = 0;
      for (int r = 1; r < rowCount; ++r) {
        if (rowW[r] < rowW[shortestRow]) shortestRow = r;
      }
      // y temporarily holds the row index, see below
      group.position = WxPoint( rowW[shortestRow], shortestRow );
      rowW[shortestRow] += group.size.width + sep;
      if (group.size.height > rowH[shortestRow]) {
        rowH[shortestRow] = group.size.height;
      }
    }

    // Calculate row positions
    int totalHeight = 0;
    for (int r = 0; r < rowCount; ++r) {
      totalHeight += rowH[r];
    }
    // With max(): if the layout is calculated before the window has its final
    // size (for example in realize() with height 0), the gap would be
    // negative and the buttons would sit too high by half the height.
    final rowsep = max( 0, (size.height - totalHeight) ~/ (rowCount + 1) );
    final rowypos = List<int>.filled( rowCount, 0 );
    rowypos[0] = rowsep;
    for (int r = 1; r < rowCount; ++r) {
      rowypos[r] = rowypos[r - 1] + rowH[r - 1] + rowsep;
    }

    // Set y positions of the groups
    for (final group in _groups) {
      group.position = WxPoint( group.position.x, rowypos[group.position.y] );
    }

    // In wxDart Flutter redrawing only happens on demand. In C++
    // the window resize takes care of that.
    refresh();
  }

  void _onDPIChanged( WxDPIChangedEvent evt ) {
    realize();
    evt.skip();
  }

  void _onSysColourChanged( WxSysColourChangedEvent evt ) {
    evt.skip();
    _art?.updateColoursFromSystem();
    refresh();
  }

  /// Determines the best width and height for a given size of the parent window
  @override
  WxSize getBestSizeForParentSize( WxSize parentSize ) {
    // A toolbar should maximise its width, whether horizontal or vertical,
    // so the major axis is forced to horizontal. Otherwise there would be
    // superfluous horizontal space.
    final majorAxis = wxHORIZONTAL;
    WxSize bestSize = _sizes[0];

    if (_nrowsMax != _nrowsMin) {
      int area = 0;
      for (int i = 0; i <= _nrowsMax - _nrowsMin; ++i) {
        if (_sizes[i].width <= parentSize.width && _sizes[i].height <= parentSize.height &&
            _sizeInOrientation( _sizes[i], majorAxis ) > area) {
          area = _sizeInOrientation( _sizes[i], majorAxis );
          bestSize = _sizes[i];
        }
      }
    }
    return bestSize;
  }

  @override
  WxSize doGetBestSize() => getMinSize();

  // ------------------------------ Paint ----------------------------------

  void _onPaint( WxPaintEvent evt ) {
    final dc = WxPaintDC( this );
    final art = _art;
    if (art == null) return;

    final size = getSize();
    art.drawToolBarBackground( dc, this, WxRect( 0, 0, size.width, size.height ) );

    for (final group in _groups) {
      if (group.tools.isEmpty) continue;

      art.drawToolGroupBackground( dc, this,
          WxRect( group.position.x, group.position.y, group.size.width, group.size.height ) );
      for (final tool in group.tools) {
        WxRect rect = WxRect( group.position.x + tool.position.x,
            group.position.y + tool.position.y, tool.size.width, tool.size.height );

        // Resolve bundle to bitmap for the current DPI
        final bundle = ((tool.state & WxRibbonToolBarToolState.disabled) != 0)
            ? (tool.bitmapDisabled ?? tool.bitmap)
            : tool.bitmap;
        if (bundle == null) continue;
        final bmp = bundle.getBitmapFor( this );

        // Show the tool with keyboard focus as hovered and mark it additionally
        int state = tool.state;
        final focused = identical( tool, _focusedTool );
        if (focused) {
          state |= (tool.kind == WxRibbonButtonKind.dropdown)
              ? WxRibbonToolBarToolState.dropdownHovered
              : WxRibbonToolBarToolState.normalHovered;
        }

        art.drawTool( dc, this, rect, bmp, tool.kind, state );

        if (focused) {
          final d = fromDIP( 2 );
          rect = WxRect( rect.x + d, rect.y + d, rect.width - 2 * d, rect.height - 2 * d );
          wxGetRendererNative().drawFocusRect( this, dc, rect );
        }
      }
    }

    // Keytips (bar.drawKeyTipsFor): deferred
  }

  // ------------------------------ Mouse -----------------------------------

  void _onMouseMove( WxMouseEvent evt ) {
    WxPoint pos = evt.getPosition();
    WxRibbonToolBarToolBase? newHover;

    for (final group in _groups) {
      if (group.position.x <= pos.x && pos.x < group.position.x + group.size.width &&
          group.position.y <= pos.y && pos.y < group.position.y + group.size.height) {
        pos = WxPoint( pos.x - group.position.x, pos.y - group.position.y );
        for (final tool in group.tools) {
          if (tool.position.x <= pos.x && pos.x < tool.position.x + tool.size.width &&
              tool.position.y <= pos.y && pos.y < tool.position.y + tool.size.height) {
            pos = WxPoint( pos.x - tool.position.x, pos.y - tool.position.y );
            newHover = tool;
            break;
          }
        }
        break;
      }
    }

    if (newHover != null) {
      if (!identical( newHover, _hoverTool ) &&
          (newHover.state & WxRibbonToolBarToolState.dropdownActive) == 0) {
        setToolTip( newHover.helpString );
        _hasToolTip = true;
      }
    } else if (_hasToolTip) {
      unsetToolTip();
      _hasToolTip = false;
    }

    if (!identical( newHover, _hoverTool )) {
      final old = _hoverTool;
      if (old != null) {
        old.state &= ~(WxRibbonToolBarToolState.hoverMask |
            WxRibbonToolBarToolState.activeMask);
      }
      _hoverTool = newHover;

      if (newHover != null && (newHover.state & WxRibbonToolBarToolState.disabled) != 0) {
        newHover = null; // A disabled tool cannot be highlighted
      }

      if (newHover != null) {
        int what = WxRibbonToolBarToolState.normalHovered;
        if (_contains( newHover.dropdown, pos )) {
          what = WxRibbonToolBarToolState.dropdownHovered;
        }

        newHover.state |= what;

        if (identical( newHover, _activeTool )) {
          newHover.state &= ~WxRibbonToolBarToolState.activeMask;
          newHover.state |= (what << 2);
        }
      }
      refresh();
    } else {
      final hover = _hoverTool;
      if (hover != null && hover.kind == WxRibbonButtonKind.hybrid) {
        int newState = hover.state & ~WxRibbonToolBarToolState.hoverMask;
        int what = WxRibbonToolBarToolState.normalHovered;
        if (_contains( hover.dropdown, pos )) {
          what = WxRibbonToolBarToolState.dropdownHovered;
        }
        newState |= what;
        if (newState != hover.state) {
          hover.state = newState;
          if (identical( hover, _activeTool )) {
            hover.state &= ~WxRibbonToolBarToolState.activeMask;
            hover.state |= (what << 2);
          }
          refresh();
        }
      }
    }
  }

  void _onMouseDown( WxMouseEvent evt ) {
    dismissKeyTips();

    _onMouseMove( evt );
    final hover = _hoverTool;
    if (hover != null) {
      _activeTool = hover;
      hover.state |= (hover.state & WxRibbonToolBarToolState.hoverMask) << 2;
      if (_hasToolTip) {
        unsetToolTip();
        _hasToolTip = false;
      }
      refresh();
    }
  }

  void _onMouseLeave( WxMouseEvent evt ) {
    final hover = _hoverTool;
    if (hover != null) {
      hover.state &= ~WxRibbonToolBarToolState.hoverMask;
      _hoverTool = null;
      refresh();
    }
  }

  void _onMouseUp( WxMouseEvent evt ) {
    final active = _activeTool;
    if (active != null) {
      if ((active.state & WxRibbonToolBarToolState.activeMask) != 0) {
        activateTool( active,
            dropdown: (active.state & WxRibbonToolBarToolState.dropdownActive) != 0 );
      }

      // _activeTool may have been reset by the event handler, so
      // check again.
      final stillActive = _activeTool;
      if (stillActive != null) {
        stillActive.state &= ~WxRibbonToolBarToolState.activeMask;
        _activeTool = null;
        refresh();
      }
    }
  }

  void _onMouseEnter( WxMouseEvent evt ) {
    final active = _activeTool;
    if (active != null && !evt.leftIsDown()) {
      active.state &= ~WxRibbonToolBarToolState.activeMask;
      _activeTool = null;
    }
  }
}
