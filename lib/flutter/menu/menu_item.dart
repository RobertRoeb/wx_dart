// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxMenuItem ----------------------

/// Small helper class when creating menus
/// 
/// Instances of this class get returned when adding items to a menu
/// ([WxMenu.append]), but you don't usually need to keep them. 
/// However, you can keep them to enable or disable or otherwise
/// change a menu item after its initial creation.
/// 
/// You create a [WxMenuItem] directly and use [WxMenu.appendItem] but
/// you must not re-use the item instance for the next menu item. There
/// is no copy-on-write.

class WxMenuItem extends WxObject {
  WxMenuItem( WxMenu? parent, { int id = wxID_SEPARATOR, String text="", this.help = "", int kind = wxITEM_NORMAL, WxMenu? subMenu } )
  {
    _id = id;
    if (_id == wxID_ANY) {
      _id = _wxNewControlId();
    }
    _subMenu = subMenu;
    _parent = parent;
    _kind = kind;
    _parseLabel( text );
  }

  // Splits the label into the text and the key short cut
  void _parseLabel( String label ) {
    _label = label;
    _text = label;
    _shortcutText = "";
    _shortcut = null;
    key = "";
    hasAlt = hasCtrl = hasMeta = hasShift = false;
    int indexOfT = _text.indexOf("\t");
    if (indexOfT >= 0) {
      _shortcutText = _text.substring(indexOfT+1,_text.length).trim();
      _text = _text.substring( 0, indexOfT );
    }
    int indexOfAnd = _text.indexOf("&");
    if (indexOfAnd >= 0) {
      _text = "${_text.substring(0,indexOfAnd)}${_text.substring(indexOfAnd+1,_text.length)}";
    }
    if (_shortcutText.isEmpty) return;

    // split "Ctrl-Shift-S" or "Ctrl+-" into modifiers and key
    key = _shortcutText;
    String modifiers = "";
    for (int i = _shortcutText.length-2; i >= 0; i--) {
      if (_shortcutText[i] == "-" || _shortcutText[i] == "+") {
        modifiers = _shortcutText.substring(0,i).toLowerCase();
        key = _shortcutText.substring(i+1);
        break;
      }
    }
    _shortcut = _keyFromName( key );
    hasCtrl = modifiers.contains("ctrl") || modifiers.contains("cmd");
    hasAlt = modifiers.contains("alt");
    hasMeta = modifiers.contains("meta");
    hasShift = modifiers.contains("shift");
  }

  // Returns the key with the [name] used in key short cuts, in upper or lower
  // case, or null if there is none. The names are those of wxWidgets.
  static LogicalKeyboardKey? _keyFromName( String name ) {
    final lower = name.toLowerCase();
    if (lower.length == 1) {
      // the ID of a key with a character is that character
      final code = lower.codeUnitAt(0);
      return LogicalKeyboardKey.findKeyByKeyId( code ) ?? LogicalKeyboardKey( code );
    }
    return _namedKeys[lower];
  }

