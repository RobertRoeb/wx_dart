// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- WxSpinCtrl ----------------------

const int wxSP_HORIZONTAL = wxHORIZONTAL;
const int wxSP_VERTICAL = wxVERTICAL;
const int wxSP_ARROW_KEYS = 0x4000;
const int wxSP_WRAP = 0x8000;

/// Allows the user to enter an integer number with keyboard or mouse/touch.
/// 
/// This control can have very different lengths (horizontal dimension) on different
/// platforms as it sometimes has two small arrows above each other or two big arrows
/// next to each other, taking much more space. 
///  
/// Main interface:
/// * [setValue]
/// * [getValue]
/// * [setRange]
/// * [getMin]
/// * [getMax]
/// * [setIncrement]
/// * [getIncrement]
/// 
/// Example usage:
///```dart
///  final spin = WxSpinCtrl(parent, -1, '-10', initial: -10, min: -20, max: 20 /*, size: WxSize(150,-1) */);
///  spin.bindSpinCtrlEvent((event) {
///   int value = event.getPosition();
///    // same as: int value = event.getInt();
/// } ,-1);
///```
///
/// # Event emitted
/// [SpinCtrl](/wxdart/wxGetSpinCtrlEventType.html) event gets sent when the user has entered a new number. |
/// | ----------------- |
/// | void bindSpinCtrlEvent( void function( [WxSpinEvent] event ), int id ) |
/// | void unbindSpinCtrlEvent( int id ) |
/// 
/// # Window styles
/// | constant | meaning |
/// | -------- | -------- |
/// | wxSP_HORIZONTAL | wxHORIZONTAL (the default) |
/// | wxSP_VERTICAL | wxVERTICAL (not supported everywhere) |
/// | wxSP_ARROW_KEYS | 0x4000 (allow keyboard use) |
/// | wxSP_WRAP | 0x8000 (wraps number when reaching min or max) |

class WxSpinCtrl extends WxControl {

  // Size before the control is built, see WxWindow._doGetBestSize
  @override
  WxSize _doGetBestSize() => WxSize( -1, wxTheApp.isTouch() ? _kTouchSpinCtrlHeight : _wxTextFieldHeight( this ) );

  // see WxWindow.getSizeFromTextSize
  @override
  WxSize _doGetSizeFromTextSize( int xlen, int ylen ) => _spinSizeFromTextSize( this, xlen, ylen );

  /// Creates the control with text [value] and integer [min], [max] and [initial] values 
  WxSpinCtrl( super.parent, super.id, String value, { super.pos, super.size, super.style = wxSP_ARROW_KEYS, int min = 0, int max = 100, int initial = 0 } ) {
      _min = min;
      _max = max;
      _value = initial.clamp( min, max );
      _controller.text = _format();
  }

  final TextEditingController _controller = TextEditingController();
  late int _min;
  late int _max;
  late int _value;
  int _increment = 1;

  /// Returns the min value from the range
  int getMin( ) {
    return _min;
  }

  /// Returns the max value from the range
  int getMax( ) {
    return _max;
  }

  /// Sets min and max values (the range)
  void setRange( int min, int max ) {
    _min = min;
    _max = max;
    _value = _value.clamp(min,max);
    _setState();
  }

  /// Returns the increment (step wise increase). Default is 1.
  int getIncrement( ) {
    return _increment;
  }

  /// Sets the increment (step wise increase)
  void setIncrement( int inc ) {
    _increment = inc;
  }

  /// Returns the number base. Default to 10 for decimal numbers.
  /// 
  /// wxDart Native supports hexadecimal as well (16). 
  int getBase( ) {
    return 10;
  }

  /// Sets the number base. wxDart Flutter only supports decimal numbers.
  /// 
  /// wxDart Native supports hexadecimal as well (16)
  void setBase( int max ) {
  }

  /// Returns current value
  int getValue( ) {
    return _value;
  }

  /// Sets the value. Does not send an event.
  void setValue( int value ) {
    _value = value.clamp( _min, _max );
    _setState();
  }

  /// Returns the value as a String
  String getTextValue( ) {
    return _format();
  }

  /// Set text value in text field. Does nothing in wxDart Flutter.
  void setTextValue( String value ) {
  }

  String _format() => "$_value";

