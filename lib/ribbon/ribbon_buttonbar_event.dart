// ---------------------------------------------------------------------------
// Name:        ribbon_buttonbar_event.dart
// Name:        include/wx/ribbon/buttonbar.h from wxWidgets
// Purpose:     WxRibbonButtonBarEvent definitions for WxRibbonButtonBar for both
//              wxDart Native and wxDart Flutter
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- event types ----------------------

final _wRibbonButtonBarClickedEventType = wxNewEventType();
int wxGetRibbonButtonBarClickedEventType() { return _wRibbonButtonBarClickedEventType; }
final _wRibbonButtonBarDropdownClickedEventType = wxNewEventType();
int wxGetRibbonButtonBarDropdownClickedEventType() { return _wRibbonButtonBarDropdownClickedEventType; }

// ------------------------- WxRibbonButtonBarEvent ----------------------

/// Function type for function handling [WxRibbonButtonBarEvent]s from [WxRibbonButtonBar]
typedef OnRibbonButtonBarEventFunc = void Function( WxRibbonButtonBarEvent event );

/// Event table entry for [WxRibbonButtonBarEvent]s.
class WxRibbonButtonBarEventTableEntry extends WxEventTableEntry {
  WxRibbonButtonBarEventTableEntry( super.eventType, super.id, this.func );

  final OnRibbonButtonBarEventFunc func;

  /// Returns true if the handler matches the event
  @override
  bool matches( int eventTypeTested, int idTested ) {
    return (eventType == eventTypeTested) && ((id == wxID_ANY) || (id == idTested));
  }

  /// Gets called if event handler was found for given event
  @override
  void doCallFunction( WxEvent event ) {
    if (event is WxRibbonButtonBarEvent) {
      func( event );
    }
  }
}

/// @nodoc
extension RibbonButtonBarClickedEventBinder on WxEvtHandler {
  /// Binds a RibbonButtonBarClicked event (wxEVT_RIBBONBUTTONBAR_CLICKED) to [func]
  void bindRibbonButtonBarClickedEvent( OnRibbonButtonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonButtonBarEventTableEntry(wxGetRibbonButtonBarClickedEventType(), id, func));
  }
  void unbindRibbonButtonBarClickedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonButtonBarClickedEventType(), id) ));
  }
}

/// @nodoc
extension RibbonButtonBarDropdownClickedEventBinder on WxEvtHandler {
  /// Binds a RibbonButtonBarDropdownClicked event (wxEVT_RIBBONBUTTONBAR_DROPDOWN_CLICKED) to [func]
  void bindRibbonButtonBarDropdownClickedEvent( OnRibbonButtonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonButtonBarEventTableEntry(wxGetRibbonButtonBarDropdownClickedEventType(), id, func));
  }
  void unbindRibbonButtonBarDropdownClickedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonButtonBarDropdownClickedEventType(), id) ));
  }
}

/// Event sent from [WxRibbonButtonBar]
///
/// Written in generic wxDart, so it can be used in wxDart Flutter and wxDart Native.
class WxRibbonButtonBarEvent extends WxCommandEvent {
  /// Creates the event. Done in [WxRibbonButtonBar]
  WxRibbonButtonBarEvent( int eventType, int id, [ WxRibbonButtonBar? bar, WxRibbonButtonBarButtonBase? button ] ) :
    super( eventType, id )
  {
    _bar = bar;
    _button = button;
  }

  WxRibbonButtonBar? _bar;
  WxRibbonButtonBarButtonBase? _button;

  WxRibbonButtonBar? getBar() => _bar;
  void setBar( WxRibbonButtonBar? value ) { _bar = value; }
  WxRibbonButtonBarButtonBase? getButton() => _button;
  void setButton( WxRibbonButtonBarButtonBase? value ) { _button = value; }

  /// Shows [menu] below the active button of the bar (for dropdown events).
  ///
  /// Like [WxWindow.popupMenu] it returns a Future.
  Future<bool> popupMenu( WxMenu menu ) async {
    final bar = _bar;
    if (bar == null) return false;

    WxPoint? pos;
    final active = bar._activeButton;
    if (active != null) {
      final btnRect = bar._buttonRect( active );
      // Below the button (C++: GetBottomLeft(), then y++)
      pos = WxPoint( btnRect.x, btnRect.y + btnRect.height );
    }
    return bar.popupMenu( menu, pos: pos ?? wxDefaultPosition );
  }
}
