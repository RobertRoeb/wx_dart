// ---------------------------------------------------------------------------
// Name:        ribbon_event.dart
// Name:        include/wx/ribbon/bar.h from wxWidgets
// Purpose:     WxRibbonBarEvent definitions for WxRibbonBar for both
//              wxDart Native and wxDart Flutter
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- event types ----------------------

final _wxRibbonBarPageChangedEventType = wxNewEventType();
int wxGetRibbonBarPageChangedEventType() { return _wxRibbonBarPageChangedEventType; }

final _wxRibbonBarPageChangingEventType = wxNewEventType();
int wxGetRibbonBarPageChangingEventType() { return _wxRibbonBarPageChangingEventType; }

final _wxRibbonBarTabMiddleDownEventType = wxNewEventType();
int wxGetRibbonBarTabMiddleDownEventType() { return _wxRibbonBarTabMiddleDownEventType; }

final _wxRibbonBarTabMiddleUpEventType = wxNewEventType();
int wxGetRibbonBarTabMiddleUpEventType() { return _wxRibbonBarTabMiddleUpEventType; }

final _wxRibbonBarTabRightDownEventType = wxNewEventType();
int wxGetRibbonBarTabRightDownEventType() { return _wxRibbonBarTabRightDownEventType; }

final _wxRibbonBarTabRightUpEventType = wxNewEventType();
int wxGetRibbonBarTabRightUpEventType() { return _wxRibbonBarTabRightUpEventType; }

final _wxRibbonBarTabLeftDClickEventType = wxNewEventType();
int wxGetRibbonBarTabLeftDClickEventType() { return _wxRibbonBarTabLeftDClickEventType; }

final _wxRibbonBarToggledEventType = wxNewEventType();
int wxGetRibbonBarToggledEventType() { return _wxRibbonBarToggledEventType; }

final _wxRibbonBarHelpClickEventType = wxNewEventType();
int wxGetRibbonBarHelpClickEventType() { return _wxRibbonBarHelpClickEventType; }

// ------------------------- WxRibbonBarEvent ----------------------

/// Function type for function handling [WxRibbonBarEvent]s from [WxRibbonBar]
typedef OnRibbonBarEventFunc = void Function( WxRibbonBarEvent event );

/// Event table entry for [WxRibbonBarEvent]s.
///
/// This gets added to an [WxEvtHandler]'s event table with a call to
/// e.g. [RibbonBarPageChangedEventBinder.bindRibbonBarPageChangedEvent].
class WxRibbonBarEventTableEntry extends WxEventTableEntry {
  WxRibbonBarEventTableEntry( super.eventType, super.id, this.func );

  final OnRibbonBarEventFunc func;

  /// Returns true if the handler matches the event
  @override
  bool matches( int eventTypeTested, int idTested ) {
    return (eventType == eventTypeTested) && ((id == wxID_ANY) || (id == idTested));
  }

  /// Gets called if event handler was found for given event
  @override
  void doCallFunction( WxEvent event ) {
    if (event is WxRibbonBarEvent) {
      func( event );
    }
  }
}

/// @nodoc
extension RibbonBarPageChangedEventBinder on WxEvtHandler {
  /// Binds a RibbonBarPageChanged event to [func]
  void bindRibbonBarPageChangedEvent( OnRibbonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonBarEventTableEntry(wxGetRibbonBarPageChangedEventType(), id, func));
  }
  void unbindRibbonBarPageChangedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBarPageChangedEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBarPageChangingEventBinder on WxEvtHandler {
  /// Binds a RibbonBarPageChanging event to [func]. The event can be vetoed.
  void bindRibbonBarPageChangingEvent( OnRibbonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonBarEventTableEntry(wxGetRibbonBarPageChangingEventType(), id, func));
  }
  void unbindRibbonBarPageChangingEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBarPageChangingEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBarTabMiddleDownEventBinder on WxEvtHandler {
  void bindRibbonBarTabMiddleDownEvent( OnRibbonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonBarEventTableEntry(wxGetRibbonBarTabMiddleDownEventType(), id, func));
  }
  void unbindRibbonBarTabMiddleDownEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBarTabMiddleDownEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBarTabMiddleUpEventBinder on WxEvtHandler {
  void bindRibbonBarTabMiddleUpEvent( OnRibbonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonBarEventTableEntry(wxGetRibbonBarTabMiddleUpEventType(), id, func));
  }
  void unbindRibbonBarTabMiddleUpEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBarTabMiddleUpEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBarTabRightDownEventBinder on WxEvtHandler {
  void bindRibbonBarTabRightDownEvent( OnRibbonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonBarEventTableEntry(wxGetRibbonBarTabRightDownEventType(), id, func));
  }
  void unbindRibbonBarTabRightDownEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBarTabRightDownEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBarTabRightUpEventBinder on WxEvtHandler {
  void bindRibbonBarTabRightUpEvent( OnRibbonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonBarEventTableEntry(wxGetRibbonBarTabRightUpEventType(), id, func));
  }
  void unbindRibbonBarTabRightUpEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBarTabRightUpEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBarTabLeftDClickEventBinder on WxEvtHandler {
  void bindRibbonBarTabLeftDClickEvent( OnRibbonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonBarEventTableEntry(wxGetRibbonBarTabLeftDClickEventType(), id, func));
  }
  void unbindRibbonBarTabLeftDClickEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBarTabLeftDClickEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBarToggledEventBinder on WxEvtHandler {
  void bindRibbonBarToggledEvent( OnRibbonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonBarEventTableEntry(wxGetRibbonBarToggledEventType(), id, func));
  }
  void unbindRibbonBarToggledEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBarToggledEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBarHelpClickEventBinder on WxEvtHandler {
  void bindRibbonBarHelpClickEvent( OnRibbonBarEventFunc func, int id ) {
    getEventTable().add( WxRibbonBarEventTableEntry(wxGetRibbonBarHelpClickEventType(), id, func));
  }
  void unbindRibbonBarHelpClickEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBarHelpClickEventType(), id) ));
  }
}

/// Event sent from [WxRibbonBar]
///
/// Like [WxDataViewEvent] this is written in generic wxDart, so it can be used
/// in wxDart Flutter and wxDart Native.
class WxRibbonBarEvent extends WxNotifyEvent {
  /// Creates the event. Done in [WxRibbonBar]
  WxRibbonBarEvent( int eventType, int id, [ WxRibbonPage? page ] ) :
    super( eventType, id )
  {
    _page = page;
  }

  WxRibbonPage? _page;

  /// Returns the page associated with this event, or null
  WxRibbonPage? getPage() {
    return _page;
  }

  /// Sets the page (done by the control)
  void setPage( WxRibbonPage? page ) {
    _page = page;
  }
}
