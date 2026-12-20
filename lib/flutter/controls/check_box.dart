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
