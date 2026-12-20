// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- TrianglePainter --------------------------

/// @nodoc

class TrianglePainter extends CustomPainter {
  TrianglePainter( this.up, { this.border = 2, this.otherBorder = 0 } );

  final bool up;
  final double border;
  final double otherBorder;

  @override
  void paint(Canvas canvas, Size size) {
    final WxColour p = wxTheApp.getSecondaryAccentColour();

    final paint = Paint()
      ..color = Color.fromARGB(p.alpha, p.red, p.green, p.blue )
      ..style = PaintingStyle.fill
      ..strokeWidth = 2.0;

    final path = Path();
    if (up) {
      path.moveTo(size.width / 2, otherBorder);
      path.lineTo(size.width, size.height-border);
      path.lineTo(0, size.height-border);
    } else {
      path.moveTo(size.width / 2, size.height-otherBorder);
      path.lineTo(size.width, border);
      path.lineTo(0, border);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    // Repaint only if the underlying properties change
    return false;
  }
}

// ------------- Helper functions for several contrls -----------

// Visual density of check boxes and radio buttons on the desktop: as small
// as Material allows, close to the native controls of the other ports
const VisualDensity _wxCompactDensity = VisualDensity(
    horizontal: VisualDensity.minimumDensity, vertical: VisualDensity.minimumDensity );

// Size of a compact check box or radio button on the desktop, the height
// of the native controls on macOS
const int _kCompactBoxSize = 18;

// Scale of the Material check box (an 18 px box) and radio button (an
// 18 px circle) on the desktop: 14 px and 16 px, as the native controls
const double _kCompactCheckScale = 14 / 18;
const double _kCompactRadioScale = 16 / 18;

// Shows the Material [toggle] (laid out in 24 x 24 with [_wxCompactDensity])
// scaled by [scale] in a box of [_kCompactBoxSize], on the desktop only
Widget _wxCompactToggle( Widget toggle, double scale ) {
  if (wxTheApp.isTouch()) return toggle;
  return SizedBox.square(
    dimension: _kCompactBoxSize.toDouble(),
    child: OverflowBox(
      minWidth: 24, maxWidth: 24, minHeight: 24, maxHeight: 24,
      child: Transform.scale( scale: scale, child: toggle ) ) );
}

// Space between a compact check box or radio button and its label
const double _kCompactLabelGap = 4;

// Size of a check box (40) and a radio button (32) in touch mode: the
// Material controls with their tap target (48) and the density of the
// platform, measured on macOS
const int _kTouchCheckSize = 40;
const int _kTouchRadioSize = 32;

// Size of [text] in the text style of the Material theme, in which Flutter
// draws the text of a control without its own font (label of a check box,
// radio button, a static text without font): 13 pt on the desktop, the
// Material default of 14 pt in touch mode, with its letter spacing and
// line height. Used for the estimates of [WxWindow._doGetBestSize].
//
// With [field], in the style of the text of a text field (bodyLarge: 14 pt
// on the desktop, 16 pt in touch mode).
Size _wxThemeTextSize( String text, { bool field = false } ) {
  if (_lightTheme == null) _updateThemeData();
  // the theme as MaterialApp applies it: with the geometry of the typography
  final theme = ThemeData.localize( _lightTheme!, Typography.englishLike2021 );
  final painter = TextPainter(
      text: TextSpan( text: text, style: field ? theme.textTheme.bodyLarge : theme.textTheme.bodyMedium ),
      textDirection: TextDirection.ltr,
      // as the Text widgets scale it (the text size of the system)
      textScaler: TextScaler.linear( wxTheApp.getTextScale() ),
      maxLines: 1 )
    ..layout();
  final size = painter.size;
  painter.dispose();
  return size;
}

// Estimated size of a check box or radio button with [label] (see
// [WxWindow._doGetBestSize]): the toggle ([touchSize] in touch mode, else
// the compact box and a gap) and the label in the text style of the theme
WxSize _wxToggleBestSize( String label, int touchSize ) {
  final touch = wxTheApp.isTouch();
  final box = touch ? touchSize : _kCompactBoxSize;
  final gap = (touch || label.isEmpty) ? 0.0 : _kCompactLabelGap;
  final text = _wxThemeTextSize( label );
  // Flutter reports the size of the built widget rounded down
  return WxSize( (box + gap + text.width).floor(), max( box.toDouble(), text.height ).floor() );
}

// ------------------------- wxControl ----------------------

/// Base class for all native controls. Do not derive in generic
/// user code from [WxControl] - use [WxWindow].
/// 
/// Main interface:
/// * [setLabel]
/// * [getLabel]
/// * [getLabelText]

abstract class WxControl extends WxWindow {
  WxControl( WxWindow parent, int id, { WxPoint pos = wxDefaultPosition, WxSize size = wxDefaultSize, int style = 0 } ) 
    : super( parent, id, pos, size, style );

