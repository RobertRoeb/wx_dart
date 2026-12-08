// ---------------------------------------------------------------------------
// Name:        ribbon_backstage_event.dart
// Purpose:     WxRibbonBackstageEvent definitions for WxRibbonBackstage and
//              WxRibbonBackstageList for both wxDart Native and wxDart Flutter
// Copyright:   (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- event types ----------------------

final _wxRibbonBackstageItemClickedEventType = wxNewEventType();
int wxGetRibbonBackstageItemClickedEventType() { return _wxRibbonBackstageItemClickedEventType; }
final _wxRibbonBackstageListClickedEventType = wxNewEventType();
int wxGetRibbonBackstageListClickedEventType() { return _wxRibbonBackstageListClickedEventType; }
final _wxRibbonBackstageOpenedEventType = wxNewEventType();
int wxGetRibbonBackstageOpenedEventType() { return _wxRibbonBackstageOpenedEventType; }
final _wxRibbonBackstageClosedEventType = wxNewEventType();
int wxGetRibbonBackstageClosedEventType() { return _wxRibbonBackstageClosedEventType; }

// ------------------------- WxRibbonBackstageEvent ----------------------

/// Function type for function handling [WxRibbonBackstageEvent]s
typedef OnRibbonBackstageEventFunc = void Function( WxRibbonBackstageEvent event );

/// Event table entry for [WxRibbonBackstageEvent]s.
class WxRibbonBackstageEventTableEntry extends WxEventTableEntry {
  WxRibbonBackstageEventTableEntry( super.eventType, super.id, this.func );

  final OnRibbonBackstageEventFunc func;

  /// Returns true if the handler matches the event
  @override
  bool matches( int eventTypeTested, int idTested ) {
    return (eventType == eventTypeTested) && ((id == wxID_ANY) || (id == idTested));
  }

  /// Gets called if event handler was found for given event
  @override
  void doCallFunction( WxEvent event ) {
    if (event is WxRibbonBackstageEvent) {
      func( event );
    }
  }
}

/// @nodoc
extension RibbonBackstageItemClickedEventBinder on WxEvtHandler {
  /// Binds a RibbonBackstageItemClicked event to [func]. [id] is the id of the item.
  void bindRibbonBackstageItemClickedEvent( OnRibbonBackstageEventFunc func, int id ) {
    getEventTable().add( WxRibbonBackstageEventTableEntry(wxGetRibbonBackstageItemClickedEventType(), id, func));
  }
  void unbindRibbonBackstageItemClickedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBackstageItemClickedEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBackstageListClickedEventBinder on WxEvtHandler {
  /// Binds a RibbonBackstageListClicked event to [func]. [id] is the id of the list.
  void bindRibbonBackstageListClickedEvent( OnRibbonBackstageEventFunc func, int id ) {
    getEventTable().add( WxRibbonBackstageEventTableEntry(wxGetRibbonBackstageListClickedEventType(), id, func));
  }
  void unbindRibbonBackstageListClickedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBackstageListClickedEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBackstageOpenedEventBinder on WxEvtHandler {
  /// Binds a RibbonBackstageOpened event to [func]
  void bindRibbonBackstageOpenedEvent( OnRibbonBackstageEventFunc func, int id ) {
    getEventTable().add( WxRibbonBackstageEventTableEntry(wxGetRibbonBackstageOpenedEventType(), id, func));
  }
  void unbindRibbonBackstageOpenedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBackstageOpenedEventType(), id) ));
  }
}

/// @nodoc
extension RibbonBackstageClosedEventBinder on WxEvtHandler {
  /// Binds a RibbonBackstageClosed event to [func]
  void bindRibbonBackstageClosedEvent( OnRibbonBackstageEventFunc func, int id ) {
    getEventTable().add( WxRibbonBackstageEventTableEntry(wxGetRibbonBackstageClosedEventType(), id, func));
  }
  void unbindRibbonBackstageClosedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonBackstageClosedEventType(), id) ));
  }
}

/// Event sent from [WxRibbonBackstage] and [WxRibbonBackstageList]
///
/// Written in generic wxDart, so it can be used in wxDart Flutter and wxDart Native.
class WxRibbonBackstageEvent extends WxCommandEvent {
  /// Creates the event. Done in [WxRibbonBackstage] and [WxRibbonBackstageList]
  WxRibbonBackstageEvent( int eventType, int id,
      [ WxRibbonBackstage? backstage, int index = -1, WxRibbonBackstageListEntry? entry ] ) :
    super( eventType, id )
  {
    _backstage = backstage;
    _index = index;
    _entry = entry;
  }

  WxRibbonBackstage? _backstage;
  int _index = -1;
  WxRibbonBackstageListEntry? _entry;

  /// Returns the backstage that sent this event or contains the list, or null
  WxRibbonBackstage? getBackstage() => _backstage;

  /// For list events: the index of the clicked entry, otherwise -1
  int getIndex() => _index;

  /// For list events: the clicked entry, otherwise null
  WxRibbonBackstageListEntry? getEntry() => _entry;
}
