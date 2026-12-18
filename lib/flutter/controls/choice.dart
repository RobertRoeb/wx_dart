// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- drop-down menus ----------------------

// The look of the drop-down menus of WxChoice, WxComboBox and
// WxBitmapComboBox, kept in one place so that it is easy to change (and
// maybe to make configurable later).

/// Corner radius of the menu
const double _kMenuBorderRadius = 4.0;

/// Space above the first and below the last item
const double _kMenuPadding = 6.0;

/// Space left and right of the text of an item
const double _kMenuItemPadding = 12.0;

/// Space left and right of the text of an item on touch devices
const double _kMenuItemPaddingTouch = 16.0;

/// Added to the text height for the height of an item on the desktop
const double _kMenuItemExtraHeight = 12.0;

/// Background of the selected item
const Color _kMenuSelectedItemColour = Color.fromARGB( 40, 128, 128, 128 );

/// Space between an item's bitmap and its text
const double _kMenuItemIconGap = 8.0;

/// Width of the triangle that opens the menu, including its space
const double _kMenuTriangleWidth = 17.0;

/// Height of a menu item: compact on the desktop, big enough for a finger
/// on touch devices
double _wxMenuItemHeight( WxWindow win ) {
  if (wxTheApp.isTouch()) return kMinInteractiveDimension;
  return win.getTextExtent( "Hg" ).y + _kMenuItemExtraHeight;
}

/// Style of the menu, at least [minWidth] wide (the width of the control)
MenuStyle _wxMenuStyle( double minWidth ) {
  return MenuStyle(
    padding: const WidgetStatePropertyAll( EdgeInsets.symmetric( vertical: _kMenuPadding ) ),
    shape: WidgetStatePropertyAll( RoundedRectangleBorder( borderRadius: BorderRadius.circular( _kMenuBorderRadius ) ) ),
    minimumSize: minWidth > 0 ? WidgetStatePropertyAll( Size( minWidth, 0 ) ) : null,
    visualDensity: wxTheApp.isTouch() ? VisualDensity.standard : VisualDensity.compact,
  );
}

/// Style of one menu item. Note that a negative VisualDensity would
/// shrink the minimum height, so it is only used on the desktop.
ButtonStyle _wxMenuItemStyle( double height, bool selected ) {
  final touch = wxTheApp.isTouch();
  return MenuItemButton.styleFrom(
    minimumSize: Size( 0, height ),
    padding: EdgeInsets.symmetric( horizontal: touch ? _kMenuItemPaddingTouch : _kMenuItemPadding ),
    visualDensity: touch ? VisualDensity.standard : const VisualDensity( vertical: -4 ),
    tapTargetSize: touch ? MaterialTapTargetSize.padded : MaterialTapTargetSize.shrinkWrap,
    backgroundColor: selected ? _kMenuSelectedItemColour : null,
  );
}

/// Opens or closes the menu of a control. Before opening, the width of the
/// control is measured, so that the menu is at least as wide: [setWidth]
/// stores it and returns true if it changed (and a rebuild was requested),
/// then the menu opens after that frame.
void _wxToggleMenu( MenuController controller, BuildContext context, bool Function( double ) setWidth ) {
  if (controller.isOpen) {
    controller.close();
    return;
  }
  final box = context.findRenderObject();
  final width = (box is RenderBox && box.hasSize) ? box.size.width : 0.0;
  if (!setWidth( width )) {
    // width unchanged: no rebuild needed, open right away
    controller.open();
    return;
  }
  // open after the rebuild with the new width. Make sure that there is a
  // frame at all, otherwise the callback waits for the next mouse move.
  WidgetsBinding.instance.addPostFrameCallback( (_) => controller.open() );
  WidgetsBinding.instance.scheduleFrame();
}

/// The triangle that shows that a menu can be opened
Widget _wxMenuTriangle( { bool up = false } ) {
  return Padding(
    padding: const EdgeInsets.only( left: 4 ),
    child: CustomPaint(
      size: const Size( _kMenuTriangleWidth - 4, 12 ),
      painter: TrianglePainter( up, border: 4 ),
    ) );
}