  /// Sends out [WxUpdateUIEvent] events for enable, setlabel and show.
  @override
  void onInternalIdle()
  {
    super.onInternalIdle();
    
    final event = WxUpdateUIEvent( id: getId() );
    event.setEventObject( this );
    processEvent(event);
    if (event.getSetEnabled()) {
      enable( enable: event.getEnabled());
    }
    if (event.getSetText()) {
      setLabel( event.getText() );
    }
    if (event.getSetShown()) {
      show( show: event.getShown() );
    }
  }

  String _labelText = "";

  /// Sets the label of control. This can be the main text, e.g.
  /// in a [WxButton] or name associated with the control in the
  /// context of accessibilty.
  /// 
  /// May include mnemonics (&Hello for H as shortcut) for controls
  /// and platforms that support it
  @override
  void setLabel( String label ) {
    _label = label;
    _labelText = label.replaceAll(RegExp(r'&'), "" );  // TODO exclude &&
    _setState();
  }

  /// Returns the label text after removal of mnemonics (&Hello for H as shortcut)
  /// Returns the size the control needs to show a text of the size [xlen]
  /// (and [ylen], if given) in pixels, with its border, padding and buttons,
  /// e.g. a combo box for a value of known width:
  ///
  /// ```dart
  /// final combo = WxComboBox( parent, -1, choices: sizes );
  /// combo.setSize( combo.getSizeFromText( '100 %' ) );
  /// ```
  ///
  /// Text controls, combo boxes, choices, spin and search controls know
  /// their decoration, which is larger in touch mode; other controls return
  /// [wxDefaultSize], as in wxWidgets. -1 in the result means that the size
  /// in that direction is not known (use the best size).
  ///
  /// [xlen] is measured in the font of the window ([getTextExtent]); the
  /// text fields of Flutter draw the text in the style of the theme, which
  /// is taken into account.
  WxSize getSizeFromTextSize( int xlen, { int ylen = -1 } ) {
    return _doGetSizeFromTextSize( xlen, ylen );
  }

  /// Returns the size the control needs to show [text] in its font, see
  /// [getSizeFromTextSize]
  WxSize getSizeFromText( String text ) {
    final extent = getTextExtent( text );
    return getSizeFromTextSize( extent.x, ylen: extent.y );
  }

  /// Overridden by controls with a text, see [getSizeFromTextSize]
  WxSize _doGetSizeFromTextSize( int xlen, int ylen ) {
    return wxDefaultSize;
  }

  String getLabelText() {
    return _labelText;
  }

  Widget _buildControl( BuildContext context, Widget control )
  {
    _hasBeenBuiltWithinSizer = true;
    _builtWithPosition();
    return _doBuildBackgroundAndBorder(context, 
      ReportSize( 
        key: _getWidgetKey(),
        child: control, 
      onSizeChange: (size) {
        WxSize wxSize = WxSize(size.width.floor(),size.height.floor());
          // add border calculation
          _setSizeInternal(wxSize);
      }   ) );
  }
}

// ------------------------- wxNativeWindow ----------------------

/// Base class to allow adding native Flutter widgets to wxDart Flutter

abstract class WxNativeWindow extends WxControl {
/// Creates window with given parent and id
  WxNativeWindow( super.parent, super.id, { super.pos = wxDefaultPosition, super.size = wxDefaultSize, super.style = 0 } );

/// Override this to return the Flutter widget
  Widget buildWidget( BuildContext context );

/// Use this to let control generate key and focus events
  Widget doBuildSystemEventHandlers( BuildContext context, Widget child ) {
    return _doBuildSystemEventHandlers( context, child ); 
  }

/// Use this to let control generate mouse events
  Widget doBuildMouseEventHandler( BuildContext context, Widget child ) {
    return _doBuildMouseEventHandler( context, child ); 
  }

  @override
  Widget _build( BuildContext context ) {
    return _buildControl( context, buildWidget(context ) );
  }
}
