// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------ wxTextEntry ----------------------

/// Base class for controls allowing text entry, mostly [WxTextCtrl] and [WxComboBox]
/// 
/// Setting text interface
/// * [setValue]
/// * [changeValue] (same as [setValue] in wxDart)
/// * [appendText]
/// * [writeText] (at insertion point, overwriting selection)
/// * [clear]
/// * [remove]
/// * [replace]
/// 
/// Getting value interface
/// * [getValue]
/// * [isEmpty]
/// 
/// Insertion point interface
/// * [setInsertionPoint]
/// * [getInsertionPoint]
/// * [setInsertionPointEnd]
/// 
/// Configuration
/// * [setEditable]
/// * [isEditable]
/// * [setMaxLength]
/// 
/// Hint interface
/// * [setHint]
/// * [getHint]
/// 
/// Selection interface
/// * [selectAll]
/// * [selectNone]
/// * [setSelection]
/// * [getStringSelection]
/// 
/// Clipboard/undo/redo interface
/// * [copy]
/// * [cut]
/// * [paste]
/// * [undo]
/// * [redo]
/// * [canCopy]
/// * [canCut]
/// * [canPaste]
/// * [canUndo]
/// * [canRedo]



abstract class WxTextEntry extends WxControl {

  WxTextEntry( super._parent, super._id, { String value = "", super.pos = wxDefaultPosition, super.size = wxDefaultSize, super.style = 0 } ) {
    _textEditingController = TextEditingController();
    _textEditingController.text = value;
    _editable = !hasFlag(wxTE_READONLY);
  }

  late TextEditingController _textEditingController;
  bool _editable = true;
  int _maxLength = -1;
  String _hint = "";

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  /// Append text to end of current text
  void appendText( String text ) {
    String value = _textEditingController.text;
    value += text;
    _textEditingController.text = value;
  }

  // Replaces the text between [from] and [to] (exclusive) with [text] and
  // puts the insertion point behind it. Strings are immutable in Dart, so
  // the result of replaceRange() has to be put back into the controller.
  void _replaceRange( int from, int to, String text ) {
    final old = _textEditingController.text;
    from = from.clamp( 0, old.length );
    to = to.clamp( from, old.length );
    _textEditingController.value = TextEditingValue(
      text: old.replaceRange( from, to, text ),
      selection: TextSelection.collapsed( offset: from + text.length ) );
    _setState();
    _sendTextEvent( _textEditingController.text );
  }

  /// Add text at current insertion point, replacing the selection
  void writeText( String text ) {
    final selection = _textEditingController.selection;
    if (selection.isValid) {
      _replaceRange( selection.start, selection.end, text );
    } else {
      final length = _textEditingController.text.length;
      _replaceRange( length, length, text );
    }
  }

  /// Same as [setValue]
  void changeValue( String text ) {
    TextEditingValue value = TextEditingValue( text: text );
    _textEditingController.value = value;
    // don't send event
  }

  /// Selects all text
  void selectAll( ) {
    _textEditingController.selection = TextSelection(baseOffset: 0, extentOffset: _textEditingController.value.text.length);
    _setState();
  }

  /// Resets selection (stop selecting anything)
  void selectNone( ) {
    _textEditingController.selection = TextSelection(baseOffset: 0, extentOffset: 0);
    _setState();
  }

  /// Selects the text from [from] up to, but not including, [to] as in
  /// wxWidgets. [from] and [to] both -1 select all text, [to] alone -1
  /// selects up to the end.
  void setSelection( int from, int to ) {
    final length = _textEditingController.text.length;
    if (from < 0 && to < 0) {
      from = 0;
      to = length;
    }
    // as in wxDart Web: -1 for [to] means the end of the text
    if (to < 0) to = length;
    _textEditingController.selection = TextSelection(
      baseOffset: from.clamp( 0, length ), extentOffset: to.clamp( 0, length ) );
    _setState();
  }

  /// Returns current selection
  String getStringSelection( ) {
    final selection = _textEditingController.selection;
    if (!selection.isValid) return '';
    return _textEditingController.text.substring( selection.start, selection.end );
  }

  /// Removes specified text
  void remove( int from, int to ) {
    _replaceRange( from, to, "" );
  }

  /// Replaces specified text with [value]
  void replace( int from, int to, String value ) {
    _replaceRange( from, to, value );
  }

  /// Makes the control editable
  void setEditable( bool editable ) {
    _editable = editable;
    _setState();
  }

  /// Set maximum length to [len]. Default is infinite.
  void setMaxLength( int len ) {
    _maxLength = len;
    _setState();
  }

  /// Returns position of insertion point (cursor)
  int getInsertionPoint() {
    return _textEditingController.selection.base.offset;
  }

  /// Sets position of insertion point (cursor)
  void setInsertionPoint( int pos ) {
    _textEditingController.selection =
      TextSelection.collapsed(offset: pos );
  }

  /// Moves position of insertion point (cursor) to the end of the text
  void setInsertionPointEnd( ) {
    _textEditingController.selection =
      TextSelection.collapsed(offset: _textEditingController.text.length);
  }

  /// Clears the control
  void clear( ) {
    _textEditingController.clear();
    // _sendTextEvent( "" );
  }

  /// Copies the selection to the clipboard
  void copy( ) {
    final text = getStringSelection();
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text ));
  }

  /// Cuts the selection and copies it to the clipboard
  void cut( ) {
    final text = getStringSelection();
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text ));
    final selection = _textEditingController.selection;
    _replaceRange( selection.start, selection.end, "" );
  }

  /// Paste from clipboard and replaces the current selection with it
  void paste( ) {
  }

  /// Redo a change that was previously undone (if supported)
  void redo( ) {
    // TODO, add UndoHistoryController.
  }

  /// Undo a change (if supported)
  void undo( ) {
  }

  /// Returns true if text can be copied to the clipboard.
  bool canCopy( ) {
    return getStringSelection().isNotEmpty;
  }

  /// Returns true if text can be copied to the clipboard and the cut.
  bool canCut( ) {
    return getStringSelection().isNotEmpty;
  }

  /// Returns true if text can be pasted from the clipboard.
  /// 
  /// May incorrectly report false when the clipboard can only
  /// be queried asynchronously
  bool canPaste( ) {
    return false;
  }

  /// Returns true if re-do operation is currently available
  bool canRedo( ) {
    return false;
  }

  /// Returns true if undo operation is currently available
  bool canUndo( ) {
    return false;
  }

  /// Set the value of the test field to [value]
  void setValue( String value ) {
    _textEditingController.text = value;
    // _sendTextEvent( value );, no we change this in wxDart
  }

  /// Returns value of the text field
  String getValue( ) {
    return _textEditingController.text;
  }

  /// Set hint of the text control, of supported
  void setHint( String hint ) {
    _hint = hint;
    _setState();
  }

  /// Returns current hint of the control
  String getHint( ) {
    return _hint;
  }

  /// Returns true if control is empty.
  bool isEmpty( ) {
    return _textEditingController.text.isEmpty;
  }

  /// Returns true if control is currently editable
  bool isEditable( ) {
    return _editable;
  }

  void _sendTextEvent( String text ) {
  }
}
