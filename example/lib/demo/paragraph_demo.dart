

// ---------------------------------------------------------------------------
// Test app for WxTextInputClient: one paragraph of text with a cursor,
// a selection and input methods (accents, Chinese, Japanese, Korean,
// on-screen keyboards). The ribbon chooses the typeface and the size of
// the whole paragraph.
// ---------------------------------------------------------------------------

import 'package:wx_dart/wx_dart.dart';

import 'paragraph_editor.dart';

const int idTypeface = 100;
const int idSize = 101;
const int idGrow = 102;
const int idShrink = 103;
const int idSelectAll = 104;
const int idClear = 105;
const int idSample = 106;

// (name in the combo box, font family)
const List<(String, int)> _typefaces = [
  ("System", wxFONTFAMILY_DEFAULT),
  ("Sans Serif", wxFONTFAMILY_SWISS),
  ("Serif", wxFONTFAMILY_ROMAN),
  ("Monospace", wxFONTFAMILY_TELETYPE),
];

const List<int> _sizes = [10, 12, 14, 16, 18, 20, 24, 28, 32, 40, 48];

const String _sampleText =
    "Try the input methods of your system here: letters with accents like é, ñ or ü "
    "(dead keys or holding a key), 日本語 with a Japanese input method, 中文 with "
    "pinyin or 한국어 with a Korean one. Emoji 😀 work as well.";

WxBitmapBundle _icon(WxMaterialIcon icon) => WxBitmapBundle.fromMaterialIcon(icon, const WxSize(24, 24));

class MyImeTestFrame extends WxWindow {
  MyImeTestFrame( WxWindow parent ) : super( parent, -1, wxDefaultPosition, wxDefaultSize, 0) {
    final ribbon = WxRibbonBar(this);
    final page = WxRibbonPage(ribbon, label: "Paragraph");

    // typeface and size: combo boxes in panels with a fixed size
    final fontPanel = WxRibbonPanel(page, label: "Typeface",
        minimisedIcon: WxBitmapBundle.fromMaterialIcon(WxMaterialIcon.text_increase, const WxSize(16, 16)));
    fontPanel.setFixedClientSize(const WxSize(170, 50));
    _typeface = WxComboBox(fontPanel, idTypeface,
        value: "Serif", choices: [for (final (name, _) in _typefaces) name], style: wxCB_READONLY);
    final fontSizer = WxBoxSizer(wxVERTICAL);
    fontSizer.addStretchSpacer();
    fontSizer.add(_typeface, flag: wxLEFT | wxRIGHT | wxEXPAND, border: 5);
    fontSizer.addStretchSpacer();
    fontSizer.addSpacer(20);
    fontPanel.setSizer(fontSizer);

    final sizePanel = WxRibbonPanel(page, label: "Size",
        minimisedIcon: WxBitmapBundle.fromMaterialIcon(WxMaterialIcon.text_increase, const WxSize(16, 16)));
    sizePanel.setFixedClientSize(const WxSize(90, 50));
    _size = WxComboBox(sizePanel, idSize,
        value: "18", choices: [for (final s in _sizes) "$s"], style: wxCB_READONLY);
    final sizeSizer = WxBoxSizer(wxVERTICAL);
    sizeSizer.addStretchSpacer();
    sizeSizer.add(_size, flag: wxLEFT | wxRIGHT | wxEXPAND, border: 5);
    sizeSizer.addStretchSpacer();
    sizeSizer.addSpacer(20);
    sizePanel.setSizer(sizeSizer);

    final growPanel = WxRibbonPanel(page, label: "Grow");
    final growTools = WxRibbonToolBar(growPanel);
    growTools.addTool(idGrow, _icon(WxMaterialIcon.text_increase), helpString: "Larger");
    growTools.addTool(idShrink, _icon(WxMaterialIcon.text_decrease), helpString: "Smaller");

    final editPanel = WxRibbonPanel(page, label: "Text");
    final editTools = WxRibbonToolBar(editPanel);
    editTools.addTool(idSelectAll, _icon(WxMaterialIcon.select_all), helpString: "Select all");
    editTools.addTool(idClear, _icon(WxMaterialIcon.delete), helpString: "Clear the paragraph");
    editTools.addTool(idSample, _icon(WxMaterialIcon.restart_alt), helpString: "Sample text");

    // ribbon.setArtProvider( WxRibbonMSOArtProvider() );
    ribbon.realize();

    _editor = ParagraphEditor(this, text: _sampleText);
    _editor.onChanged = _updateStatus;

    final sizer = WxBoxSizer(wxVERTICAL);
    sizer.add(ribbon, flag: wxEXPAND);
    sizer.add(_editor, proportion: 1, flag: wxEXPAND);
    setSizer(sizer);

    _updateStatus();

    // --- events
    _typeface.bindComboboxEvent((_) => _applyFont(), idTypeface);
    _size.bindComboboxEvent((_) => _applyFont(), idSize);
    growTools.bindRibbonToolBarClickedEvent((_) => _step(1), idGrow);
    growTools.bindRibbonToolBarClickedEvent((_) => _step(-1), idShrink);
    editTools.bindRibbonToolBarClickedEvent((_) {
      _editor.selectAll();
      _editor.setFocus();
    }, idSelectAll);
    editTools.bindRibbonToolBarClickedEvent((_) {
      _editor.setText('');
      _editor.setFocus();
    }, idClear);
    editTools.bindRibbonToolBarClickedEvent((_) {
      _editor.setText(_sampleText);
      _editor.setFocus();
    }, idSample);

    _applyFont();
    _editor.setFocus();
  }

  late final WxComboBox _typeface;
  late final WxComboBox _size;
  late final ParagraphEditor _editor;

  void _applyFont() {
    final family = _typefaces.firstWhere((t) => t.$1 == _typeface.getValue(), orElse: () => _typefaces.first).$2;
    final size = double.tryParse(_size.getValue()) ?? 18;
    _editor.setParagraphFont(WxFont(size, family: family));
    _editor.setFocus();
  }

  void _step(int direction) {
    final current = int.tryParse(_size.getValue()) ?? 18;
    int index = _sizes.indexWhere((s) => s >= current);
    if (index < 0) index = _sizes.length - 1;
    index = (index + direction).clamp(0, _sizes.length - 1);
    _size.setValue("${_sizes[index]}");
    _applyFont();
  }

  void _updateStatus() {
    final text = _editor.getText();
    final (anchor, cursor) = (_editor.getAnchor(), _editor.getCursorPosition());
    var status = "${text.runes.length} characters, cursor at $cursor";
    if (anchor != cursor) status += ", ${(anchor - cursor).abs()} selected";
    if (_editor.hasComposition()) status += " – composing: \"${_editor.getComposition()}\"";

    final frame = wxTheApp.getTopWindow();
    if (frame is WxFrame) {
      frame.setStatusText(status);
    }
  }
}
