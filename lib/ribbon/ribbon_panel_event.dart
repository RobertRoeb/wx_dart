// ---------------------------------------------------------------------------
// Name:        ribbon_panel_event.dart
// Name:        include/wx/ribbon/panel.h from wxWidgets
// Purpose:     WxRibbonPanelEvent definitions for WxRibbonPanel for both
//              wxDart Native and wxDart Flutter
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- event types ----------------------

final _wxRibbonPanelExtButtonActivatedEventType = wxNewEventType();
int wxGetRibbonPanelExtButtonActivatedEventType() { return _wxRibbonPanelExtButtonActivatedEventType; }

// ------------------------- WxRibbonPanelEvent ----------------------

/// Function type for function handling [WxRibbonPanelEvent]s from [WxRibbonPanel]
typedef OnRibbonPanelEventFunc = void Function( WxRibbonPanelEvent event );

/// Event table entry for [WxRibbonPanelEvent]s.
///
/// This gets added to an [WxEvtHandler]'s event table with a call to
/// [RibbonPanelExtButtonActivatedEventBinder.bindRibbonPanelExtButtonActivatedEvent].
class WxRibbonPanelEventTableEntry extends WxEventTableEntry {
  WxRibbonPanelEventTableEntry( super.eventType, super.id, this.func );

  final OnRibbonPanelEventFunc func;

  /// Returns true if the handler matches the event
  @override
  bool matches( int eventTypeTested, int idTested ) {
    return (eventType == eventTypeTested) && ((id == wxID_ANY) || (id == idTested));
  }

  /// Gets called if event handler was found for given event
  @override
  void doCallFunction( WxEvent event ) {
    if (event is WxRibbonPanelEvent) {
      func( event );
    }
  }
}

/// @nodoc
extension RibbonPanelExtButtonActivatedEventBinder on WxEvtHandler {
  /// Binds a RibbonPanelExtButtonActivated event to [func]
  void bindRibbonPanelExtButtonActivatedEvent( OnRibbonPanelEventFunc func, int id ) {
    getEventTable().add( WxRibbonPanelEventTableEntry(wxGetRibbonPanelExtButtonActivatedEventType(), id, func));
  }
  void unbindRibbonPanelExtButtonActivatedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonPanelExtButtonActivatedEventType(), id) ));
  }
}

/// Event sent from [WxRibbonPanel]
///
/// Like [WxDataViewEvent] this is written in generic wxDart, so it can be used
/// in wxDart Flutter and wxDart Native.
class WxRibbonPanelEvent extends WxCommandEvent {
  /// Creates the event. Done in [WxRibbonPanel]
  WxRibbonPanelEvent( int eventType, int id, [ WxRibbonPanel? panel ] ) :
    super( eventType, id )
  {
    _panel = panel;
  }

  WxRibbonPanel? _panel;

  /// Returns the panel that sent this event, or null
  WxRibbonPanel? getPanel() {
    return _panel;
  }

  /// Sets the panel (done by the control)
  void setPanel( WxRibbonPanel? panel ) {
    _panel = panel;
  }
}
