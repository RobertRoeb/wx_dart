// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- WxCheckBox ----------------------

const int wxCHK_2STATE = 0x4000;
const int wxCHK_3STATE = 0x1000;
const int wxCHK_ALLOW_3RD_STATE_FOR_USER = 0x2000;
const int wxCHK_UNCHECKED = 0;
const int wxCHK_CHECKED = 1;
const int wxCHK_UNDETERMINED = 2;

/// Visual density of check boxes and radio buttons on the desktop: as small
/// as Material allows, close to the native controls of the other ports
const VisualDensity _wxCompactDensity = VisualDensity(
    horizontal: VisualDensity.minimumDensity, vertical: VisualDensity.minimumDensity );

/// Size of a compact check box or radio button on the desktop, the height
/// of the native controls on macOS
const int _kCompactBoxSize = 18;

/// Scale of the Material check box (an 18 px box) and radio button (an
/// 18 px circle) on the desktop: 14 px and 16 px, as the native controls
const double _kCompactCheckScale = 14 / 18;
const double _kCompactRadioScale = 16 / 18;

/// Shows the Material [toggle] (laid out in 24 x 24 with [_wxCompactDensity])
/// scaled by [scale] in a box of [_kCompactBoxSize], on the desktop only
Widget _wxCompactToggle( Widget toggle, double scale ) {
  if (wxTheApp.isTouch()) return toggle;
  return SizedBox.square(
    dimension: _kCompactBoxSize.toDouble(),
    child: OverflowBox(
      minWidth: 24, maxWidth: 24, minHeight: 24, maxHeight: 24,
      child: Transform.scale( scale: scale, child: toggle ) ) );
}

/// Space between a compact check box or radio button and its label
const double _kCompactLabelGap = 4;

/// Size of a check box (40) and a radio button (32) in touch mode: the
/// Material controls with their tap target (48) and the density of the
/// platform, measured on macOS
const int _kTouchCheckSize = 40;
const int _kTouchRadioSize = 32;

/// Size of [text] in the text style of the Material theme, in which Flutter
/// draws the text of a control without its own font (label of a check box,
/// radio button, a static text without font): 13 pt on the desktop, the
/// Material default of 14 pt in touch mode, with its letter spacing and
/// line height. Used for the estimates of [WxWindow._doGetBestSize].
///
/// With [field], in the style of the text of a text field (bodyLarge: 14 pt
/// on the desktop, 16 pt in touch mode).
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

/// Estimated size of a check box or radio button with [label] (see
/// [WxWindow._doGetBestSize]): the toggle ([touchSize] in touch mode, else
/// the compact box and a gap) and the label in the text style of the theme
WxSize _wxToggleBestSize( String label, int touchSize ) {
  final touch = wxTheApp.isTouch();
  final box = touch ? touchSize : _kCompactBoxSize;
  final gap = (touch || label.isEmpty) ? 0.0 : _kCompactLabelGap;
  final text = _wxThemeTextSize( label );
  // Flutter reports the size of the built widget rounded down
  return WxSize( (box + gap + text.width).floor(), max( box.toDouble(), text.height ).floor() );
}

/// Lets the user check a box.
/// 
/// Example usage
/// ```dart
///   final checkbox = WxCheckBox( this, -1, "Check me" );
///   checkbox.setValue( true );
/// 
///   checkbox.bindCheckboxEvent( (event) {
///     if (event.isChecked()) {
///       // do something
///     }
///   }, -1);
/// ```
/// 
/// # Event emitted
/// [Checkbox](/wxdart/wxGetCheckboxEventType.html) event gets sent when the user checks or unchecks |
/// | ----------------- |
/// | void bindCheckboxEvent( void function( [WxCommandEvent] event ), int id ) |
/// | void unbindCheckboxEvent( int id ) |
/// 
/// # Window style
/// | constant | meaning |
/// | -------- | -------- |
/// | wxCHK_2STATE | 0x4000 (2 state checkbox, the default) |
/// | wxCHK_3STATE | 0x1000 (supports intermediate state, but only programmatically) |
/// | wxCHK_ALLOW_3RD_STATE_FOR_USER | 0x2000 (supports intermediate state by the user) |
///
/// Main interface
/// * [setValue]
/// * [getValue]
/// * [isChecked]
/// * [is3rdStateAllowedForUser]
/// * [is3State]
/// * [set3StateValue]
/// * [get3StateValue]
/// * [setLabel]
/// * [getLabel]

