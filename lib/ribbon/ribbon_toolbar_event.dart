// ---------------------------------------------------------------------------
// Name:        ribbon_toolbar_event.dart
// Name:        include/wx/ribbon/toolbar.h from wxWidgets
// Purpose:     WxRibbonToolBarEvent definitions for WxRibbonToolBar for both
//              wxDart Native and wxDart Flutter
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- event types ----------------------

final _wRibbonToolBarClickedEventType = wxNewEventType();
int wxGetRibbonToolBarClickedEventType() { return _wRibbonToolBarClickedEventType; }
final _wRibbonToolBarDropdownClickedEventType = wxNewEventType();
int wxGetRibbonToolBarDropdownClickedEventType() { return _wRibbonToolBarDropdownClickedEventType; }

// ------------------------- WxRibbonToolBarEvent ----------------------

/// Function type for function handling [WxRibbonToolBarEvent]s from [WxRibbonToolBar]
typedef OnRibbonToolBarEventFunc = void Function( WxRibbonToolBarEvent event );

/// Event table entry for [WxRibbonToolBarEvent]s.
class WxRibbonToolBarEventTableEntry extends WxEventTableEntry {
  WxRibbonToolBarEventTableEntry( super.eventType, super.id, this.func );

  final OnRibbonToolBarEventFunc func;

  /// Returns true if the handler matches the event
  @override
  bool matches( int eventTypeTested, int idTested ) {
    return (eventType == eventTypeTested) && ((id == wxID_ANY) || (id == idTested));
  }

  /// Gets called if event handler was found for given event
  @override
  void doCallFunction( WxEvent event ) {
    if (event is WxRibbonToolBarEvent) {
      func( event );
    }
  }
}

/// @nodoc
extension RibbonToolBarClickedEventBinder on WxEvtHandler {
  /// Binds a RibbonToolBarClicked event (wxEVT_RIBBONTOOLBAR_CLICKED) to [func]
  void bindRibbonToolBarClickedEvent( OnRibbonToolBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonToolBarEventTableEntry(wxGetRibbonToolBarClickedEventType(), id, func));
  }
  void unbindRibbonToolBarClickedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonToolBarClickedEventType(), id) ));
  }
}

/// @nodoc
extension RibbonToolBarDropdownClickedEventBinder on WxEvtHandler {
  /// Binds a RibbonToolBarDropdownClicked event (wxEVT_RIBBONTOOLBAR_DROPDOWN_CLICKED) to [func]
  void bindRibbonToolBarDropdownClickedEvent( OnRibbonToolBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonToolBarEventTableEntry(wxGetRibbonToolBarDropdownClickedEventType(), id, func));
  }
  void unbindRibbonToolBarDropdownClickedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonToolBarDropdownClickedEventType(), id) ));
  }
}

/// Event sent from [WxRibbonToolBar]
///
/// Written in generic wxDart, so it can be used in wxDart Flutter and wxDart Native.
class WxRibbonToolBarEvent extends WxCommandEvent {
  /// Creates the event. Done in [WxRibbonToolBar]
  WxRibbonToolBarEvent( int eventType, int id, [ WxRibbonToolBar? bar ] ) :
    super( eventType, id )
  {
    _bar = bar;
  }

  WxRibbonToolBar? _bar;

  WxRibbonToolBar? getBar() => _bar;
  void setBar( WxRibbonToolBar? value ) { _bar = value; }

  /// Shows [menu] below the active tool of the bar (for dropdown events).
  ///
  /// Like [WxWindow.popupMenu] it returns a Future.
  Future<bool> popupMenu( WxMenu menu ) async {
    final bar = _bar;
    if (bar == null) return false;

    WxPoint? pos;
    final active = bar._activeTool;
    if (active != null) {
      // Find the group that contains the tool
      for (final group in bar._groups) {
        if (group.tools.any( (tool) => identical( tool, active ) )) {
          pos = WxPoint( group.position.x + active.position.x,
              group.position.y + active.position.y + active.size.height );
          break;
        }
      }
    }
    return bar.popupMenu( menu, pos: pos ?? wxDefaultPosition );
  }
}
