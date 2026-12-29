// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// The pages of a WxNotebook on touch devices follow the finger, but not while
// one of their windows has captured the mouse (see WxWindow.captureMouse()),
// e.g. to draw or to move a slider.
class _BookPagePhysics extends ScrollPhysics {
  const _BookPagePhysics( this.isCaptured, { super.parent } );

  final bool Function() isCaptured;

  @override
  _BookPagePhysics applyTo( ScrollPhysics? ancestor ) =>
      _BookPagePhysics( isCaptured, parent: buildParent( ancestor ) );

  @override
  double applyPhysicsToUserOffset( ScrollMetrics position, double offset ) =>
      isCaptured() ? 0 : super.applyPhysicsToUserOffset( position, offset );
}

// ------------------------- wxNotebook ----------------------

const int wxNB_DEFAULT = wxBK_DEFAULT;
const int wxNB_TOP = wxBK_TOP;
const int wxNB_BOTTOM = wxBK_BOTTOM;
const int wxNB_LEFT = wxBK_LEFT;
const int wxNB_RIGHT = wxBK_RIGHT;
const int wxNB_FIXEDWIDTH = 0x0100;
const int wxNB_MULTILINE = 0x0200;
const int wxNB_NOPAGETHEME = 0x0400;
const int wxNB_CLASSIC_THEME = 0x0800;
const int wxNB_ANIMATED_THEME = 0x1000;

/// Represents a notebook that allows the user to choose different pages from tabs.
/// 
/// See [WxBookCtrlBase] for the main interface.
/// 
/// In wxDart Flutter, wxNotebook is implemented diferrently for desktop and touch mode
/// and currently only wxNB_TOP is implemented.
/// 
/// In wxDart Native on iOS, wxNB_BOTTOM will implement the smartphone control that you
/// can see in [WxNavigationCtrl]
/// 
/// Use case with two pages
/// ```dart
/// class MyFirstDialog extends WxDialog
/// {
///   MyFirstDialog( WxWindow parent ) : super( parent, -1, "Hello", size: WxSize(800,600) )
///   {
///     final mainSizer = WxBoxSizer( wxVERTICAL );
///     setSizer( mainSizer );
/// 
///     // create notebook
///     final notebook = WxNotebook( this, -1 );
/// 
///     // and make it fill most of the dialog
///     mainSizer.add( notebook, proportion: 1, flag: wxEXPAND|wxALL, border: 5 );
/// 
///     // first page
///     final page1 = WxPanel( notebook, -1 );
///     notebook.addPage(page1, "Tab 1" );
/// 
///     // second page
///     final page2 = WxPanel( notebook, -1 );
///     notebook.addPage( page2, "Tab 2" );
/// 
///     // add OK/Cancel buttons at the bottom
///     mainSizer.addSizer(createStdDialogButtonSizer(wxOK|wxCANCEL), flag: wxALL|wxALIGN_RIGHT, border: 10);
/// 
///     // bind to notebook change
///     notebook.bindNotebookPageChangedEvent( (event) {
///       // do something when page changed
///     }, -1 );
/// 
///     // validate data and if ok, transfer data from the dialog
///     bindDialogValidateEvent( (_) {
///     }, -1); 
///   }
///```
///
/// Page interface
/// * [addPage]
/// * [insertPage]
/// * [findPage]
/// * [getPage]
/// * [deletePage]
/// * [removePage]
/// * [deleteAllPages]
/// * [findPage]
/// 
/// Image interface
/// * [setImages]
/// * [hasImages]
/// * [getImageCount]
/// 
/// Title interface
/// * [setPageText]
/// * [getPageText]
/// 
/// Selection interface
/// * [setSelection]
/// * [advanceSelection]
/// * [getSelection]
/// * [getCurrentPage]
/// 
/// # Events emitted
/// [NotebookPageChanged](/wxdart/wxGetNotebookPageChangedEventType.html) event gets sent when the user changed the page |
/// | ----------------- |
/// | void bindNotebookPageChangedEvent( void Function( [WxNotebookEvent] event ), int id ) |
/// | void unbindNotebookPageChangedEvent( int id ) |
/// 
/// Only in wxDart Native:
/// [NotebookPageChanging](/wxdart/wxGetNotebookPageChangingEventType.html) event gets sent when user wishes to change the page |
/// | ----------------- |
/// | void bindNotebookPageChangingEvent( void Function( [WxNotebookEvent] event ), int id ) ) |
/// | void unbindNotebookPageChangingEvent( int id ) |
/// 
/// # Window styles
/// | constant | value |
/// | -------- | -------- |
/// | wxNB_DEFAULT | wxBK_DEFAULT |
/// | wxNB_TOP | wxBK_TOP |
/// | wxNB_BOTTOM | wxBK_BOTTOM (only wxDart Native) |
/// | wxNB_LEFT | wxBK_LEFT (only wxDart Native) |
/// | wxNB_RIGHT | wxBK_RIGHT (only wxDart Native) |
/// | wxNB_FIXEDWIDTH | 0x0100 (only wxDart Native) |
/// | wxNB_MULTILINE | 0x0200 (only wxDart Native) |
/// | wxNB_NOPAGETHEME | 0x0400 |
/// | wxNB_CLASSIC_THEME | 0x0800 (only wxDart Flutter) |
/// | wxNB_ANIMATED_THEME | 0x1000 (only wxDart Flutter) |

