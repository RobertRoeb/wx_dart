// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-31
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- wxGraphicsGradientStop ----------------------

/// A colour at a position of a gradient, see [WxGraphicsGradientStops]
class WxGraphicsGradientStop {
  /// Creates a stop with [colour] at [position], from 0 (the beginning of the
  /// gradient) to 1 (its end)
  WxGraphicsGradientStop( this.colour, this.position );

  /// The colour, which may be partly or fully transparent
  WxColour colour;

  /// The position from 0 to 1
  double position;

  /// Returns the colour
  WxColour getColour() => colour;

  /// Sets the colour
  void setColour( WxColour colour ) {
    this.colour = colour;
  }

  /// Returns the position from 0 to 1
  double getPosition() => position;

  /// Sets the position from 0 to 1. Do this before adding the stop to
  /// [WxGraphicsGradientStops], which orders its stops when they are added.
  void setPosition( double position ) {
    this.position = position;
  }
}

// ------------------------- wxGraphicsGradientStops ----------------------

/// The colours of a gradient, ordered by their position
///
/// There are always a start colour at position 0 and an end colour at
/// position 1. Two stops at the same position make a sharp edge.
///
/// This class is implemented in pure Dart on all platforms.
///
/// ```dart
/// final stops = WxGraphicsGradientStops( wxRED, wxBLUE );
/// stops.add( wxYELLOW, 0.3 );
/// gc.setBrushWithLinearGradient( 0, 0, 200, 0, stops );
/// gc.drawRectangle( 0, 0, 200, 50 );
/// ```
///
/// Main interface:
/// * [add]
/// * [addStop]
/// * [getCount]
/// * [item]
/// * [setStartColour]
/// * [getStartColour]
/// * [setEndColour]
/// * [getEndColour]
///
/// See [WxGraphicsContext.setBrushWithLinearGradient] and
/// [WxGraphicsContext.setBrushWithRadialGradient]
class WxGraphicsGradientStops {
  /// Creates the stops with the colours at the start and the end of the
  /// gradient, by default transparent
  WxGraphicsGradientStops( [ WxColour? startColour, WxColour? endColour ] )
      : _stops = [
          WxGraphicsGradientStop( startColour ?? WxColour( 0, 0, 0, alpha: 0 ), 0 ),
          WxGraphicsGradientStop( endColour ?? WxColour( 0, 0, 0, alpha: 0 ), 1 ),
        ];

  final List<WxGraphicsGradientStop> _stops;

  /// Adds a stop with [colour] at [position] (from 0 to 1), behind those that
  /// are already there. The start and the end colour remain the first and the
  /// last one.
  void add( WxColour colour, double position ) {
    addStop( WxGraphicsGradientStop( colour, position ) );
  }

  /// Adds [stop] as [add] does
  void addStop( WxGraphicsGradientStop stop ) {
    if (!(stop.position >= 0 && stop.position <= 1)) {
      wxLogError( "Invalid gradient stop position ${stop.position}" );
      return;
    }
    int index = _stops.length - 1;
    while (index > 1 && _stops[index-1].position > stop.position) {
      index--;
    }
    _stops.insert( index, stop );
  }

  /// Returns the number of stops, at least 2
  int getCount() => _stops.length;

  /// Returns the stop with the index [n]
  WxGraphicsGradientStop item( int n ) => _stops[n];

  /// Sets the colour at position 0
  void setStartColour( WxColour colour ) {
    _stops.first.colour = colour;
  }

  /// Returns the colour at position 0
  WxColour getStartColour() => _stops.first.colour;

  /// Sets the colour at position 1
  void setEndColour( WxColour colour ) {
    _stops.last.colour = colour;
  }

  /// Returns the colour at position 1
  WxColour getEndColour() => _stops.last.colour;
}
