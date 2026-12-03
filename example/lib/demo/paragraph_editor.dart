// ---------------------------------------------------------------------------
// A small editor for exactly one paragraph of text: wraps the text at word
// boundaries, has a blinking cursor and a selection, and takes part in the
// text input of the system with WxTextInputClient, so that input methods
// (Chinese, Japanese, ...), dead keys and on-screen keyboards work.
//
// The whole paragraph has one font, see setParagraphFont().
// ---------------------------------------------------------------------------

import 'dart:math';

import 'package:wx_dart/wx_dart.dart';

/// One line of the wrapped paragraph, as indices into the displayed text
class _Line {
  _Line(this.start, this.end);
  final int start;
  final int end;     // exclusive; trailing spaces are part of the line
}

class ParagraphEditor extends WxWindow implements WxTextInputClient {
  ParagraphEditor(WxWindow parent, {String text = ''})
      : super(parent, -1, wxDefaultPosition, wxDefaultSize, 0) {
    _text = text;
    _anchor = _cursor = text.length;
    _font = WxFont(18, family: wxFONTFAMILY_ROMAN);
    setBackgroundColour(WxColour(236, 236, 236));

    bindPaintEvent(_onPaint);
    bindSizeEvent((event) {
      _lines = null;
      refresh();
      event.skip();
    });
    bindKeyDownEvent(_onKeyDown);
    bindCharEvent(_onChar);
    bindLeftDownEvent(_onLeftDown);
    bindLeftUpEvent((event) {
      if (hasCapture()) releaseMouse();
    });
    bindMotionEvent(_onMotion);
    bindLeftDClickEvent(_onDoubleClick);
    bindSetFocusEvent((event) {
      _focused = true;
      _restartBlink();
      updateTextInputState();
    });
    bindKillFocusEvent((event) {
      _focused = false;
      refresh();
    });

    _blink = WxTimer.withOwner(this);
    bindTimerEvent((_) {
      _caretOn = !_caretOn;
      refresh();
    });

    setCursor(WxCursor(wxCURSOR_IBEAM));
    setTextInputClient(this);
  }

  // ------------------------------------------------------------ State

  String _text = '';
  int _anchor = 0;            // the other end of the selection
  int _cursor = 0;            // where the cursor is
  String _composition = '';   // provisional text of the input method
  int _compositionCursor = 0;
  late WxFont _font;
  late final WxTimer _blink;
  bool _caretOn = true;
  bool _focused = false;

  /// Called after every change, e.g. to update a status bar
  void Function()? onChanged;

  // layout cache, in coordinates of the displayed text
  List<_Line>? _lines;
  int _lineHeight = 20;
  int _textOffset = 4;     // from the top of a line to the top of the text

  static const int _pageMargin = 24;    // grey around the white page
  static const int _padding = 28;       // white around the text

  // ------------------------------------------------------------ Public API

  String getText() => _text;

  void setText(String text) {
    _text = text;
    _anchor = _cursor = text.length;
    resetTextInput();
    _changed();
  }

  WxFont getParagraphFont() => _font;

  void setParagraphFont(WxFont font) {
    _font = font;
    _changed();
  }

  void selectAll() {
    _anchor = 0;
    _cursor = _text.length;
    _changed();
  }

  bool hasComposition() => _composition.isNotEmpty;
  String getComposition() => _composition;
  int getCursorPosition() => _cursor;
  int getAnchor() => _anchor;

  // ------------------------------------------------------------ WxTextInputClient

  @override
  void setComposition(String text, int cursor) {
    _composition = text;
    _compositionCursor = cursor.clamp(0, text.length);
    _changed();
  }

  @override
  void endComposition() {
    if (_composition.isEmpty) return;
    _composition = '';
    _compositionCursor = 0;
    _changed();
  }

  @override
  void replaceText(int start, int length, String text) {
    start = start.clamp(0, _text.length);
    final end = (start + length).clamp(start, _text.length);
    _text = _text.replaceRange(start, end, text);
    _anchor = _cursor = start + text.length;
    _changed();
  }

  @override
  int getTextLength() => _text.length;

  @override
  String getTextInRange(int start, int length) {
    start = start.clamp(0, _text.length);
    return _text.substring(start, (start + length).clamp(start, _text.length));
  }

  @override
  (int, int) getTextSelection() => (_anchor, _cursor);

