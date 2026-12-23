// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxFrame ----------------------

WxFrame? theTLW;
const int wxDEFAULT_FRAME_STYLE = (wxSYSTEM_MENU | wxRESIZE_BORDER | wxMINIMIZE_BOX | wxMAXIMIZE_BOX | wxCLOSE_BOX | wxCAPTION | wxCLIP_CHILDREN);

const int wxINFOBAR_BOTTOM = 0;
const int wxINFOBAR_TOP = 1;
const int wxINFOBAR_FLOATING = 2;


/// Main toplevel window. Each app needs to have at least one WxFrame.
/// 
/// For mobile devices, use the specialized [WxAdaptiveFrame].
/// 
/// On the desktop, a [WxFrame] most often has a [WxMenuBar] and/or a [WxToolBar] and
/// it may have a [WxStatusBar] at the bottom for information.
/// 
/// [showInfoBar] shows a temporary message with an option action button.
/// 
/// Here is an example to start with
/// 
/// ```Dart
/// // wxDart uses IDs to identify menu items,
/// // toolbar items, and sometimes controls.
/// const idAbout = 100;
/// 
/// // Every app needs a WxFrame as a main window.
/// class MyFrame extends WxFrame {
///   MyFrame( WxFrame? parent) : super( parent, -1, "Hello World", size: WxSize(900, 700) ) 
///   {
///     // Create a menu bar
///     final menubar = WxMenuBar();
/// 
///     // Create a menu 
///     final filemenu = WxMenu();
///     // Create a menu item with short cuts and help text
///     filemenu.appendItem( idAbout, "About\tAlt-A", help: "About Hello World" );
///     filemenu.appendSeparator();
///     filemenu.appendItem( wxID_EXIT, "Quit app\tCtrl-Q", help: "Run, baby, run!" );
///     // Attach menu to menu bar
///     menubar.append(filemenu, "File");
/// 
///     // Attach menu bar to this frame
///     setMenuBar(menubar);
/// 
///     // Create status bar at the bottom
///     createStatusBar();
///     setStatusText( "Welcome to wxDart" );
/// 
///     // Bind this function to wxID_EXIT (which is a pre-defined ID) used
///     // in the 'Quit' menu item. In the handler, request to close the WxFrame
///     bindMenuEvent( (_) => close(false), wxID_EXIT );
/// 
///     // Someone requested to close. This could also come from the user clicking
///     // on the X button at the top of a window, or from a menu, or programmatically
///     // by calling WxFrame.close()
///     bindCloseWindowEvent( (event) { 
///       // You could veto
///       // event.veto( true ); 
///       // return
/// 
///       // otherwise, go ahead and quit
///       destroy();
///     } );
///   }
/// }
/// ```
/// 
/// Showing and destroy interface
/// * [show]
/// * [hide]
/// * [showFullScreen]
/// * [isFullScreen]
/// * [canSetTransparent]
/// * [setTransparent]
/// 
/// Menu bar
/// * [setMenuBar]
/// * [getMenuBar]
/// * [findItemInMenuBar]
/// 
/// Tool bar
/// * [createToolBar]
/// * [getToolBar]
/// 
/// Info bar
/// * [showInfoBar]
/// 
/// Status bar
/// * [createStatusBar]
/// * [getStatusBar]
/// * [setStatusText]
/// * [pushStatusText]
/// * [popStatusText]
/// * [setStatusWidths]
/// 
/// Close/destroy/delete interface
/// * [close]
/// * [destroy]
/// * [isBeingDeleted]
/// 
/// Window decorations
/// * [setTitle]
/// * [getTitle]
/// * [enableCloseButton]
/// * [enableMaximizeButton]
/// * [enableMinimizeButton]
/// * [enableFullScreenView]
/// * [enableBackHeader]
/// 
///  Position, sizing and hints
/// * [setSize]
/// * [setPosition]
/// * [centreOnScreen]
/// * [getSize]
/// * [getPosition]
/// * [setMinSize]
/// * [setMaxSize]
/// 
/// Window manager interface:
/// * [raise]
/// * [lower]
/// * [maximize]
/// * [minimize]
/// * [restore]
/// * [isAlwaysMaximized]
/// * [requestUserAttention]
/// 
/// # Constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxDEFAULT_FRAME_STYLE | (wxSYSTEM_MENU | wxRESIZE_BORDER | wxMINIMIZE_BOX | wxMAXIMIZE_BOX | wxCLOSE_BOX | wxCAPTION | wxCLIP_CHILDREN) |

class WxFrame extends WxTopLevelWindow {
  WxFrame( super._parent, super._id, super._title, { super.pos = wxDefaultPosition, super.size = wxDefaultSize, super.style = wxDEFAULT_FRAME_STYLE } ) {
    if (theTLW == null) {
      // the main frame inherently was pushed
      _hasBeenPushed = true;
      theTLW = this;
    }    

    bindMenuHighlightEvent(_onMenuHighlight);
    bindMenuCloseEvent(_onMenuClose);
  }

  WxMenuBar? _menubar;
  WxStatusBar? _statusBar;
  WxToolBar? _toolBar;

