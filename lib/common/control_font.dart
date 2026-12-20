// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-20
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// [font] enlarged as controls enlarge their text ([WxApp.getTextScale]).
// Text drawn with a WxDC keeps the size of its font, so the controls of
// wxDart that draw their own labels with a DC (ribbon, header control,
// data view, the menu bar of wxDart Flutter) set their fonts through this,
// to grow like the other controls on touch devices or with a larger text
// size of the system.
WxFont _wxControlFont( WxFont font ) {
  final scale = wxTheApp.getTextScale();
  return scale == 1.0 ? font : font.scaled( scale );
}
