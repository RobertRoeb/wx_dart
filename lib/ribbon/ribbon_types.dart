// ---------------------------------------------------------------------------
// Name:        ribbon_types.dart
// Name:        include/wx/ribbon/bar.h from wxWidgets
// Purpose:     Common types of the ribbon bar (options, display mode, tab info)
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

/// Style flags for [WxRibbonBar] (C++: wxRibbonBarOption)
abstract final class WxRibbonBarOption {
  static const int showPageLabels = 1 << 0;
  static const int showPageIcons = 1 << 1;
  static const int flowHorizontal = 0;
  static const int flowVertical = 1 << 2;
  static const int showPanelExtButtons = 1 << 3;
  static const int showPanelMinimiseButtons = 1 << 4;
  static const int alwaysShowTabs = 1 << 5;
  static const int showToggleButton = 1 << 6;
  static const int showHelpButton = 1 << 7;
  static const int defaultStyle = flowHorizontal | showPageLabels |
      showPanelExtButtons | showToggleButton | showHelpButton;
  static const int foldbarStyle = flowVertical | showPageIcons |
      showPanelExtButtons | showPanelMinimiseButtons;
}

/// C++: wxRibbonDisplayMode (wxRIBBON_BAR_PINNED, ..._MINIMIZED, ..._EXPANDED)
enum WxRibbonDisplayMode { pinned, minimized, expanded }

/// Data of one tab of the ribbon bar (C++: wxRibbonPageTabInfo).
///
/// In C++ the tab infos are stored by value in the array, here they are references.
/// Where the C++ code copies a tab info, this must be checked in the port.
class WxRibbonPageTabInfo {
  WxRect rect = WxRect( 0, 0, 0, 0 );
  WxRibbonPage? page;
  int idealWidth = 0;
  int smallBeginNeedSeparatorWidth = 0;
  int smallMustHaveSeparatorWidth = 0;
  int minimumWidth = 0;
  bool active = false;
  bool hovered = false;
  bool highlight = false;
  bool shown = false;
  String keytip = '';
}

typedef WxRibbonPageTabInfoArray = List<WxRibbonPageTabInfo>;