// ------------------------- wxChoice ----------------------

/// Offers the user a choice of items.
///
/// Example usage:
///```dart
///    // Create choice control
///    final choice = WxChoice( parent, -1, choices: ['Choice #1','Choice #2','Choice #3'], size: WxSize(200, -1) );
/// 
///    // bind event when user selects an item
///    choice.bindChoiceEvent((event) {
///      final selection = event.getInt();
///    }, -1 );
///```
/// 
/// [Choice](/wxdart/wxGetChoiceEventType.html) event gets sent when the user has selected an item |
/// | ----------------- |
/// | void bindChoiceEvent( void function( [WxCommandEvent] event ), int id ) |
/// | void unbindChoiceEvent( int id ) |
/// 
/// # Window style
/// | constant | meaning |
/// | -------- | -------- |
/// | wxCB_SORT | 0x0008 (sort items) |
/// 
/// Main interface
/// * [getCount]
/// * [isEmpty]
/// * [setString]
/// * [getString]
/// * [getStrings]
/// * [findString]
/// 
/// Selection interface
/// * [setSelection]
/// * [getSelection]
/// * [select] same as [setSelection]
/// * [setStringSelection]
/// * [getStringSelection]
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
/// Client data interface
/// * [setClientData]
/// * [getClientData]
/// 
/// Configuration
/// * [isSorted]
/// * [setColumns]
/// * [getColumns]


class WxChoice extends WxItemContainer {

  // Size before the control is built, see WxWindow._doGetBestSize
  @override
  WxSize _doGetBestSize() => WxSize( -1, wxTheApp.isTouch() ? _kTouchTextFieldHeight : getTextExtent( "Hg" ).y + 8 );

  // see WxWindow.getSizeFromTextSize: the label in the style of the theme,
  // the triangle and a padding of 4 on both sides, as in _build
  @override
  WxSize _doGetSizeFromTextSize( int xlen, int ylen ) {
    // (and 4 pixels more, measured: the label overflowed by 3 in touch mode)
    final width = _wxFieldTextWidth( this, xlen, field: false ) + _kMenuTriangleWidth + 8 + 4;
    return WxSize( width.ceil(), _doGetBestSize().y );
  }

  WxChoice( super.parent, super.id, { super.pos, 
     super.size, List<String>? choices,  super.style } ) 
{
    if (choices != null) {
      for (final str in choices) {
        _items.add( _WxItem( str ) );
      }
    }
    _selection = -1;
    _resort();
  }

  bool _ignoreNextKillEvent = false;

  /// Set number of columns on platforms supporting it
  void setColumns( int cols ) {
  }

  /// Returns number of columns
  int getColumns( ) {
    return 1;
  }

  /// returns true if items are sorted by the control
  bool isSorted( ) {
    return hasFlag(wxCB_SORT);
  }

  final MenuController _menuController = MenuController();
  double _menuWidth = 0;

  bool _setMenuWidth( double width ) {
    if (width == _menuWidth) return false;
    _menuWidth = width;
    _setState();
    return true;
  }

  // selection changed by the user: update and send the event
  void _selectByUser( int index ) {
    if (index < 0 || index >= _items.length) return;
    _selection = index;
    _setState();
    final event = WxCommandEvent( wxGetChoiceEventType(), getId() );
    event.setClientData( getClientData( index ) );
    event.setEventObject( this );
    event.setInt( index );
    event.setString( _items[index].text );
    processEvent( event );
  }