class WxCheckBox extends WxControl {

  // Size before the control is built, see WxWindow._doGetBestSize
  @override
  WxSize _doGetBestSize() => _wxToggleBestSize( getLabel(), _kTouchCheckSize );

  WxCheckBox( super.parent, super.id, String label, { super.pos = wxDefaultPosition, super.size = wxDefaultSize, super.style = 0 } ) {
    setLabel( label );
  }

  bool? _value = false;

  /// Returns true if controls is checked
  bool isChecked( ) {
    return getValue();
  }

  /// checks for hasFlag(wxCHK_3STATE)
  bool is3State( ) {
    return hasFlag(wxCHK_3STATE);
  }

  /// checks for hasFlag(wxCHK_ALLOW_3RD_STATE_FOR_USER)
  bool is3rdStateAllowedForUser( ) {
    return hasFlag(wxCHK_ALLOW_3RD_STATE_FOR_USER);
  }

/// Returns value of tri-state checkbox
///
/// # Return value
/// | constant | meaning |
/// | -------- | -------- |
/// | wxCHK_UNCHECKED | 0 |
/// | wxCHK_CHECKED | 1 |
/// | wxCHK_UNDETERMINED | 2 |

  int get3StateValue( ) {
    if (_value == null) {
      return 2;
    }
    if (_value!) {
      return 1;
    }
    return 0;  
  }

  /// Returns true if checked
  bool getValue() {
    if (_value == null) {
      return false; // when called in tri state mode...
    } 
    return _value!;
  }

  /// Checks or unchecks control according to [state]
  void setValue( bool state ) {
    _value = state;
    _setState();
  }

/// Sets value of tri-state checkbox
///
/// # value of [state]
/// | constant | meaning |
/// | -------- | -------- |
/// | wxCHK_UNCHECKED | 0 |
/// | wxCHK_CHECKED | 1 |
/// | wxCHK_UNDETERMINED | 2 |
  void set3StateValue( int state ) {
    if (state == 0) {
      _value = false;
    } else if (state == 1) {
      _value = true;
    } else {
      _value = null;
    }
    _setState();
  }

  @override
  Widget _build(BuildContext context) {
    return 
      _buildControl( context, 
        Row(
          mainAxisSize: MainAxisSize.min, 
          children: [
            wxIsIOS() // no on macOS
            ? Checkbox.adaptive(
              value: _value, 
              tristate: hasFlag(wxCHK_3STATE),
              onChanged: isEnabled() ? _onChanged: null )
            : _wxCompactToggle( Checkbox(
              value: _value, 
              tristate: hasFlag(wxCHK_3STATE),
              // compact on the desktop, like the check boxes of the other
              // ports; big enough for a finger on touch devices
              materialTapTargetSize: wxTheApp.isTouch() ? null : MaterialTapTargetSize.shrinkWrap,
              visualDensity: wxTheApp.isTouch() ? null : _wxCompactDensity,
              onChanged: isEnabled() ? _onChanged: null ), _kCompactCheckScale ),
              if (!wxTheApp.isTouch() && _labelText.isNotEmpty) const SizedBox( width: _kCompactLabelGap ),
              Text( _labelText )
          ] ) );
  }

  void _onChanged( bool? selected)
  {
    if ((selected == null) && !hasFlag(wxCHK_ALLOW_3RD_STATE_FOR_USER))
    {
      selected = false;
    }
    _value = selected;
    _setState();
    final event = WxCommandEvent( wxGetCheckboxEventType(), getId() );
    event.setInt( get3StateValue() );
    processEvent(event);  }
}