  void _onMenuClose( WxMenuEvent event )
  {
    event.skip();
    if (_statusBar == null) return;
    _statusBar!._setHelpText( "" );
  }

  void _onMenuHighlight( WxMenuEvent event )
  {
    event.skip();
    if (_statusBar == null) return;

    WxMenuItem? item = findItemInMenuBar(event.getMenuId() );
    if (item != null) {
      if (item.getHelp().isNotEmpty) {
        _statusBar!._setHelpText( item.getHelp() );
        return;
      }
    }
    _statusBar!._setHelpText( "" );
  }

  @override
  void _updateTheme()
  {
    if (_toolBar != null) {
      _toolBar!._updateTheme();
    }
  }

  @override
  void onInternalIdle()
  {
    if (theTLW == this) {
      final event = WxIdleEvent();
      event.setEventObject(wxTheApp);
      wxTheApp.processEvent( event );
    }
    if (_toolBar != null) {
      _toolBar!.onInternalIdle();
    }
    if (_menubar != null) {
      _menubar!.onInternalIdle();
    }
    super.onInternalIdle();
  }

  /// Creates and returns the frame's main toolbar
  WxToolBar createToolBar( { int style = wxTB_DEFAULT_STYLE, int id = -1 } )
  {
    _toolBar = WxToolBar( this, id, style: style );
    _children.remove(_toolBar);
    _setState();
    return _toolBar!;
  }
  WxToolBar? getToolBar() {
    return _toolBar;
  }

  /// Creates and returns the frame's statusbar at the bottom of the frame.
  /// [number] indicates the number of field in it.
  /// 
  /// see [setStatusText]
  WxStatusBar createStatusBar( { int number = 1 } )
  {
    if (_statusBar != null) {
      wxLogError( "status bar already created" );
      return _statusBar!;  
    }
    _statusBar = WxStatusBar(this);
    _statusBar!.setFieldsCount( count: number );
    _setState();
    return _statusBar!;
  }

  /// Returns the current status bar, if any has been created, or null
  WxStatusBar? getStatusBar() {
    return _statusBar;
  }

  WxMenuItem? findItemInMenuBar( int id ) {
    if (_menubar == null) {
      return null;
    }
    return  _menubar!.findItem( id );
  }

  /// Sets the text if the status bar. [number] indicates the field if
  /// more than one field has been created with [createStatusBar].
  void setStatusText( String text, { int number = 0 } ) {
    if (_statusBar != null) {
      _statusBar!.setStatusText(text,index: number);
    }
  }

  /// Saves the current text of the status bar field [number] and shows
  /// [text]. See [WxStatusBar.pushStatusText]
  void pushStatusText( String text, { int number = 0 } ) {
    _statusBar?.pushStatusText( text, index: number );
  }

  /// Restores the text saved by [pushStatusText].
  /// See [WxStatusBar.popStatusText]
  void popStatusText( { int number = 0 } ) {
    _statusBar?.popStatusText( index: number );
  }

  /// Sets the widths of the status bar fields.
  /// See [WxStatusBar.setStatusWidths].
  void setStatusWidths( List<int> widths ) {
    _statusBar?.setStatusWidths( widths );
  }

  /// Whether a secondary frame without an app bar and a tool bar gets a
  /// header with a back arrow and its title in wxDart Web (the default).
  ///
  /// Has no effect in wxDart Flutter and wxDart Native, which have no such
  /// header.
  void enableBackHeader( { bool enable = true } ) {
  }

  /// Sets the menu bar of the frame
  void setMenuBar( WxMenuBar menubar ) {
    _menubar = menubar;
    menubar.attach( this );
    _setState();
  }

  /// Returns the current menu bar, if any has been created, or null
  WxMenuBar? getMenuBar() {
    return _menubar;
  } 

  /// Shows a short information message, usually at the bottom of the frame.
  /// 
  /// When no actionId is given, the message will be shown in the status bar of the
  /// frame on wxDart Native. In wxDart Flutter, a small window will appear and will
  /// disappear again after [duration] in milliseconds.
  /// 
  /// If the actionId is give (and not -1), a small window will appear that will 
  /// contain the action button and a small close button. In this case, the info
  /// bar will not disappear by itself. Showing an info bar with an action button
  /// requires the frame to have a vertical sizer [WxColumn]/[WxBoxSizer] into
  /// which the info gets inserted.
  /// 
  /// The action button emits a button event when pressed.
  /// 
  /// wxDart Flutter suppports the [style] flags wxINFOBAR_BOTTOM and wxINFOBAR_FLOATING.
  /// wxDart Native suppports the [style] flag wxINFOBAR_TOP or wxINFOBAR_BOTTOM.
  
