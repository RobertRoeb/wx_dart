// ---------------------------------------------------------------------------
// Name:        ribbon_gallery_event.dart
// Name:        include/wx/ribbon/gallery.h from wxWidgets
// Purpose:     WxRibbonGalleryEvent definitions for WxRibbonGallery for both
//              wxDart Native and wxDart Flutter
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- event types ----------------------

final _wRibbonGalleryHoverChangedEventType = wxNewEventType();
int wxGetRibbonGalleryHoverChangedEventType() { return _wRibbonGalleryHoverChangedEventType; }
final _wRibbonGallerySelectedEventType = wxNewEventType();
int wxGetRibbonGallerySelectedEventType() { return _wRibbonGallerySelectedEventType; }
final _wRibbonGalleryClickedEventType = wxNewEventType();
int wxGetRibbonGalleryClickedEventType() { return _wRibbonGalleryClickedEventType; }

// ------------------------- WxRibbonGalleryEvent ----------------------

/// Function type for function handling [WxRibbonGalleryEvent]s from [WxRibbonGallery]
typedef OnRibbonGalleryEventFunc = void Function( WxRibbonGalleryEvent event );

/// Event table entry for [WxRibbonGalleryEvent]s.
class WxRibbonGalleryEventTableEntry extends WxEventTableEntry {
  WxRibbonGalleryEventTableEntry( super.eventType, super.id, this.func );

  final OnRibbonGalleryEventFunc func;

  /// Returns true if the handler matches the event
  @override
  bool matches( int eventTypeTested, int idTested ) {
    return (eventType == eventTypeTested) && ((id == wxID_ANY) || (id == idTested));
  }

  /// Gets called if event handler was found for given event
  @override
  void doCallFunction( WxEvent event ) {
    if (event is WxRibbonGalleryEvent) {
      func( event );
    }
  }
}

/// @nodoc
extension RibbonGalleryHoverChangedEventBinder on WxEvtHandler {
  /// Binds a RibbonGalleryHoverChanged event (wxEVT_RIBBONGALLERY_HOVER_CHANGED) to [func]
  void bindRibbonGalleryHoverChangedEvent( OnRibbonGalleryEventFunc func, int id ) {
    getEventTable().add( WxRibbonGalleryEventTableEntry(wxGetRibbonGalleryHoverChangedEventType(), id, func));
  }
  void unbindRibbonGalleryHoverChangedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonGalleryHoverChangedEventType(), id) ));
  }
}

/// @nodoc
extension RibbonGallerySelectedEventBinder on WxEvtHandler {
  /// Binds a RibbonGallerySelected event (wxEVT_RIBBONGALLERY_SELECTED) to [func]
  void bindRibbonGallerySelectedEvent( OnRibbonGalleryEventFunc func, int id ) {
    getEventTable().add( WxRibbonGalleryEventTableEntry(wxGetRibbonGallerySelectedEventType(), id, func));
  }
  void unbindRibbonGallerySelectedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonGallerySelectedEventType(), id) ));
  }
}

/// @nodoc
extension RibbonGalleryClickedEventBinder on WxEvtHandler {
  /// Binds a RibbonGalleryClicked event (wxEVT_RIBBONGALLERY_CLICKED) to [func]
  void bindRibbonGalleryClickedEvent( OnRibbonGalleryEventFunc func, int id ) {
    getEventTable().add( WxRibbonGalleryEventTableEntry(wxGetRibbonGalleryClickedEventType(), id, func));
  }
  void unbindRibbonGalleryClickedEvent( int id ) {
    getEventTable().remove( getEventTable().lastWhere( (entry) => entry.matches(wxGetRibbonGalleryClickedEventType(), id) ));
  }
}

/// Event sent from [WxRibbonGallery]
///
/// Written in generic wxDart, so it can be used in wxDart Flutter and wxDart Native.
class WxRibbonGalleryEvent extends WxCommandEvent {
  /// Creates the event. Done in [WxRibbonGallery]
  WxRibbonGalleryEvent( int eventType, int id, [ WxRibbonGallery? gallery, WxRibbonGalleryItem? item ] ) :
    super( eventType, id )
  {
    _gallery = gallery;
    _item = item;
  }

  WxRibbonGallery? _gallery;
  WxRibbonGalleryItem? _item;

  WxRibbonGallery? getGallery() => _gallery;
  void setGallery( WxRibbonGallery? value ) { _gallery = value; }
  WxRibbonGalleryItem? getGalleryItem() => _item;
  void setGalleryItem( WxRibbonGalleryItem? value ) { _item = value; }
}