  static final Map<String, LogicalKeyboardKey> _namedKeys = {
    "f1": LogicalKeyboardKey.f1,
    "f2": LogicalKeyboardKey.f2,
    "f3": LogicalKeyboardKey.f3,
    "f4": LogicalKeyboardKey.f4,
    "f5": LogicalKeyboardKey.f5,
    "f6": LogicalKeyboardKey.f6,
    "f7": LogicalKeyboardKey.f7,
    "f8": LogicalKeyboardKey.f8,
    "f9": LogicalKeyboardKey.f9,
    "f10": LogicalKeyboardKey.f10,
    "f11": LogicalKeyboardKey.f11,
    "f12": LogicalKeyboardKey.f12,
    "f13": LogicalKeyboardKey.f13,
    "f14": LogicalKeyboardKey.f14,
    "f15": LogicalKeyboardKey.f15,
    "f16": LogicalKeyboardKey.f16,
    "f17": LogicalKeyboardKey.f17,
    "f18": LogicalKeyboardKey.f18,
    "f19": LogicalKeyboardKey.f19,
    "f20": LogicalKeyboardKey.f20,
    "f21": LogicalKeyboardKey.f21,
    "f22": LogicalKeyboardKey.f22,
    "f23": LogicalKeyboardKey.f23,
    "f24": LogicalKeyboardKey.f24,

    "del": LogicalKeyboardKey.delete,
    "delete": LogicalKeyboardKey.delete,
    "ins": LogicalKeyboardKey.insert,
    "insert": LogicalKeyboardKey.insert,
    "back": LogicalKeyboardKey.backspace,
    "backspace": LogicalKeyboardKey.backspace,
    "enter": LogicalKeyboardKey.enter,
    "return": LogicalKeyboardKey.enter,
    "esc": LogicalKeyboardKey.escape,
    "escape": LogicalKeyboardKey.escape,
    "tab": LogicalKeyboardKey.tab,
    "space": LogicalKeyboardKey.space,

    "home": LogicalKeyboardKey.home,
    "end": LogicalKeyboardKey.end,
    "pgup": LogicalKeyboardKey.pageUp,
    "pageup": LogicalKeyboardKey.pageUp,
    "page up": LogicalKeyboardKey.pageUp,
    "pgdn": LogicalKeyboardKey.pageDown,
    "pagedown": LogicalKeyboardKey.pageDown,
    "page down": LogicalKeyboardKey.pageDown,
    "left": LogicalKeyboardKey.arrowLeft,
    "right": LogicalKeyboardKey.arrowRight,
    "up": LogicalKeyboardKey.arrowUp,
    "down": LogicalKeyboardKey.arrowDown,

    "cancel": LogicalKeyboardKey.cancel,
    "clear": LogicalKeyboardKey.clear,
    "menu": LogicalKeyboardKey.contextMenu,
    "windows_menu": LogicalKeyboardKey.contextMenu,
    "pause": LogicalKeyboardKey.pause,
    "capital": LogicalKeyboardKey.capsLock,
    "select": LogicalKeyboardKey.select,
    "print": LogicalKeyboardKey.print,
    "execute": LogicalKeyboardKey.execute,
    "snapshot": LogicalKeyboardKey.printScreen,
    "help": LogicalKeyboardKey.help,
    "num_lock": LogicalKeyboardKey.numLock,
    "num lock": LogicalKeyboardKey.numLock,
    "scroll_lock": LogicalKeyboardKey.scrollLock,
    "scroll lock": LogicalKeyboardKey.scrollLock,

    // the number pad (without Num Lock its keys are the usual Home, Left, ...)
    "kp_0": LogicalKeyboardKey.numpad0,
    "kp_1": LogicalKeyboardKey.numpad1,
    "kp_2": LogicalKeyboardKey.numpad2,
    "kp_3": LogicalKeyboardKey.numpad3,
    "kp_4": LogicalKeyboardKey.numpad4,
    "kp_5": LogicalKeyboardKey.numpad5,
    "kp_6": LogicalKeyboardKey.numpad6,
    "kp_7": LogicalKeyboardKey.numpad7,
    "kp_8": LogicalKeyboardKey.numpad8,
    "kp_9": LogicalKeyboardKey.numpad9,
    "kp_enter": LogicalKeyboardKey.numpadEnter,
    "kp_equal": LogicalKeyboardKey.numpadEqual,
    "kp_add": LogicalKeyboardKey.numpadAdd,
    "add": LogicalKeyboardKey.numpadAdd,
    "kp_subtract": LogicalKeyboardKey.numpadSubtract,
    "subtract": LogicalKeyboardKey.numpadSubtract,
    "kp_multiply": LogicalKeyboardKey.numpadMultiply,
    "multiply": LogicalKeyboardKey.numpadMultiply,
    "kp_divide": LogicalKeyboardKey.numpadDivide,
    "divide": LogicalKeyboardKey.numpadDivide,
    "kp_decimal": LogicalKeyboardKey.numpadDecimal,
    "decimal": LogicalKeyboardKey.numpadDecimal,
    "kp_separator": LogicalKeyboardKey.numpadComma,
    "separator": LogicalKeyboardKey.numpadComma,
  };