  // wide enough for the longest number in the range plus the buttons
  double _bestWidth() => _spinBestWidth( this, [ "$_min", "$_max" ] );

  // the user changed the value: update and send the event
  void _changeByUser( int value ) {
    if (value == _value) {
      _setState();
      return;
    }
    _value = value;
    _setState();
    final wxevent = WxSpinEvent( wxGetSpinCtrlEventType(), getId() );
    wxevent.setPosition( _value );
    wxevent.setEventObject( this );
    processEvent( wxevent );
  }

  void _step( int direction ) {
    final inc = _increment > 0 ? _increment : 1;
    int v = _value + direction * inc;
    if (v > _max) v = (hasFlag( wxSP_WRAP ) && _value == _max) ? _min : _max;
    if (v < _min) v = (hasFlag( wxSP_WRAP ) && _value == _min) ? _max : _min;
    _changeByUser( v );
  }

  String _commit( String text ) {
    final v = int.tryParse( text.trim() );
    if (v != null) _changeByUser( v.clamp( _min, _max ) );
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
      allowed: RegExp( _min < 0 ? r'^-?\d*$' : r'^\d*$' ),
      keyboardType: TextInputType.numberWithOptions( signed: _min < 0 ),
      onStep: _step,
      onCommit: _commit,
      onFocusChange: _sendFocusEvents,
      bestWidth: _bestWidth(),
    ) );
  }
}

// ------------------------- _WxSpinField ----------------------

double _spinBestWidth( WxWindow win, List<String> texts ) {
  double text = 0;
  for (final t in texts) {
    text = max( text, win.getTextExtent( '${t}0' ).x.toDouble() );
  }
  if (wxTheApp.isTouch()) {
    // the text field uses a bigger font on touch devices and has the
    // padding of the outline border; two buttons of 44 pixels
    return max( 2 * 44 + 72, text * 1.3 + 40 + 2 * 44 );
  }
  // text field padding plus two small buttons above each other
  return max( 64, text + 18 + 16 );
}

/// Size of a spin control for a text of [xlen] pixels (see
/// [WxWindow.getSizeFromTextSize]): the text field with the padding of
/// [_spinBestWidth] and two buttons of 44 pixels on both sides (touch) or
/// two small ones above each other (16 pixels)
WxSize _spinSizeFromTextSize( WxWindow win, int xlen, int ylen ) {
  final touch = wxTheApp.isTouch();
  return _wxTextFieldSizeFor( win, xlen, ylen, touch ? 40 + 2 * 44 : 18 + 16,
      touch ? _kTouchSpinCtrlHeight : _wxTextFieldHeight( win ) );
}

/// The widget used by [WxSpinCtrl] and [WxSpinCtrlDouble]: a text field
/// with two small arrow buttons on the right (desktop) or big buttons on
/// both sides (touch). The buttons repeat when held.
///
/// The typed text is committed with Enter or when the field loses the
/// focus; [onCommit] returns the text to show then (the formatted value,
/// or the old value if the text was invalid).
class _WxSpinField extends StatefulWidget {
  const _WxSpinField( {
    required this.controller,
    required this.focusNode,
    required this.text,
    required this.enabled,
    required this.bordered,
    required this.arrowKeys,
    required this.allowed,
    required this.keyboardType,
    required this.onStep,
    required this.onCommit,
    required this.onFocusChange,
    required this.bestWidth,
  } );

  final TextEditingController controller;
  final FocusNode focusNode;
  final String text;
  final bool enabled;
  final bool bordered;
  final bool arrowKeys;
  final RegExp allowed;
  final TextInputType keyboardType;
  final void Function( int direction ) onStep;
  final String Function( String text ) onCommit;
  final void Function( bool focused ) onFocusChange;
  final double bestWidth;

  @override
  State<_WxSpinField> createState() => _WxSpinFieldState();
}

class _WxSpinFieldState extends State<_WxSpinField> {

  @override
  void initState() {
    super.initState();
    if (widget.controller.text != widget.text) widget.controller.text = widget.text;
  }

  @override
  void didUpdateWidget( _WxSpinField oldWidget ) {
    super.didUpdateWidget( oldWidget );
    // the value changed (by the buttons, the arrow keys or setValue()).
    // While the user is typing, the value doesn't change, so typed text
    // is not overwritten.
    if (widget.text != oldWidget.text || !widget.focusNode.hasFocus) {
      _setText( widget.text );
    }
  }

