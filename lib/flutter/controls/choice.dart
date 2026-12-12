// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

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
    final itemHeight = getTextExtent( "Hg" ).y + 12.0;
    final width = getSize().x;
    final current = (_selection >= 0 && _selection < _items.length) ? _items[_selection].text : '';
    final highlight = Color.fromARGB( 40, 128, 128, 128 );

    double widest = 0;
    for (final item in _items) {
      widest = max( widest, getTextExtent( item.text ).x.toDouble() );
    }

    final triangle = Padding(
      padding: const EdgeInsets.only( left: 4 ),
      child: CustomPaint(
        size: const Size(13, 12),
        painter: TrianglePainter( false, border: 4 ),
      ) );

    const double borderRadius = 4.0;
    const double menuPadding = 6.0;
    const double menuItemPadding = 12.0;

    return MenuAnchor(
      controller: _menuController,
      style: MenuStyle(
        padding: const WidgetStatePropertyAll( EdgeInsets.symmetric( vertical: menuPadding ) ),
        shape: WidgetStatePropertyAll( RoundedRectangleBorder( borderRadius: BorderRadius.circular( borderRadius ) ) ),
        minimumSize: width > 0 ? WidgetStatePropertyAll( Size( width.toDouble(), 0 ) ) : null,
        visualDensity: VisualDensity.compact,
      ),
      menuChildren: [
        for (int i = 0; i < _items.length; i++)
          MenuItemButton(
            style: MenuItemButton.styleFrom(
              minimumSize: Size( 0, itemHeight ),
              padding: const EdgeInsets.symmetric( horizontal: menuItemPadding ),
              visualDensity: const VisualDensity( vertical: -4 ),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: i == _selection ? highlight : null,
            ),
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
              controller.isOpen ? controller.close() : controller.open();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _focusNode?.requestFocus();
              controller.isOpen ? controller.close() : controller.open();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric( horizontal: 4, vertical: 2 ),
              child: LayoutBuilder( builder: (context, constraints) {
                final text = Text( current, maxLines: 1, softWrap: false,
                  overflow: TextOverflow.ellipsis, style: TextStyle( color: textColour ) );
                if (constraints.hasBoundedWidth) {
                  return Row( children: [ Expanded( child: text ), triangle ] );
                }
                // no width given: as wide as the widest item
                return Row( mainAxisSize: MainAxisSize.min,
                  children: [ SizedBox( width: widest, child: text ), triangle ] );
              } ),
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