  void showInfoBar( String message, { int duration = 500, int style = wxINFOBAR_BOTTOM, int actionId = -1, String action = "" } )
  {
    BuildContext? context = _navigatorKey.currentContext;
    if (context == null) {
      wxLogError("No context to build popup menu" );
      return;
    }
    // in place of an info bar still shown, not after it (as in wxDart Web)
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text( message ),
        duration: Duration( milliseconds: duration ),
        showCloseIcon: actionId != -1,
        behavior: style == wxINFOBAR_FLOATING ? SnackBarBehavior.floating : SnackBarBehavior.fixed,
        action: actionId == -1 ? null : SnackBarAction(
              label: action,
              onPressed: () {
                WxCommandEvent event = WxCommandEvent( wxGetButtonEventType(), actionId );
                event.setEventObject( this );
                processEvent( event ); 
              },
      )
    ) );
  }

  // The client area as measured by the last layout, null before it
  WxSize? _clientSize;

  /// Returns the size of the client area: without the menu bar, tool bar,
  /// status bar and app bar. Before the frame is shown, the size of the frame.
  @override
  WxSize getClientSize() {
    return _clientSize ?? super.getClientSize();
  }

  void _onClientSizeChange( Size size )
  {
    final clientSize = WxSize( size.width.round(), size.height.round() );
    final old = _clientSize;
    if ((old != null) && (old.x == clientSize.x) && (old.y == clientSize.y)) return;
    _clientSize = clientSize;
    // If the frame gets another size, too (which is set after this), it sends
    // the size event. If not (e.g. a status bar was added), send it here.
    final frameSize = _size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if ((_size.x != frameSize.x) || (_size.y != frameSize.y)) return;
      processEvent( WxSizeEvent( _size, id: getId() ) );
    } );
  }

  // The children of the frame, with the status bar (if any) below the
  // client area. Children placed by hand are over both of them.
  Widget _buildClientArea( BuildContext context, { Widget? statusBar } )
  {
    return SizedBox(
      width: double.infinity,
      child: _doBuildChildrenWithOrWithoutSizer( context, clientArea: (content) {
        final Widget area = ReportSize(
          onSizeChange: _onClientSizeChange,
          child: Row( children: [ Expanded( child: Container( child: content ) ) ] ) );
        if (statusBar == null) return area;
        return Column( children: [
          Expanded( child: area ),
          Row( children: [ Expanded( child: statusBar ) ] ) ] );
      } ) );
  }

  @override
  Widget _build(BuildContext context) {

    Widget? body;
    NavigationBar ?navi;
    
    if ((_menubar != null) || (_statusBar != null) || (_toolBar != null))
    {
      Column col = Column( children: [] );
      if ((_menubar != null) && (_fullScreenFlags & wxFULLSCREEN_NOMENUBAR == 0)) {
        col.children.add( 
          Row( children: [ Expanded( child:  _menubar!._build(context, this) ) ] ) );
      }
      if ((_toolBar != null) && (_fullScreenFlags & wxFULLSCREEN_NOTOOLBAR == 0)){
        col.children.add( 
          Row( children: [ Expanded( child:  _toolBar!._build(context) ) ] ) );
      }

      // check if single child is WxNavigationCtrl
      WxWindow ?page;
      if (_children.length == 1)
      {
        final child = _children[0];
        if (child is WxNavigationCtrl)
        {
          navi = child._build( context ) as NavigationBar;
          page = child.getCurrentPage();
        }
      }

      Widget? statusBar;
      if ((_statusBar != null) && (_fullScreenFlags & wxFULLSCREEN_NOSTATUSBAR == 0)) {
        statusBar = _statusBar!._build(context);
      }

      if (page != null)
      {
        // WxNavigationCtrl
        _clientSize = null;
        col.children.add( 
           Expanded( child: Row( children: [ Expanded( child: 
            Container( 
              // color: Colors.amber,
              child: page._build( context ) ) 
                ) ] ) ) 
        );
        if (statusBar != null) {
          col.children.add( Row( children: [ Expanded( child: statusBar ) ] ) );
        }
      } 
      else 
      {
        // no WxNavigationCtrl
        col.children.add( Expanded( child: _buildClientArea( context, statusBar: statusBar ) ) );
      }

      body = col;

    } 
    else 
    {
      // check if single child is WxNavigationCtrl
      WxWindow ?page;
      if (_children.length == 1)
      {
        final child = _children[0];
        if (child is WxNavigationCtrl)
        {
          navi = child._build( context ) as NavigationBar;
          page = child.getCurrentPage();
        }
      }

      if (page != null)
      {
        // is WxNavigationCtrl
        _clientSize = null;
        body = page._build( context );
      } 
      else 
      {
        // no WxNavigationCtrl
        body = ReportSize(
          onSizeChange: _onClientSizeChange,
          child: _doBuildChildrenWithOrWithoutSizer( context ) );
      }

      // Make client area is filled completely
      body = SizedBox.expand( child: body );
    }

    Widget finalWidget = 
     Scaffold(
      appBar: getParent() == null ? null : AppBar(  // main title should be in the titlebar of the browser
        title: Text(_title),
      ),
      body: body,
      bottomNavigationBar: navi,
    ); 

    finalWidget = _buildTLW(context, finalWidget);

    finalWidget = _doBuildSizeEventHandler(context, finalWidget );

    return finalWidget;
  }
}