  void _setText( String text ) {
    if (widget.controller.text == text) return;
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed( offset: text.length ) );
  }

  void _commit() {
    _setText( widget.onCommit( widget.controller.text ) );
  }

  void _step( int direction ) {
    if (!widget.enabled) return;
    // take what was typed into account first
    if (widget.controller.text != widget.text) _commit();
    widget.onStep( direction );
  }

  @override
  Widget build( BuildContext context ) {
    final touch = wxTheApp.isTouch();
    final allowed = widget.allowed;

    final field = TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      textAlign: touch ? TextAlign.center : TextAlign.start,
      textAlignVertical: TextAlignVertical.center,
      maxLines: 1,
      inputFormatters: [
        TextInputFormatter.withFunction( (oldValue, newValue) =>
          allowed.hasMatch( newValue.text ) ? newValue : oldValue ),
      ],
      decoration: widget.bordered
        ? InputDecoration(
            isDense: true,
            border: touch ? OutlineInputBorder( borderRadius: BorderRadius.circular( 8.0 ) ) : null,
          )
        : const InputDecoration.collapsed( hintText: '' ),
      onSubmitted: (_) => _commit(),
    );

    final Widget content;
    if (touch) {
      content = Row( children: [
        _WxSpinButton( up: false, size: const Size( 44, 44 ), triangle: const Size( 26, 20 ), enabled: widget.enabled, onStep: () => _step( -1 ) ),
        Expanded( child: field ),
        _WxSpinButton( up: true, size: const Size( 44, 44 ), triangle: const Size( 26, 20 ), enabled: widget.enabled, onStep: () => _step( 1 ) ),
      ] );
    } else {
      content = Row( children: [
        Expanded( child: field ),
        Column( mainAxisSize: MainAxisSize.min, children: [
          _WxSpinButton( up: true, size: const Size( 18, 13 ), triangle: const Size( 11, 8 ), enabled: widget.enabled, onStep: () => _step( 1 ) ),
          _WxSpinButton( up: false, size: const Size( 18, 13 ), triangle: const Size( 11, 8 ), enabled: widget.enabled, onStep: () => _step( -1 ) ),
        ] ),
      ] );
    }

    return Focus(
      // only listens, the focus goes to the text field
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) {
        if (!focused) _commit();
        widget.onFocusChange( focused );
      },
      onKeyEvent: (node, event) {
        if (!widget.arrowKeys) return KeyEventResult.ignored;
        if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
          _step( 1 );
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
          _step( -1 );
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      // A Row with an Expanded child needs a bounded width, and sizers like
      // WxFlexGridSizer ask for the intrinsic width (which a LayoutBuilder
      // can't answer). A sizer item with wxEXPAND or an explicit size gives
      // tight constraints, which override this width.
      child: SizedBox( width: widget.bestWidth, child: content ),
    );
  }
}

/// A small arrow button which repeats while it is held down
class _WxSpinButton extends StatefulWidget {
  const _WxSpinButton( { required this.up, required this.size, required this.triangle, required this.enabled, required this.onStep } );

  final bool up;
  final Size size;
  final Size triangle;
  final bool enabled;
  final VoidCallback onStep;

  @override
  State<_WxSpinButton> createState() => _WxSpinButtonState();
}

class _WxSpinButtonState extends State<_WxSpinButton> {
  Timer? _timer;

  void _start() {
    if (!widget.enabled) return;
    widget.onStep();
    _timer?.cancel();
    _timer = Timer( const Duration( milliseconds: 400 ), () {
      _timer = Timer.periodic( const Duration( milliseconds: 70 ), (_) => widget.onStep() );
    } );
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build( BuildContext context ) {
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _start(),
        onTapUp: (_) => _stop(),
        onTapCancel: _stop,
        child: SizedBox.fromSize(
          size: widget.size,
          child: Center(
            child: Opacity(
              opacity: widget.enabled ? 1.0 : 0.38,
              child: CustomPaint( size: widget.triangle, painter: TrianglePainter( widget.up, border: 0 ) ),
            ),
          ),
        ),
      ),
    );
  }
}
