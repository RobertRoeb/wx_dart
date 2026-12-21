// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxStaticText ----------------------

const int wxST_NO_AUTORESIZE = 0x0001;
const int wxST_WRAP = 0x0002;
const int wxST_ELLIPSIZE_START = 0x0004;
const int wxST_ELLIPSIZE_MIDDLE = 0x0008;
const int wxST_ELLIPSIZE_END = 0x0010;
/// Proposed for wxWidgets: the text can be selected with the mouse and
/// copied (and translated by the browser in wxDart Web)
const int wxST_SELECTABLE = 0x0020;

/// Represents static text on screen.
///
///
/// Example usage
/// ```dart
///   final label = WxStaticText( this, -1, "Information" );
/// ```
///
/// Main interface
/// * [setLabel]
/// * [getLabel]
/// * [wrap]
/// 
/// # Window syle
/// 
/// | constant | meaning |
/// | -------- | -------- |
/// | wxST_NO_AUTORESIZE | 0x0001 (not implemented in wxDart Flutter|
/// | wxST_WRAP | 0x0002 |
/// | wxST_ELLIPSIZE_START | 0x0004 |
/// | wxST_ELLIPSIZE_MIDDLE | 0x0008 |
/// | wxST_ELLIPSIZE_END | 0x0010 |

class WxStaticText extends WxControl {

  // Size before the control is built, see WxWindow._doGetBestSize
  @override
  WxSize _doGetBestSize() {
    // One line of text, laid out with the strut of the font (4 pixels
    // higher than the text extent); wrapped text has no natural size
    if (hasFlag( wxST_WRAP ) || _labelText.contains( '\n' )) return wxDefaultSize;
    if (_font == null) {
      // drawn in the text style of the theme (13 pt, 14 pt in touch mode)
      final size = _wxThemeTextSize( _labelText.isEmpty ? 'Hg' : _labelText );
      return WxSize( _labelText.isEmpty ? 0 : size.width.floor(), size.height.floor() );
    }
    final extent = getTextExtent( _labelText.isEmpty ? 'Hg' : _labelText );
    return WxSize( _labelText.isEmpty ? 0 : extent.x + 1, extent.y + 4 );
  }

  WxStaticText( super.parent, super.id, String label, { super.pos = wxDefaultPosition, super.size = wxDefaultSize, super.style = 0 } ) 
  {
    setLabel( label );
  }

  // set by wrap(), -1 for none
  int _wrapWidth = -1;

  /// Wraps the text at [width] pixels
  void wrap( int width ) {
    _style |= wxST_WRAP;
    _wrapWidth = width;
    _setState();
  }

  int _headingLevel = 0;

  /// Marks the text as a heading of the given [level] (1 to 6), or as normal
  /// text with 0: a heading for screen readers (and an <h1> to <h6> when
  /// running in a browser), an <h1> to <h6> element in wxDart Web, no effect
  /// in wxDart Native so far. The look doesn't change, see [WxFont.heading].
  void setHeadingLevel( int level ) {
    _headingLevel = (level >= 1 && level <= 6) ? level : 0;
    _setState();
  }

  /// Returns the level set with [setHeadingLevel], 0 if not a heading
  int getHeadingLevel() => _headingLevel;

  @override
  Widget _build( BuildContext context ) {
    final TextStyle? textStyle = _convertTextStyle( _foregroundColour, _font);
    final Widget text = hasFlag(wxST_SELECTABLE)
      // the text can be selected with the mouse and copied; an ellipsis
      // makes no sense here, as one would copy the whole text anyway
      ? SelectableText( _labelText,
          maxLines: hasFlag(wxST_WRAP) ? null : 1,
          style: textStyle )
      : Text( _labelText, 
      maxLines: hasFlag(wxST_WRAP) ? null : 1,
      overflow: ((wxST_ELLIPSIZE_START|wxST_ELLIPSIZE_MIDDLE|wxST_ELLIPSIZE_END) & _style != 0) ? TextOverflow.ellipsis : null,
          style: textStyle );
    Widget result = hasFlag(wxST_WRAP) ? _WrapIntrinsics( child: text ) : text;
    if (_wrapWidth > 0) {
      result = SizedBox( width: _wrapWidth.toDouble(), child: text );
    }
    if (_headingLevel > 0) {
      result = Semantics( header: true, headingLevel: _headingLevel, child: result );
    }
    return _buildControl( context, result );
  }
}

/// A wrapping text adapts to the width it gets, as in wxWidgets, so it
/// does not ask for the width of its unwrapped text: otherwise the longest
/// paragraph would make an [IntrinsicWidth] (used by [WxColumn] with
/// wxEXPAND items) as wide as the text in one line.
class _WrapIntrinsics extends SingleChildRenderObjectWidget {
  const _WrapIntrinsics({ required super.child });

  @override
  RenderObject createRenderObject( BuildContext context ) => _RenderWrapIntrinsics();
}

class _RenderWrapIntrinsics extends RenderProxyBox {
  // the longest word instead of the whole text in one line
  @override
  double computeMaxIntrinsicWidth( double height ) =>
      child?.getMinIntrinsicWidth( height ) ?? 0.0;
}