class WxNotebook extends WxBookCtrlBase {
  WxNotebook( super.parent, super.id, { super.pos = wxDefaultPosition, super.size = wxDefaultSize, super.style = 0 } )
  {
    // TabbedViewTheme crashes in WASM build
    _useTabbedView = !hasFlag(wxNB_ANIMATED_THEME) && !wxTheApp.isTouch() && !wxIsWeb();
}

bool _useTabbedView = true;
TabbedViewController? _controller; 
TabController? _materialController; 

@override
/// Selects page at index [selection] 
int changeSelection( int selection )
{
  if (selection == _currentSelection) {
    return _currentSelection;
  }
  int oldSel = _currentSelection;
  _currentSelection = selection;
  if (_useTabbedView)
  {
    _blockEvents = true;
    _setState();
  }
  else
  {
    if (_materialController != null) {
      _blockEvents = true;
      _materialController!.index = selection;
    } 
  }
  return oldSel;
}

void _recreateMaterialController() 
{
  if (_theWxDartAppState == null) return;
  _materialController = TabController(
    length: _pages.length, 
    vsync: _theWxDartAppState!,
    );
  _materialController!.addListener(() {
    if (!_materialController!.indexIsChanging)
    {
      _currentSelection = _materialController!.index;
      if (_blockEvents) 
      {
        _blockEvents = false;
        return;
      }
      final event = WxNotebookEvent( eventType:  wxGetNotebookPageChangedEventType(), id: getId(), 
           sel: _materialController!.index, oldSel: _materialController!.previousIndex ); 
      event.setEventObject( this );
      processEvent( event );
    }
  });  
}

void _recreateTabbedViewController() 
{
  _blockEvents = false;
  List<TabData> tabs = [];
  for (WxPageItem item in _pages) {
      tabs.add( TabData(
         id: item, 
         text: item.text,
         closable: false
      ) );
    }

  _controller = TabbedViewController(
      tabs,
      onTabReordered: (int oldIndex, int newIndex) {
      },
      onTabSelected: (selection) {
        if (selection == null) return;
        _currentSelection = selection.index;
        if (!_blockEvents)
        {
          final event = WxNotebookEvent( eventType:  wxGetNotebookPageChangedEventType(), id: getId(), 
            sel: selection.index, oldSel: _oldSelection ); 
          event.setEventObject( this );
          processEvent( event );
        }
        _blockEvents = false;
        _oldSelection = selection.index;
      },
      onTabRemoved: (tabData) {},
    );
}

@override
void _recreateController() 
{
    if (_useTabbedView) {
      _recreateTabbedViewController();
    } else {
      _recreateMaterialController();
    }
}


bool _capturesWithin( WxWindow window ) =>
    window.hasCapture() || window._children.any( _capturesWithin );

Widget _buildMaterial( BuildContext context)
{
    if (_materialController == null) {
      _recreateController();
    }

    List<Tab> tabs = [];
    List<Widget> views = [];
    for (WxPageItem item in _pages) {

      tabs.add( Tab(text: item.text) );
      views.add( item.page._build( context ) );
    }
    Widget finalWidget = Column( children: [
      TabBar(
        controller: _materialController,
        tabs: tabs ),
      Expanded( child: 
        TabBarView(
          controller: _materialController,
          // a window that has captured the mouse gets the whole drag
          physics: _BookPagePhysics( () => _pages.any( (item) => _capturesWithin(item.page) ) ),
          children: views,
        )
      )
    ] );

    finalWidget = _doBuildSizeEventHandler( context, finalWidget );

    return finalWidget;
}

Widget _buildTabbedView( BuildContext context)
{
    if (_controller == null) {
      _recreateController();
    }

    if (_controller == null) {
      return Text( "No controller" );
    }

    _controller!.selectedIndex = _currentSelection;

    final seedColor = wxTheApp._getSeedColor();

    Widget finalWidget = 
    TabbedViewTheme(       // TabbedViewTheme crashes in WASM build
      data: 
       !hasFlag( wxNB_CLASSIC_THEME )
        ? TabbedViewThemeData.underline(
            brightness: wxTheApp.isDark() ? Brightness.dark : Brightness.light,
            // underlineColorSet:  MaterialColor( seedColor.toARGB32(), {} )
          ) 
        : TabbedViewThemeData.classic(
            tabRadius: 4,
            brightness: wxTheApp.isDark() ? Brightness.dark : Brightness.light,
        ),
      child: 
        TabbedView(
          controller: _controller!,
          viewBuilder: (context, tabdata) {
            final item = tabdata.id as WxPageItem;
            return item.page._build( context );
          }, 
          tabsAreaVisible: true,
          tabReorderEnabled: false,
          onDraggableBuild: (value, data) {
            final drag = DraggableConfig( canDrag: false );
            return drag;
          },
          tabRemoveInterceptor: (context, index, tabData) {
              return false;
            },
        ) );

    finalWidget = _doBuildSizeEventHandler( context, finalWidget );

    return finalWidget;
}

@override
  Widget _build(BuildContext context)
  {
    _hasBeenBuiltWithinSizer = true;
    if (_useTabbedView) {
      return _buildTabbedView( context );
    } else {
      return _buildMaterial( context );
    }
  }
}




