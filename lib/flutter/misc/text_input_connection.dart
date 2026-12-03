// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-02
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ---------------------------------------------------------------------------
// Connects a WxWindow with a WxTextInputClient to the text input of Flutter
// (input methods, on-screen keyboards) while the window has the focus.
//
// Flutter's text input wants to know the text around the cursor and sends
// changes as deltas. This class keeps the value that the input method
// believes in (the text of the client with the composition in place of the
// selection), applies the deltas to it and translates the result into the
// calls of WxTextInputClient: setComposition() while composing, char events
// for typed or confirmed text and replaceText() for everything else.
// ---------------------------------------------------------------------------

class _WxTextInputConnection with TextInputClient implements DeltaTextInputClient {
  _WxTextInputConnection( this._window );

  final WxWindow _window;
  TextInputConnection? _connection;
  TextEditingValue _value = TextEditingValue.empty;
  String _composition = '';

  bool get isComposing => _composition.isNotEmpty;

  bool get isAttached => _connection != null && _connection!.attached;

  WxTextInputClient? get _client => _window._textInputClient;

  void attach() {
    if (isAttached) return;
    _connection = TextInput.attach( this, const TextInputConfiguration(
      enableDeltaModel: true,
      inputType: TextInputType.multiline,
      inputAction: TextInputAction.newline,
      autocorrect: true,
      enableSuggestions: true,
    ) );
    _composition = '';
    sync();
    _connection!.show();
  }

  void detach() {
    _connection?.close();
    _connection = null;
    if (_composition.isNotEmpty) {
      _composition = '';
      _client?.endComposition();
    }
  }

  /// Sends the state of the client to the input method
  void sync() {
    final client = _client;
    if (client == null || !isAttached) return;
    final text = client.getTextInRange( 0, client.getTextLength() );
    var (anchor, cursor) = client.getTextSelection();
    String shown = text;
    TextRange composing = TextRange.empty;
    if (_composition.isNotEmpty) {
      final start = min( anchor, cursor );
      final end = max( anchor, cursor );
      shown = text.replaceRange( start, end, _composition );
      composing = TextRange( start: start, end: start + _composition.length );
      anchor = cursor = start + _composition.length;
    }
    _value = TextEditingValue(
      text: shown,
      selection: TextSelection( baseOffset: anchor, extentOffset: cursor ),
      composing: composing,
    );
    _connection!.setEditingState( _value );
    _updateGeometry( client, min( anchor, cursor ) );
  }

  /// Tells Flutter where the window and the cursor are, for the windows of
  /// the input method
  void _updateGeometry( WxTextInputClient client, int position ) {
    final box = _window._widgetKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final origin = box.localToGlobal( Offset.zero );
    _connection!.setEditableSizeAndTransform( box.size,
        Matrix4.translationValues( origin.dx, origin.dy, 0 ) );
    final r = client.getTextRect( position, 0 );
    final rect = Rect.fromLTWH( r.x.toDouble(), r.y.toDouble(), max( 1, r.width ).toDouble(), r.height.toDouble() );
    _connection!.setCaretRect( rect );
    _connection!.setComposingRect( rect );
  }

  // --- DeltaTextInputClient ------------------------------------------------

  @override
  TextEditingValue? get currentTextEditingValue => _value;

  @override
  AutofillScope? get currentAutofillScope => null;

  @override
  void updateEditingValue( TextEditingValue value ) {
    // not used with enableDeltaModel
  }

  @override
  void updateEditingValueWithDeltas( List<TextEditingDelta> textEditingDeltas ) {
    final client = _client;
    if (client == null) return;
    var value = _value;
    for (final delta in textEditingDeltas) {
      value = delta.apply( value );
    }
    _value = value;

    final composing = value.composing;
    if (composing.isValid && !composing.isCollapsed) {
      // The text outside of the composition is normally unchanged
      _applyText( client, value.text.replaceRange( composing.start, composing.end, '' ) );
      _composition = composing.textInside( value.text );
      client.setComposition( _composition,
          (value.selection.extentOffset - composing.start).clamp( 0, _composition.length ) );
    } else {
      if (_composition.isNotEmpty) {
        _composition = '';
        client.endComposition();
      }
      _applyText( client, value.text );
    }
    // the client may have rejected or changed the input
    sync();
  }

  /// Makes the text of [client] equal to [text]. Text that was inserted at
  /// the cursor (or in place of the selection) is sent as char events, as
  /// if it was typed; other changes go to replaceText().
  void _applyText( WxTextInputClient client, String text ) {
    final old = client.getTextInRange( 0, client.getTextLength() );
    if (old == text) return;
    int prefix = 0;
    final maxPrefix = min( old.length, text.length );
    while (prefix < maxPrefix && old.codeUnitAt( prefix ) == text.codeUnitAt( prefix )) {
      prefix++;
    }
    int suffix = 0;
    while (suffix < old.length - prefix && suffix < text.length - prefix &&
        old.codeUnitAt( old.length - 1 - suffix ) == text.codeUnitAt( text.length - 1 - suffix )) {
      suffix++;
    }
    final removedLength = old.length - suffix - prefix;
    final inserted = text.substring( prefix, text.length - suffix );
    final (anchor, cursor) = client.getTextSelection();
    final selStart = min( anchor, cursor ), selEnd = max( anchor, cursor );
    if (inserted.isNotEmpty && prefix == selStart && prefix + removedLength == selEnd) {
      _window._sendTextAsChars( inserted );
    } else {
      client.replaceText( prefix, removedLength, inserted );
    }
  }

  @override
  void performAction( TextInputAction action ) {
    // Enter on on-screen keyboards
    if (action == TextInputAction.newline || action == TextInputAction.done) {
      _window._sendTextAsChars( '\r' );
    }
  }

  @override
  void performPrivateCommand( String action, Map<String, dynamic> data ) {}

  @override
  void updateFloatingCursor( RawFloatingCursorPoint point ) {}

  @override
  void showAutocorrectionPromptRect( int start, int end ) {}

  @override
  void connectionClosed() {
    _connection = null;
    if (_composition.isNotEmpty) {
      _composition = '';
      _client?.endComposition();
    }
  }
}