  Widget _buildDesktopMenu( BuildContext context )
  {
    final textColour = wxTheApp.isDark() ? Colors.white : Colors.black;
    final itemHeight = _wxMenuItemHeight( this );
    final current = (_selection >= 0 && _selection < _items.length) ? _items[_selection].text : '';

    double widest = 0;
    for (final item in _items) {
      widest = max( widest, getTextExtent( item.text ).x.toDouble() );
    }

    return MenuAnchor(
      controller: _menuController,
      style: _wxMenuStyle( _menuWidth ),
      menuChildren: [
        for (int i = 0; i < _items.length; i++)
          MenuItemButton(
            style: _wxMenuItemStyle( itemHeight, i == _selection ),
            // hovering must not take the focus away from the control
            requestFocusOnHover: false,
            onPressed: () => _selectByUser( i ),
            child: Text( _items[i].text ),
          ),
      ],
      builder: (context, controller, child) {
        return Focus(
          focusNode: _focusNode,
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
            final key = event.logicalKey;
            if (key == LogicalKeyboardKey.arrowDown && !controller.isOpen) {
              _selectByUser( _selection + 1 );
              return KeyEventResult.handled;
            }
            if (key == LogicalKeyboardKey.arrowUp && !controller.isOpen) {
              _selectByUser( _selection - 1 );
              return KeyEventResult.handled;
            }
            if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter) {
              _wxToggleMenu( controller, context, _setMenuWidth );
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _focusNode?.requestFocus();
              _wxToggleMenu( controller, context, _setMenuWidth );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric( horizontal: 4, vertical: 2 ),
              // As wide as the widest item. No LayoutBuilder here: sizers
              // like WxFlexGridSizer ask for the intrinsic width, which a
              // LayoutBuilder can't answer. wxEXPAND or an explicit size
              // give tight constraints, which override this width.
              child: SizedBox(
                width: widest + _kMenuTriangleWidth,
                child: Row( children: [
                  Expanded( child: Text( current, maxLines: 1, softWrap: false,
                    overflow: TextOverflow.ellipsis, style: TextStyle( color: textColour ) ) ),
                  _wxMenuTriangle(),
                ] ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget _build(BuildContext context)
  {
    if (_focusNode == null)
    {
      _focusNode = FocusNode();
      _focusNode!.addListener( ()
      {
        if (_focusNode!.hasFocus) {
            _hasFocus2 = true;
            final event = WxFocusEvent( wxGetSetFocusEventType(), getId() );
            event.setEventObject( this );
            processEvent(event);
        } else {
            if (_ignoreNextKillEvent) {
              _ignoreNextKillEvent = false;
            } else {
              _hasFocus2 = false;
              final event = WxFocusEvent( wxGetKillFocusEventType(), getId() );
              event.setEventObject( this );
              processEvent(event);
            }
        }

      } );
    }

    Widget finalWidget;

    if (wxTheApp.isTouch()) {
      finalWidget = DropdownButton<String>(
        focusNode: _focusNode,
        icon: Padding( 
          padding: EdgeInsetsGeometry.only( left: 4 ),
          child: CustomPaint(
            size: const Size(13, 12), 
            painter: TrianglePainter( false, border: 4 ),
          )
        ),
        value: _selection == -1 ? null : getStringSelection(),
        onChanged: (value) {
          if (value != null) {
            _selectByUser( findString(value) );
          }
        },
        items: _items.map<DropdownMenuItem<String>>((_WxItem value) {
          return DropdownMenuItem<String>(value: value.text, child: Text(value.text));
        }).toList(),
      );
    } else {
      // DropdownButton insists on menu items of at least 48 pixels
      // (kMinInteractiveDimension), much too big for a desktop. MenuAnchor
      // allows compact items like a native choice control.
      finalWidget = 
       Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          _ignoreNextKillEvent = true;
        },
        child:
        // Container asserts that not both color and decoration are given
        ColoredBox(
          color: (wxTheApp.isDark() ? Colors.grey[900] : Colors.white)!,
          child: DecoratedBox(
            decoration: UnderlineTabIndicator(
              borderSide: 
                BorderSide(
                  color: wxTheApp._getSeedColor() ),
            ),
            child: _buildDesktopMenu( context ) ) ) );
    }

    return _buildControl(context, finalWidget );
  }
}