  @override
  WxRect getTextRect(int start, int length) {
    final from = _pointAt(_toDisplay(start));
    if (length <= 0) return WxRect(from.x, from.y, 1, _lineHeight);
    final to = _pointAt(_toDisplay(start + length));
    if (to.y != from.y) return WxRect(from.x, from.y, 1, _lineHeight);
    return WxRect(from.x, from.y, max(1, to.x - from.x), _lineHeight);
  }

  // ------------------------------------------------------------ Editing

  int get _selStart => min(_anchor, _cursor);
  int get _selEnd => max(_anchor, _cursor);

  void _changed() {
    _lines = null;
    _restartBlink();
    updateTextInputState();
    onChanged?.call();
  }

  void _restartBlink() {
    _caretOn = true;
    if (_focused) _blink.start(milliseconds: 530);
    refresh();
  }

  void _insert(String s) {
    _text = _text.replaceRange(_selStart, _selEnd, s);
    _anchor = _cursor = _selStart + s.length;
    _changed();
  }

  void _moveTo(int position, bool extend) {
    _cursor = position.clamp(0, _text.length);
    if (!extend) _anchor = _cursor;
    _changed();
  }

  static bool _isLowSurrogate(int unit) => unit >= 0xDC00 && unit <= 0xDFFF;

  /// The next or previous character boundary (not inside a surrogate pair)
  int _nextChar(int i) {
    if (i >= _text.length) return _text.length;
    i++;
    if (i < _text.length && _isLowSurrogate(_text.codeUnitAt(i))) i++;
    return i;
  }

  int _prevChar(int i) {
    if (i <= 0) return 0;
    i--;
    if (i > 0 && _isLowSurrogate(_text.codeUnitAt(i))) i--;
    return i;
  }

  static bool _isWordChar(String c) => c.trim().isNotEmpty && !'.,;:!?()[]{}"\'«»„“”'.contains(c);

  int _nextWord(int i) {
    while (i < _text.length && !_isWordChar(_text[i])) {
      i++;
    }
    while (i < _text.length && _isWordChar(_text[i])) {
      i++;
    }
    return i;
  }

  int _prevWord(int i) {
    while (i > 0 && !_isWordChar(_text[i - 1])) {
      i--;
    }
    while (i > 0 && _isWordChar(_text[i - 1])) {
      i--;
    }
    return i;
  }

  void _onChar(WxKeyEvent event) {
    final c = event.getUnicodeKey();
    if (c < 32 || c == 127 || event.controlDown() || event.cmdDown()) {
      event.skip();
      return;
    }
    _insert(String.fromCharCode(c));
  }

  void _onKeyDown(WxKeyEvent event) {
    final shift = event.shiftDown();
    final word = event.controlDown() || event.altDown();
    final lines = _layout();
    switch (event.getKeyCode()) {
      case WXK_LEFT:
        if (!shift && _anchor != _cursor) {
          _moveTo(_selStart, false);
        } else {
          _moveTo(word ? _prevWord(_cursor) : _prevChar(_cursor), shift);
        }
        break;
      case WXK_RIGHT:
        if (!shift && _anchor != _cursor) {
          _moveTo(_selEnd, false);
        } else {
          _moveTo(word ? _nextWord(_cursor) : _nextChar(_cursor), shift);
        }
        break;
      case WXK_HOME:
        _moveTo(event.controlDown() ? 0 : lines[_lineOf(_cursor)].start, shift);
        break;
      case WXK_END:
        if (event.controlDown()) {
          _moveTo(_text.length, shift);
        } else {
          final line = lines[_lineOf(_cursor)];
          var end = line.end;
          // the cursor goes before the space at which the line was wrapped
          if (end < _text.length && end > line.start && _text[end - 1] == ' ') end--;
          _moveTo(end, shift);
        }
        break;
      case WXK_UP:
      case WXK_DOWN:
        final line = _lineOf(_cursor);
        final target = line + (event.getKeyCode() == WXK_UP ? -1 : 1);
        if (target < 0) {
          _moveTo(0, shift);
        } else if (target >= lines.length) {
          _moveTo(_text.length, shift);
        } else {
          final p = _pointAt(_cursor);
          _moveTo(_hitTest(WxPoint(p.x, _textTop() + target * _lineHeight + _lineHeight ~/ 2)), shift);
        }
        break;
      case WXK_BACK:
        if (_anchor != _cursor) {
          _insert('');
        } else if (_cursor > 0) {
          final from = word ? _prevWord(_cursor) : _prevChar(_cursor);
          replaceText(from, _cursor - from, '');
        }
        break;
      case WXK_DELETE:
        if (_anchor != _cursor) {
          _insert('');
        } else if (_cursor < _text.length) {
          final to = word ? _nextWord(_cursor) : _nextChar(_cursor);
          _text = _text.replaceRange(_cursor, to, '');
          _changed();
        }
        break;
      case WXK_RETURN:
      case WXK_NUMPAD_ENTER:
        // there is only one paragraph
        break;
      default:
        if ((event.controlDown() || event.cmdDown()) && event.getKeyCode() == 'A'.codeUnitAt(0)) {
          selectAll();
          break;
        }
        event.skip();
    }
  }

