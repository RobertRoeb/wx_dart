// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- WxComboBox ----------------------

const int wxCB_SIMPLE = 0x0004;
const int wxCB_SORT = 0x0008;
const int wxCB_READONLY = 0x0010;
const int wxCB_DROPDOWN = 0x0020;

/// Offers the user a choice of items and an addtional text field.
/// 
/// Example usage:
///```dart
///    // Create the control
///    final combo = WxComboBox( parent, -1, choices: ['Choice #1','Choice #2','Choice #3'], size: WxSize(200, -1) );
/// 
///    // bind to event when user selects an item from the drop down menu
///    combo.bindComboboxEvent((event) {
///      final index = event.getInt();
///      final text = event.getString();
///    }, -1 );
/// 
///    // bind to event when user types in the text field
///    combo.bindTextEvent((event) {
///      final text = event.getString();
///    }, -1 );
///```
/// 
/// # Events emitted
/// [Combobox](/wxdart/wxGetComboboxEventType.html) event gets sent when the user selects an item from the drop down. |
/// | ----------------- |
/// | void bindComboboxEvent( void function( [WxCommandEvent] event ), int id ) |
/// | void unbindComboboxEvent( int id ) |
/// [Text](/wxdart/wxGetTextEventType.html) event gets sent when the user enters text. |
/// | ----------------- |
/// | void bindTextEvent( void function( [WxCommandEvent] event ), int id ) |
/// | void unbindTextEvent( int id ) |
/// [TextEnter](/wxdart/wxGetTextEnterEventType.html) event gets sent when hits enter and the wxTE_PROCESS_ENTER style is used. |
/// | ----------------- |
/// | void bindTextEnterEvent( void function( [WxCommandEvent] event ), int id ) |
/// | void unbindTextEnterEvent( int id ) |
/// 
/// # Window styles
/// [ constant | meaning |
/// | -------- | -------- |
/// | wxCB_SIMPLE | 0x0004 |
/// | wxCB_SORT | 0x0008 |
/// | wxCB_READONLY | 0x0010 |
/// | wxCB_DROPDOWN | 0x0020 |
/// | wxTE_PROCESS_ENTER | 0x0400 |
///
/// Main iten list interface
/// * [getCount]
/// * [isEmpty]
/// * [setString]
/// * [getString]
/// * [getStrings]
/// * [findString]
/// 
/// Item selection interface
/// * [setSelection]
/// * [getCurrentSelection]
/// * [select] same as [setSelection]
/// * [setStringSelection]
/// 
/// Items interface
/// * [clear]
/// * [delete]
/// * [set]
/// * [append]
/// * [appendList]
/// * [insert]
/// * [insertList]
/// 
/// Item client data interface
/// * [setClientData]
/// * [getClientData]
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
/// Getting text field value interface
/// * [getValue]
/// * [isTextEmpty]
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
/// Text field selection interface
/// * [selectAll]
/// * [selectNone]
/// * [setTextSelection]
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

class WxComboBox extends WxItemContainer {

  // Size before the control is built, see WxWindow._doGetBestSize
  @override
  WxSize _doGetBestSize() => WxSize( -1, _wxHasNoNormalBorder( this ) ? -1 : _wxTextFieldHeight( this ) );

  // see WxWindow.getSizeFromTextSize: the text field with the triangle as
  // suffix icon (17 + 8 pixels)
  @override
  WxSize _doGetSizeFromTextSize( int xlen, int ylen ) {
    return _wxTextFieldSizeFor( this, xlen, ylen,
        2 * _wxTextFieldPadding() + _kMenuTriangleWidth + 8, _doGetBestSize().y );
  }


  /// Creates a combobox control with an initial [value] in the text field and [choices] as a drop down list
  WxComboBox( super.parent, super.id, { String value = '', super.pos, super.size, List<String>? choices, super.style } ) 
  {
    _textEditingController = TextEditingController();
    _textEditingController.text = value;
    _lastValue = value;
    _editable = !hasFlag(wxCB_READONLY);
    _textEditingController.addListener( ()
    {
      final text = _textEditingController.text;
      if (text != _lastValue) {
          _lastValue = text;
          _sendTextEvent(text);
      }
    });

    if (choices != null) {
      for (final str in choices) {
        _items.add( _WxItem( str ) );
      }
    }
    _selection = -1;
    _resort();
  }

  late TextEditingController _textEditingController;
  int _maxLength = -1;
  String _hint = "";
  bool _editable = true;
  String _lastValue = "";
  final MenuController _menuController = MenuController();
  double _menuWidth = 0;

  bool _setMenuWidth( double width ) {
    if (width == _menuWidth) return false;
    _menuWidth = width;
    _setState();
    return true;
  }

