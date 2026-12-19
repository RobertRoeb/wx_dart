// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';


// ------------------------- WxSpinCtrlDouble ----------------------

/// Allows the user to enter an double number with keyboard or mouse/touch.
/// 
/// In wxDart Native, the change proposed by the control can be vetoed
/// using [WxSpinDoubleEvent.veto]. This is not yet implemented in wxDart Flutter.
/// 
/// Example usage:
///```dart
///  final spin = WxSpinCtrlDouble(parent, -1, '-10.0', initial: -10, min: -20, max: 20 /*, size: WxSize(150,-1) */);
///  spin.bindSpinCtrlDoubleEvent((event) {
///   double value = event.getValue();
/// } ,-1);
///```
///
/// # Event emitted
/// [SpinCtrlDouble](/wxdart/wxGetSpinCtrlDoubleEventType.html) event gets sent when the user has entered a new number. |
/// | ----------------- |
/// | void bindSpinCtrlDoubleEvent( void function( [WxSpinDoubleEvent] event ), int id ) |
/// | void unbindSpinCtrlDoubleEvent( int id ) |
/// 
/// # Window styles
/// | constant | meaning |
/// | -------- | -------- |
/// | wxSP_HORIZONTAL | wxHORIZONTAL |
/// | wxSP_VERTICAL | wxVERTICAL |
/// | wxSP_ARROW_KEYS | 0x4000 |
/// | wxSP_WRAP | 0x8000 |

class WxSpinCtrlDouble extends WxControl {

  // Size before the control is built, see WxWindow._doGetBestSize
  @override
  WxSize _doGetBestSize() => WxSize( -1, wxTheApp.isTouch() ? _kTouchSpinCtrlHeight : _wxTextFieldHeight( this ) );

  // see WxWindow.getSizeFromTextSize
  @override
  WxSize _doGetSizeFromTextSize( int xlen, int ylen ) => _spinSizeFromTextSize( this, xlen, ylen );

  /// Creates the control with text [value] and double [min], [max] and [initial] values 
  WxSpinCtrlDouble( super.parent, super.id, String value, { super.pos, super.size, 
                    super.style = wxSP_ARROW_KEYS, double min = 0, double max = 100, double initial = 0, double inc = 0} ) {
      _min = min;
      _max = max;
      _value = initial.clamp( min, max );
      _increment= inc;
      _controller.text = _format();
  }

  final TextEditingController _controller = TextEditingController();
  late double _min;
  late double _max;
  late double _value;
  late double _increment;
  int _decimals = -1;   // -1: as many as the increment has

  /// Returns the min value from the range
  double getMin( ) {
    return _min;
  }

  /// Returns the max value from the range
  double getMax( ) {
    return _max;
  }

  /// Sets min and max values (the range)
  void setRange( double min, double max ) {
    _min = min;
    _max = max;
    _value = _value.clamp(min,max);
    _setState();
  }

  /// Returns the number of decimals shown
  int getDigits( ) {
    return _digits();
  }

  /// Sets the number of decimals shown
  void setDigits( int decimals ) {
    _decimals = decimals;
    _setState();
  }

  /// Returns the increment (step wise increase). Default is 1.
  double getIncrement( ) {
    return _increment > 0 ? _increment : 1.0;
  }

  /// Sets the increment (step wise increase)
  void setIncrement( double inc ) {
    _increment = inc;
    _setState();
  }

  /// Returns current value
  double getValue( ) {
    return _value;
  }

  /// Sets the value. Does not send an event.
  void setValue( double value ) {
    _value = value.clamp( _min, _max );
    _setState();
  }

  /// Returns the current value as a String, formatted with
  /// the number digits set by [setDigits].
  String getTextValue( ) {
    return _format();
  }

  // the digits set with setDigits(), otherwise those of the increment
  int _digits() {
    if (_decimals >= 0) return min( _decimals, 20 );
    final text = getIncrement().toString();
    if (!text.contains( '.' ) || text.contains( 'e' )) return 0;
    return text.split( '.' )[1].replaceAll( RegExp( r'0+$' ), '' ).length;
  }

  // with the decimal separator of wxGetUILocale()
  String _format() => wxGetUILocale()._formatDouble( _value, _digits() );

  double _round( double v ) => double.parse( v.toStringAsFixed( _digits() ) );

  // the user changed the value: update and send the event
  void _changeByUser( double value ) {
    if (value == _value) {
      _setState();
      return;
    }
    _value = value;
    _setState();
    final wxevent = WxSpinDoubleEvent( wxGetSpinCtrlDoubleEventType(), getId(), value: _value );
    wxevent.setEventObject( this );
    processEvent( wxevent );
  }

  void _step( int direction ) {
    double v = _round( _value + direction * getIncrement() );
    if (v > _max) v = (hasFlag( wxSP_WRAP ) && _value == _max) ? _min : _max;
    if (v < _min) v = (hasFlag( wxSP_WRAP ) && _value == _min) ? _max : _min;
    _changeByUser( v );
  }

  String _commit( String text ) {
    // the decimal separator of the locale; also a point or a comma
    final v = wxGetUILocale()._parseDouble( text ) ?? double.tryParse( text.trim().replaceAll( ',', '.' ) );
    if (v != null) _changeByUser( _round( v ).clamp( _min, _max ) );
    return _format();
  }

  @override
  Widget _build( BuildContext context )
  {
    _focusNode ??= FocusNode();
    return _buildControl( context, _WxSpinField(
      controller: _controller,
      focusNode: _focusNode!,
      text: _format(),
      enabled: isEnabled(),
      bordered: !(hasFlag( wxBORDER_NONE ) || hasFlag( wxBORDER_SIMPLE )),
      arrowKeys: hasFlag( wxSP_ARROW_KEYS ),
      allowed: RegExp( _min < 0 ? r'^-?\d*[.,]?\d*$' : r'^\d*[.,]?\d*$' ),
      keyboardType: TextInputType.numberWithOptions( signed: _min < 0, decimal: true ),
      onStep: _step,
      onCommit: _commit,
      onFocusChange: _sendFocusEvents,
      bestWidth: _spinBestWidth( this, [ _min.toStringAsFixed( _digits() ), _max.toStringAsFixed( _digits() ) ] ),
    ) );
  }
}