  // ------------------------------------------------------------ Mouse

  void _onLeftDown(WxMouseEvent event) {
    setFocus();
    _moveTo(_hitTest(event.getPosition()), event.shiftDown());
    captureMouse();
  }

  void _onMotion(WxMouseEvent event) {
    if (!event.leftIsDown() || !hasCapture()) return;
    _moveTo(_hitTest(event.getPosition()), true);
  }

  void _onDoubleClick(WxMouseEvent event) {
    int start = _hitTest(event.getPosition()), end = start;
    while (start > 0 && _isWordChar(_text[start - 1])) {
      start--;
    }
    while (end < _text.length && _isWordChar(_text[end])) {
      end++;
    }
    _anchor = start;
    _cursor = end;
    _changed();
  }

  // ------------------------------------------------------------ Layout

  /// The text as it is shown: the composition replaces the selection
  String get _display => _composition.isEmpty ? _text : _text.replaceRange(_selStart, _selEnd, _composition);

  /// Index in the text -> index in the displayed text
  int _toDisplay(int i) {
    if (_composition.isEmpty || i <= _selStart) return i;
    if (i >= _selEnd) return i - (_selEnd - _selStart) + _composition.length;
    return _selStart;
  }

  /// Index in the displayed text -> index in the text
  int _fromDisplay(int i) {
    if (_composition.isEmpty || i <= _selStart) return i;
    if (i >= _selStart + _composition.length) return i - _composition.length + (_selEnd - _selStart);
    return _selStart;
  }

  WxRect _pageRect() {
    final size = getClientSize();
    return WxRect(_pageMargin, _pageMargin, max(0, size.x - 2 * _pageMargin), max(0, size.y - 2 * _pageMargin));
  }

  int _textLeft() => _pageMargin + _padding;
  int _textTop() => _pageMargin + _padding;
  int _textWidth() => max(20, getClientSize().x - 2 * (_pageMargin + _padding));

  /// Wraps the displayed text at word boundaries
  List<_Line> _layout() {
    final cached = _lines;
    if (cached != null) return cached;
    final dc = WxInfoDC(this);
    dc.setFont(_font);
    final ext = dc.getTextExtent('Ag');
    _lineHeight = (ext.y * 1.35).round();
    _textOffset = ((_lineHeight - ext.y) / 2).round();
    final text = _display;
    final width = _textWidth();
    final lines = <_Line>[];
    int start = 0;
    while (start < text.length) {
      // take words as long as they fit
      int end = start;
      int lastFit = start;
      while (end < text.length) {
        int next = end;
        while (next < text.length && text[next] != ' ') {
          next++;
        }
        while (next < text.length && text[next] == ' ') {
          next++;
        }
        if (dc.getTextExtent(text.substring(start, next).trimRight()).x > width) break;
        end = next;
        lastFit = next;
      }
      if (lastFit == start) {
        // a single word wider than the line: break it between characters
        end = start + 1;
        while (end < text.length && dc.getTextExtent(text.substring(start, end + 1)).x <= width) {
          end++;
        }
        lastFit = end;
      }
      lines.add(_Line(start, lastFit));
      start = lastFit;
    }
    if (lines.isEmpty) lines.add(_Line(0, 0));
    _lines = lines;
    return lines;
  }

  /// The line with display index [i]; at a wrap the cursor goes to the next line
  int _lineOfDisplay(int i) {
    final lines = _layout();
    for (int n = 0; n < lines.length; n++) {
      if (i < lines[n].end || n == lines.length - 1) return n;
    }
    return lines.length - 1;
  }

  int _lineOf(int textIndex) => _lineOfDisplay(_toDisplay(textIndex));