  // the user selected an item from the menu
  void _selectByUser( int index ) {
    if (index < 0 || index >= _items.length) return;
    _selection = index;
    final text = _items[index].text;
    // sends the text event through the controller's listener
    _textEditingController.value = TextEditingValue(
      text: text, selection: TextSelection.collapsed( offset: text.length ) );
    _setState();
    final event = WxCommandEvent( wxGetComboboxEventType(), getId() );
    event.setEventObject( this );
    event.setInt( index );
    event.setString( text );
    event.setClientData( getClientData( index ) );
    processEvent( event );
  }

  /// Shown in front of the text of item [index] in the menu, e.g. a bitmap
  /// in WxBitmapComboBox
  Widget? _menuItemLeading( int index ) => null;

  /// Width of the bitmaps in front of the items, 0 if there are none
  double _menuItemLeadingWidth() => 0;

  @override
  Widget _build(BuildContext context)
  {
    final touch = wxTheApp.isTouch();
    final itemHeight = _wxMenuItemHeight( this );
    final bordered = !(hasFlag(wxNO_BORDER) || hasFlag(wxBORDER_SIMPLE) || hasFlag(wxBORDER_DOUBLE));

    // as wide as the widest item (or the current text), plus the triangle
    double widest = getTextExtent( _textEditingController.text ).x.toDouble();
    for (final item in _items) {
      widest = max( widest, getTextExtent( item.text ).x.toDouble() );
    }
    final leadingWidth = _menuItemLeadingWidth();
    final bestWidth = (touch ? widest * 1.3 : widest) + (touch ? 40 : 16) + _kMenuTriangleWidth + 8;

    _focusNode ??= FocusNode();

    return _buildControl( context, MenuAnchor(
      controller: _menuController,
      style: _wxMenuStyle( _menuWidth ),
      menuChildren: [
        for (int i = 0; i < _items.length; i++)
          MenuItemButton(
            style: _wxMenuItemStyle( itemHeight, i == _selection ),
            // hovering must not take the focus away from the text field
            requestFocusOnHover: false,
            leadingIcon: leadingWidth > 0
              ? SizedBox( width: leadingWidth, child: _menuItemLeading( i ) )
              : null,
            onPressed: () => _selectByUser( i ),
            child: Text( _items[i].text ),
          ),
      ],
      builder: (context, controller, child) {
        void toggle() => _wxToggleMenu( controller, context, _setMenuWidth );

        final field = TextField(
          controller: _textEditingController,
          focusNode: _focusNode,
          readOnly: !_editable,
          maxLines: 1,
          maxLength: _maxLength > 0 ? _maxLength : null,
          // a read-only combobox opens its menu when clicked anywhere
          onTap: _editable ? null : toggle,
          decoration: InputDecoration(
            isDense: !touch,
            hintText: _hint.isEmpty ? null : _hint,
            counterText: '',
            border: !bordered
              ? InputBorder.none
              : touch ? OutlineInputBorder( borderRadius: BorderRadius.circular( 8.0 ) ) : null,
            suffixIcon: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: toggle,
              child: Center( widthFactor: 1, child: _wxMenuTriangle( up: controller.isOpen ) ),
            ),
            suffixIconConstraints: BoxConstraints( minWidth: _kMenuTriangleWidth + 8, minHeight: 8 ),
          ),
          onSubmitted: hasFlag(wxTE_PROCESS_ENTER) ? (text) {
            final event = WxCommandEvent( wxGetTextEnterEventType(), getId() );
          event.setEventObject( this );
            event.setString( text );
            processEvent( event );
          } : null,
        );

        return Focus(
          // only listens, the focus goes to the text field
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (enter) => _sendFocusEvents( enter ),
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
            final key = event.logicalKey;
            if (controller.isOpen) {
              if (key == LogicalKeyboardKey.escape) {
                controller.close();
                return KeyEventResult.handled;      
              }
              return KeyEventResult.ignored;
            }
            if (key == LogicalKeyboardKey.arrowDown) {
              _selectByUser( _selection + 1 );
              return KeyEventResult.handled;
            }
            if (key == LogicalKeyboardKey.arrowUp) {
              _selectByUser( _selection < 0 ? 0 : _selection - 1 );
              return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
          },
          // No LayoutBuilder: sizers like WxFlexGridSizer ask for the
          // intrinsic width. wxEXPAND or an explicit size give tight
          // constraints, which override this width.
          child: SizedBox( width: bestWidth, child: field ),
        );
      },
    ) );
  }


  // distinction between the two base classes

  /// Returns true if list is empty
  bool isListEmpty( ) {
    return super.isEmpty();
  }

  /// Returns true if textfield is empty
  bool isTextEmpty( ) {
    return _textEditingController.text.isEmpty;
  }

  /// Returns current selection in list, or -1
  int getCurrentSelection() {
    return super.getSelection();
  }

  // we copy the whole damn TextEntry interface here.

  void _sendTextEvent( String text ) {
    WxCommandEvent event = WxCommandEvent( wxGetTextEventType(), getId() );
    event.setEventObject( this );
    event.setString( text );
    processEvent(event);
  }

  // replaces the text between from and to and puts the cursor behind the
  // new text. The text event is sent by the controller's listener.
  void _replaceRange( int from, int to, String text ) {
    final old = _textEditingController.text;
    from = from.clamp( 0, old.length );
    to = to.clamp( from, old.length );
    final value = old.replaceRange( from, to, text );
    _textEditingController.value = TextEditingValue(
      text: value, selection: TextSelection.collapsed( offset: from + text.length ) );
  }

  /// Appends [text] to text field
  void appendText( String text ) {
    final length = _textEditingController.text.length;
    _replaceRange( length, length, text );
  }

  /// Overwrites selection with [text]
  void writeText( String text ) {
    final selection = _textEditingController.selection;
    if (selection.isValid) {
      _replaceRange( selection.start, selection.end, text );
    } else {
      appendText( text );
    }
  }

  /// Set value of text field
  /// 
  /// same as [setValue]
  void changeValue( String text ) {
    TextEditingValue value = TextEditingValue( text: text );
    _lastValue = text;   // don't send event
    _textEditingController.value = value;
  }

  void selectAll( ) {
    _textEditingController.selection = TextSelection(baseOffset: 0, extentOffset: _textEditingController.value.text.length);
    _setState();
  }

  void selectNone( ) {
    _textEditingController.selection = TextSelection(baseOffset: 0, extentOffset: 0);
    _setState();
  }

  /// Selects the text from [from] up to, but not including, [to] as in
  /// wxWidgets. [from] and [to] both -1 select all text, [to] alone -1
  /// selects up to the end.
  void setTextSelection( int from, int to ) {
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

  @override
  String getStringSelection( ) {
    final selection = _textEditingController.selection;
    if (!selection.isValid) return '';
    return _textEditingController.text.substring( selection.start, selection.end );
  }

  /// Removes text in given range
  void remove( int from, int to ) {
    _replaceRange( from, to, "" );
  }

  /// Removes text in given range with [value]
  void replace( int from, int to, String value ) {
    _replaceRange( from, to, value );
  }

  /// Sets control to being editable or not, depending on [editable]
  void setEditable( bool editable ) {
    _editable = editable;
    _setState();
  }

  /// Sets max length of text field
  void setMaxLength( int len ) {
    _maxLength = len;
    _setState();
  }

  /// Returns insertion point
  int getInsertionPoint() {
    return _textEditingController.selection.base.offset;
  }

  /// Sets insertion point to [pos]
  void setInsertionPoint( int pos ) {
    _textEditingController.selection =
      TextSelection.collapsed(offset: pos );
  }

  /// Sets insertion point to the end of the text field
  void setInsertionPointEnd( ) {
    _textEditingController.selection =
      TextSelection.collapsed(offset: _textEditingController.text.length);
  }

  /// Clears control and list
  @override
  void clear( ) {
    super.clear();
    // sends the text event through the controller's listener
    _textEditingController.clear();
  }

  /// Copies selected string to clipboard
  void copy( ) {
    final text = getStringSelection();
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text ));
  }

  /// Copies selected string to clipboard and cuts it out
  void cut( ) {
    final text = getStringSelection();
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text ));
    final selection = _textEditingController.selection;
    _replaceRange( selection.start, selection.end, "" );
  }

  void paste( ) {
  }

  void redo( ) {
  }

  void undo( ) {
  }

  bool canCopy( ) {
    return getStringSelection().isNotEmpty;
  }

  bool canCut( ) {
    return _editable && getStringSelection().isNotEmpty;
  }

  bool canPaste( ) {
    return false;
  }

  bool canRedo( ) {
    return false;
  }

  bool canUndo( ) {
    return false;
  }

  /// Set value of text field
  void setValue( String value ) {
    changeValue( value );
  }

  /// Returns the value of the text field
  String getValue( ) {
    return _textEditingController.text;
  }

  /// Sets the hint of the text field
  void setHint( String hint ) {
    _hint = hint;
    _setState();
  }

  /// Returns hint of the text field
  String getHint( ) {
    return _hint;
  }

  /// Returns true if text field is empty
  @override  
  bool isEmpty( ) {
    return _textEditingController.text.isEmpty;
  }

  /// Returns true if text field is editable
  bool isEditable( ) {
    return _editable;
  }
}