  // The key presses that select this item. Shift is part of the key for many
  // symbols (which ones depends on the keyboard), so it is only required if
  // asked for.
  List<SingleActivator> _getActivators() {
    if (_shortcut == null) return const [];
    final isSymbol = key.length == 1 && !RegExp( "[a-zA-Z0-9]" ).hasMatch( key );
    return [
      for (final shift in (isSymbol && !hasShift) ? [ false, true ] : [ hasShift ])
        SingleActivator( _shortcut!, control: hasCtrl, alt: hasAlt, meta: hasMeta, shift: shift )
    ];
  }
 
  late int _kind;
  WxMenu? _parent;
  WxMenu? _subMenu;
  late int _id;
  late String _text;
  String _label = "";
  bool hasAlt = false;
  bool hasCtrl = false;
  bool hasShift = false;
  bool hasMeta = false;
  String key = "";
  String help;
  bool _enabled = true;
  WxBitmapBundle? _bundle;
  WxBitmap? _bitmap;
  bool _isChecked = false;
  LogicalKeyboardKey? _shortcut;
  String _shortcutText = "";

  /// Returns the ID
  int getId() {
    return _id;
  }

  /// Returns the item's text
  String getText() {
    return _text;
  }

/// Returns the kind of the item
/// 
/// ## Menu item kind constants
/// [ constant | value |
/// | -------- | -------- |
/// | wxITEM_SEPARATOR | -1 |
/// | wxITEM_NORMAL | 0 |
/// | wxITEM_CHECK | 1 |
/// | wxITEM_RADIO | 2 |
  int getKind() {
    return _kind;
  }

  /// Returns true if item is a sub menu
  bool isSubMenu() {
    return _subMenu != null;
  }

  /// Returns true if item is a radio item
  bool isRadio() {
    return _kind == wxITEM_RADIO;
  }

  /// Returns true if item is a check item
  bool isCheck() {
    return _kind == wxITEM_CHECK;
  }

  /// Returns true if item is a check or radio item
  bool isCheckable() {
    return isRadio() || isCheck();
  }

  /// Returns true if item is a menu separator (line)
  bool isSeparator() {
    return _kind == wxITEM_SEPARATOR;
  }

  /// Enable or disble menu item depending on [enable]
  void enable( bool enable ) {
    _enabled = enable;
  }

  /// Returns true if item is currently enabled
  bool isEnabled() {
    return _enabled;
  }

  /// Checks item if it is checkable (either check or radio item)
  void check( bool check ) {
    _isChecked = check;
  }
  /// Returns true if item has been checked (either check or radio item)
  bool isChecked() {
    return _isChecked;
  }

  /// Sets the bitmap for this item
  void setBitmap( WxBitmapBundle bitmap ) {
    _bundle = bitmap;
    if (theTLW != null) {
      _bitmap = _bundle!.getBitmapFor(theTLW!);
    }
  }

  /// Returns the currently associated submenu, or null, if no
  /// submenu has been associated
  WxMenu? getSubMenu() {
    return _subMenu;
  }

  /// Associated [menu] as a submenu of this item
  void setSubMenu( WxMenu menu ) {
    _subMenu = menu;
  }
  /// Returns the owning menu, if already known
  WxMenu? getMenu() {
    return _parent;
  }

  /// Sets the owning menu
  void setMenu( WxMenu menu ) {
    _parent = menu;
  }

  /// return the help part of the item
  String getHelp() {
    return help;
  }

  /// Sets the help text of the item, shown in the status bar of the frame
  /// while the item is highlighted
  void setHelp( String help ) {
    this.help = help;
  }

  /// Returns entire label (with key short cuts)
  String getItemLabel() {
    return _label;
  }

  /// Returns the pure text part of the label (without key short cuts)
  String getItemLabelText() {
    return _text;
  }

  /// Sets the entire label (with mnemonic and key short cuts)
  void setItemLabel( String label ) {
    if (label == _label) return;
    final oldShortcutText = _shortcutText;
    _parseLabel( label );
    // a menu is built when it opens, but the key short cuts (and the menu bar
    // in touch mode) only together with the app
    if (_shortcutText != oldShortcutText || wxTheApp.isTouch()) {
      _parent?._owner?.getFrame()?._setState();
    }
  }
}