  /// Top left corner of the position [displayIndex]
  WxPoint _pointAt(int displayIndex) {
    final lines = _layout();
    final n = _lineOfDisplay(displayIndex);
    final line = lines[n];
    final dc = WxInfoDC(this);
    dc.setFont(_font);
    final x = dc.getTextExtent(_display.substring(line.start, displayIndex.clamp(line.start, line.end))).x;
    return WxPoint(_textLeft() + x, _textTop() + n * _lineHeight);
  }

  /// The text index nearest to the point [p]
  int _hitTest(WxPoint p) {
    final lines = _layout();
    final n = ((p.y - _textTop()) / _lineHeight).floor().clamp(0, lines.length - 1);
    final line = lines[n];
    final text = _display;
    final dc = WxInfoDC(this);
    dc.setFont(_font);
    int best = line.start;
    int bestDistance = 1 << 30;
    int end = line.end;
    if (n < lines.length - 1 && end > line.start && text[end - 1] == ' ') end--;
    for (int i = line.start; i <= end; i++) {
      if (i > line.start && i < text.length && _isLowSurrogate(text.codeUnitAt(i))) continue;
      final x = _textLeft() + dc.getTextExtent(text.substring(line.start, i)).x;
      final distance = (x - p.x).abs();
      if (distance < bestDistance) {
        best = i;
        bestDistance = distance;
      }
    }
    return _fromDisplay(best);
  }

  // ------------------------------------------------------------ Painting

  void _onPaint(WxPaintEvent event) {
    final dc = WxPaintDC(this);
    final page = _pageRect();
    if (page.width <= 0 || page.height <= 0) return;

    // the white page with a small shadow
    dc.setPen(wxTRANSPARENT_PEN);
    dc.setBrush(WxBrush(WxColour(0, 0, 0, alpha: 30)));
    dc.drawRectangle(page.x + 2, page.y + 3, page.width, page.height);
    dc.setBrush(wxWHITE_BRUSH);
    dc.setPen(WxPen(WxColour(210, 210, 210)));
    dc.drawRectangle(page.x, page.y, page.width, page.height);

    final lines = _layout();
    final text = _display;
    dc.setFont(_font);

    // selection (not while composing: then the composition replaces it)
    if (_composition.isEmpty && _anchor != _cursor) {
      final colour = _focused ? WxColour(173, 205, 255) : WxColour(218, 218, 218);
      dc.setPen(wxTRANSPARENT_PEN);
      dc.setBrush(WxBrush(colour));
      _forRange(dc, lines, text, _selStart, _selEnd, (x, y, w) => dc.drawRectangle(x, y, w, _lineHeight));
    }

    // the text
    dc.setTextForeground(WxColour(30, 30, 30));
    dc.setBackgroundMode(wxBRUSHSTYLE_TRANSPARENT);
    for (int n = 0; n < lines.length; n++) {
      final line = lines[n];
      dc.drawText(text.substring(line.start, line.end), _textLeft(), _textTop() + n * _lineHeight + _textOffset);
    }

    // the composition is underlined
    if (_composition.isNotEmpty) {
      dc.setPen(WxPen(WxColour(40, 90, 200), width: 2));
      _forRange(dc, lines, text, _selStart, _selStart + _composition.length, (x, y, w) {
        final base = y + _lineHeight - _textOffset + 1;
        dc.drawLine(x + 1, base, x + w - 1, base);
      });
    }

    // the cursor
    if (_focused && _caretOn) {
      final at = _composition.isEmpty ? _toDisplay(_cursor) : _selStart + _compositionCursor;
      final p = _pointAt(at);
      dc.setPen(wxTRANSPARENT_PEN);
      dc.setBrush(WxBrush(WxColour(20, 20, 20)));
      dc.drawRectangle(p.x, p.y + 2, 2, _lineHeight - 4);
    }
  }

  /// Calls [draw] for each line part of the display range [from] - [to]
  void _forRange(WxReadOnlyDC dc, List<_Line> lines, String text, int from, int to,
      void Function(int x, int y, int w) draw) {
    for (int n = 0; n < lines.length; n++) {
      final line = lines[n];
      final a = max(from, line.start), b = min(to, line.end);
      if (a >= b) continue;
      final x1 = dc.getTextExtent(text.substring(line.start, a)).x;
      final x2 = dc.getTextExtent(text.substring(line.start, b)).x;
      draw(_textLeft() + x1, _textTop() + n * _lineHeight, max(1, x2 - x1));
    }
  }
}
