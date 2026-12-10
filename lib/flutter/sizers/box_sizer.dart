// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxBoxSizer ----------------------

/// Most important sizer. Lays out child controls in either a 
/// row or a column, depending on [orientation] being wxHORIZONTAL 
/// or wxVERTICAL.
/// 
/// * [WxColumn] is a synonym for a vertical [WxBoxSizer].
/// * [WxRow] is a synonym for a horizontal [WxBoxSizer].
/// 
/// Adding items
/// * [add]
/// * [addSizer]
/// * [addSpacer]
/// * [addStretchSpacer]
/// * [insert]
/// * [insertSizer]
/// * [insertSpacer]
/// * [insertStretchSpacer]
/// * [prepend]
/// * [prependSizer]
/// * [prependSpacer]
/// * [prependStretchSpacer]
/// 
/// Handling of child items
/// * [getItemCount]
/// * [getItem]
/// * [getSizerItem]
/// * [getWindowItem]
/// 
/// Removing (but not deleting) items
/// * [remove]
/// * [removeWindow]
/// * [removeSizer]
/// 
/// Size and position
/// * [getSize]
/// * [getPosition]
/// * [layout]
/// 
/// For each added item, you can usually specify a border (space around the item) 
/// and which of the four sides that border (space) should be:
/// ```dart
/// class MyPanel extends WxPanel {
///   MyPanel( super.parent, super.id ) 
///   {
///     // Create a vertical sizer 
///     final mainSizer = WxBoxSizer(wxVERTICAL);
/// 
///     // Tell panel to actually use that sizer
///     setSizer( mainSizer );
/// 
///     // Create a text field
///     final text = WxTextCtrl( this, -1 );
/// 
///     // Add text field with border (space) of 5 pixel all around
///     mainSizer.add( text, border: 5, flag: wxALL );
///     // same as: mainSizer.add( text, border: 5, flag: WxSizerFlags.borderAll() );
///   }
/// }
/// ``` 
/// If the border (space) should just be left and right of the control,
/// change the flag like this
/// ```dart
///     mainSizer.add( text, border: 5, flag: wxLEFT|wxRIGHT );
///     // same as: mainSizer.add( text, border: 5, flag: WxSizerFlags.border(left: true, right: true) );
/// ``` 
/// The flag field is also used to indicate alignment if there is more space
/// than minimally needed in the secondary direction. In our case, the sizer
/// is vertical so the secondary direction is horizontal. We now want to
/// indicate that the text field should stretch out horizontally completely
/// if the owning panel grows horizontally using the [wxEXPAND] flag:
/// ```dart
///     mainSizer.add( text, border: 5, flag: wxEXPAND|wxLEFT|wxRIGHT );
///     // same as: mainSizer.add( text, border: 5, flag: WxSizerFlags.border(left: true, right: true, halign: WxHAlignment.expand) );
///     // same as: mainSizer.add( text, border: 5, flag: WxSizerFlags.expand(left: true, right: true) );
/// ``` 
/// If, however, you want the text field to not stretch out completely, but
/// rather be aligned to the right, then you use the corresponding [wxALIGN_RIGHT]
/// flag. In our case, this will require the text field to actually have a 
/// given width as there is no "natural" width of a text field (other controls,
/// like [WxButton], have a natural width on a given platfrom determined
/// from label size, presence of an icon and standard button sizes). In this
/// example, we choose an arbitrary 150 pixel width. The two borders of 5 pixels
/// on both sides come on top.
/// 
/// ```dart
///     final text = WxTextCtrl( this, -1, size: WxSize(150,-1) );
///     mainSizer.add( text, border: 5, flag: wxALIGN_RIGHT|wxLEFT|wxRIGHT );
///     // same as: mainSizer.add( text, border: 5, flag: WxSizerFlags.border(left: true, right: true, halign: WxHAlignment.right) );
/// ``` 
/// Often, you will want to stretch out controls also in the primary direction,
/// in our example vertically. This does not make sense for a single-line text field,
/// but does make sense for a multi-line text field. 
/// 
/// Stretching out in the primary direction is achieved using the _proportion_
/// parameter. This can be given to different child items in a sizer and the surplus
/// space (if any) will be distributed across those child items according to their
/// respective _proportion_ parameter. 
/// 
/// We now stretch out the text field both horizontally (using the flag [wxEXPAND])
/// and vertically (using proportion of >1).
/// 
/// ```dart
///     final text = WxTextCtrl( this, -1, style: wxTE_MULTILINE );
///     mainSizer.add( text, border: 5, flag: wxEXPAND|wxALL, proportion: 1 );
///     // same as: mainSizer.add( text, border: 5, flag: WxSizerFlags.borderAll( halign: WxHAlignment.expand ) );
/// ``` 
/// At the end, we create a [WxDialog] with a completely stretched out multiline 
/// [WxTextCtrl] and a right aligned [WxButton] at the bottom.
/// ```dart
/// class MyDialog extends WxDialog {
///   MyDialog( super.parent, super.id, super.title ) 
///   {
///     final mainSizer = WxBoxSizer(wxVERTICAL);
///     setSizer( mainSizer );
/// 
///     final text = WxTextCtrl( this, -1, style: wxTE_MULTILINE );
///     mainSizer.add( text, border: 5, flag: wxEXPAND|wxALL, proportion: 1 );
/// 
///     final button = WxButton( this, wxID_OK, "OK" );
///     mainSizer.add( button, border: 5, flag: wxALIGN_RIGHT|wxALL );
///   }
/// }
/// ```
/// _Experimental API:_
/// To avoid typing errors when constructing the _flag_ parameter, the [WxSizerFlags]
/// class has been introduced  although in a different way than in the original C++ library.
/// In wxDart, [WxSizerFlags] consists of static functions that translate the parameters
/// into the _flag_ parameter.
/// 
/// The same as above, but using the [WxSizerFlags] helper class.
/// 
/// ```dart
/// class MyDialog extends WxDialog {
///   MyDialog( super.parent, super.id, super.title ) 
///   {
///     final mainSizer = WxColumn();
///     setSizer( mainSizer );
/// 
///     final text = WxTextCtrl( this, -1, style: wxTE_MULTILINE );
///     mainSizer.add( text, border: 5, flag: WxSizerFlags.borderAll( halign: WxHAlignment.expand ), proportion: 1 );
/// 
///     final button = WxButton( this, wxID_OK, "OK" );
///     mainSizer.add( button, border: 5, flag: WxSizerFlags.borderAll( halign: WxHAlignment.right ) );
///   }
/// }
/// ``` 
/// 
/// # Constants
/// 
/// These flags determine on which side of a control extra 'border' space should be added
/// 
/// | constant | value |
/// | -------- | -------- |
/// | wxLEFT | 0x0010 |
/// | wxRIGHT | 0x0020 |
/// | wxUP | 0x0040 |
/// | wxDOWN | 0x0080 |
/// | wxTOP | wxUP |
/// | wxBOTTOM | wxDOWN |
/// | wxNORTH | wxUP |
/// | wxSOUTH | wxDOWN |
/// | wxWEST | wxLEFT |
/// | wxEAST | wxRIGHT |
/// | wxALL | (wxUP \| wxDOWN \| wxRIGHT \| wxLEFT) |
/// | wxDIRECTION_MASK | wxALL |
/// 
/// These flags determine the alignment
/// 
/// | constant | value |
/// | -------- | -------- |
/// | wxALIGN_INVALID | -1 |
/// | wxALIGN_NOT | 0x0000 |
/// | wxALIGN_CENTER_HORIZONTAL | 0x0100 |
/// | wxALIGN_CENTRE_HORIZONTAL | wxALIGN_CENTER_HORIZONTAL |
/// | wxALIGN_LEFT | wxALIGN_NOT |
/// | wxALIGN_TOP | wxALIGN_NOT |
/// | wxALIGN_RIGHT | 0x0200 |
/// | wxALIGN_BOTTOM | 0x0400 |
/// | wxALIGN_CENTER_VERTICAL | 0x0800 |
/// | wxALIGN_CENTRE_VERTICAL | wxALIGN_CENTER_VERTICAL |
/// | wxALIGN_CENTER | (wxALIGN_CENTER_HORIZONTAL \| wxALIGN_CENTER_VERTICAL) |
/// | wxALIGN_CENTRE | wxALIGN_CENTER |
/// | wxALIGN_MASK | 0x0f00 |
/// 
/// These flags determine the stretch behaviour. [wxEXPAND] is used for the
/// secondary direction (vertical stretch behaviour in a horizontal sizer and 
/// vice versa). The _proportion_ parameter in [WxSizer.add] determines the
/// stretch behaviour in the primary direction.
/// 
/// | constant | value |
/// | -------- | -------- |
/// | wxSTRETCH_NOT | 0x0000 |
/// | wxSHRINK | 0x1000 (shrink below minimal/initial size, always on in wxDart Flutter) |
/// | wxGROW | 0x2000 |
/// | wxEXPAND | wxGROW |
/// | wxSHAPED | 0x4000 (not supported in wxDart Flutter)|
/// | wxTILE | 0xc000 |
/// | wxSTRETCH_MASK | 0x7000 |

class WxBoxSizer extends WxSizer {

  /// Creates a box sizer with the given orientation
  WxBoxSizer( int orientation ) {
    _orientation = orientation;
  }

  late int _orientation;
  bool _warnedScrollProportion = false;

  /// Sets the orientation
  void setOrientation( int orientation ) {
    _orientation = orientation;
  } 

  /// Returns the orientation
  int getOrientation() {
    return _orientation;
  } 

  @override
  Widget _build( BuildContext context, WxWindow owner ) {
    if (_orientation == wxHORIZONTAL)
    {
      List<Widget> children = [];
      bool hasExpanded = false;

      for (WxSizerItem item in _items)
      {
        final int proportion = item._proportion;

        Widget ? finalWidget;
        if (item._kind == WxSizerKind.spacer)
        {
          item._spacerParentWindow = owner;
          finalWidget = ReportSize( 
            child: SizedBox(
              key: item._spacerWidgetKey,
              width: item._width.toDouble()), 
              onSizeChange: (size) { 
              item._spacerSize = WxSize(size.width.floor(),size.height.floor());
            } 
          );
        } else 
        if (item._kind == WxSizerKind.window)
        {
          if (!item._window!.isShown()) continue;

          WxSize size = item._window!.getMinSize();

          if ((item._window is WxControl) || (item._window!._sizer != null))
          {
            // -1,-1 is natural size for native control
            finalWidget = item._window!._build( context );
            if (((size.x != -1) && (proportion == 0)) || (size.y != -1))
            {
              finalWidget = SizedBox(
                width:  (proportion !=0) ? double.infinity : (size.x != -1) ? size.x.toDouble() : null,
                height: ((item._flag & wxEXPAND) == 0) && (size.y > 0) ? size.y.toDouble() : null,
                child: finalWidget
              );
            }
          }
          else
          {
            // -1 is an invalid size for own controls (unless they have a sizer, see above)
            if ((size.y == -1) && ((item._flag & wxEXPAND) == 0)) {
              wxLogError( "WxRow item with neither height nor wxEXPAND set for ${item._window.runtimeType}" );
              children.add( Text( "Error: no height" ) );
              continue;
            }
            if ((size.x == -1) && (proportion  == 0)) {
              wxLogError( "WxRow item with neither width nor proportion set for ${item._window.runtimeType}" );
              children.add( Text( "Error: no width" ) );
              continue;
            }
            finalWidget = SizedBox(
              width:  (proportion !=0) ? double.infinity : size.x.toDouble(),
              height: ((item._flag & wxEXPAND) == 0) ? size.y.toDouble() : null,
              child: item._window!._build( context )
            );
          }
          if (((item._flag & wxEXPAND) != 0) && (size.y > 0)) {
            // Respect minimum height also when wxEXPAND is given
            finalWidget = ConstrainedBox(
                constraints: BoxConstraints( minHeight: size.y.toDouble() ),
                child: finalWidget );
          }
        } else 
        if (item._kind == WxSizerKind.sizer) {
          finalWidget = item._sizer!._build( context, owner );
          // As for windows above: with a proportion, the sizer gets all of
          // its share, also when it is aligned in the other direction (the
          // Align below would loosen the width, and e.g. an IntrinsicWidth
          // would then shrink to its smallest size)
          if (proportion != 0) {
            finalWidget = SizedBox( width: double.infinity, child: finalWidget );
          }
        } else {
          return Text( 'empty WxSizerItem created');
        }

        if ((item._flag & wxEXPAND) != 0) {
          hasExpanded = true;
        } else 
        if ((item._flag & wxALIGN_BOTTOM) != 0) {
          hasExpanded = true;
          finalWidget = Align(
              // Note the -1,0 for the x-axis.
              alignment: const Alignment(-1.0, 1.0),
              child: finalWidget );
        } else 
        if ((item._flag & wxALIGN_CENTRE) != 0) {
          hasExpanded = true;
          finalWidget = Align( 
              // Note the -1,0 for the x-axis.
              alignment: const Alignment(-1.0, 0.0),
              child: finalWidget );
        } else {
          // top
          finalWidget = Align( 
              // Note the -1,0 for the x-axis.
              alignment: const Alignment(-1.0, -1.0),
              child: finalWidget );
        }

        if (((item._flag & wxALL) != 0) && (item._border != 0)) {
          final double b = item._border.toDouble();
          finalWidget = Padding(padding: 
            EdgeInsetsGeometry.fromLTRB(
              (item._flag & wxLEFT) == 0 ? 0 : b, 
              (item._flag & wxTOP) == 0 ? 0 : b, 
              (item._flag & wxRIGHT) == 0 ? 0 : b, 
              (item._flag & wxBOTTOM) == 0 ? 0 : b), 
            child: finalWidget);
        }

        if (proportion != 0) {
          Expanded exp = Expanded(flex: proportion, child: finalWidget);
          finalWidget = exp;
        }

        children.add( finalWidget );
      }

      Widget row = 
        (hasExpanded) 
        ? IntrinsicHeight (
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: children
          )
        )
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children
          );

      return  ReportSize( child: row, 
          onSizeChange: (size) {
            _setSizeInternal( WxSize(size.width.floor(),size.height.floor()) );
          }
        );
    } else {

      List<Widget> children = [];
      bool hasExpanded = false;

      for (WxSizerItem item in _items)
      {
        // In a window scrolling vertically there is no extra space to
        // distribute: as in wxWidgets, where the proportion then has no
        // effect (and Flutter can't flex in an unbounded direction)
        int proportion = item._proportion;
        if (owner is WxScrolledWindow) {
          proportion = ((item._proportion != 0) && owner.hasFlag(wxVSCROLL) && (owner._scrollTargetWindow == owner)) ? 0 : item._proportion;
          if ((proportion != item._proportion) && !_warnedScrollProportion) {
            _warnedScrollProportion = true;
            wxLogWarning( "WxColumn: the proportion of an item in a window scrolling vertically "
                          "is ignored in wxDart Flutter" );
          }
        }

        Widget ? finalWidget;
        if (item._kind == WxSizerKind.spacer)
        {
          item._spacerParentWindow = owner;
          finalWidget = ReportSize( 
            child: SizedBox(
              key: item._spacerWidgetKey,
              height: item._height.toDouble()), 
              onSizeChange: (size) { 
              item._spacerSize = WxSize(size.width.floor(),size.height.floor());
            } 
          );
        } else 
        if (item._kind == WxSizerKind.window)
        {
          if (!item._window!.isShown()) continue;

          WxSize size = item._window!.getMinSize();

          if ((item._window is WxControl) || (item._window!._sizer != null))
          {
            // -1,-1 is natural size for native control
            finalWidget = item._window!._build( context );
            if (((size.y != -1) && (proportion == 0)) || (size.x != -1))
            {
              finalWidget = SizedBox(
                width: ((item._flag & wxEXPAND) == 0) && (size.x > 0) ? size.x.toDouble() : null,
                height:  (proportion !=0) ? double.infinity : (size.y != -1) ? size.y.toDouble() : null,
                child: finalWidget
              );
            }
          }
          else
          {
            // -1 is an invalid size for own controls (unless they have a sizer, see above)
            if ((size.x == -1) && ((item._flag & wxEXPAND) == 0)) {
              wxLogError( "WxColumn item with neither width nor wxEXPAND set for ${item._window.runtimeType}" );
              children.add( Text( "Error: no width" ) );
              continue;
            }
            if ((size.y == -1) && (proportion  == 0)) {
              wxLogError( "WxColumn item with neither height nor proportion set for ${item._window.runtimeType}" );
              children.add( Text( "Error: no height" ) );
              continue;
            }
            finalWidget = SizedBox(
              width: ((item._flag & wxEXPAND) == 0) ? size.x.toDouble() : null,
              height:  (proportion !=0) ? double.infinity : size.y.toDouble(),
              child: item._window!._build( context )
            );
          }
          if (((item._flag & wxEXPAND) != 0) && (size.x > 0)) {
            // Respect minimum width also when wxEXPAND is given
            finalWidget = ConstrainedBox(
                constraints: BoxConstraints( minWidth: size.x.toDouble() ),
                child: finalWidget );
          }
        } else 
        if (item._kind == WxSizerKind.sizer) {
          finalWidget = item._sizer!._build( context, owner );
          if (proportion != 0) {
            finalWidget = SizedBox( height: double.infinity, child: finalWidget );
          }
        } else {
          return Text( 'empty WxSizerItem created');
        }

        // Align in a Column makes an owning Wrap expand infinitely
        if (!_childOfWrapSizer) 
        {
          if ((item._flag & wxEXPAND) != 0) {
            hasExpanded = true;
          } else 
          if ((item._flag & wxALIGN_RIGHT) != 0) {
            hasExpanded = true;
            finalWidget = Align( 
                alignment: const Alignment(1.0, 0),
                child: finalWidget );
          } else 
          if ((item._flag & wxALIGN_CENTRE) != 0) {
            hasExpanded = true;
            finalWidget = Align( 
                alignment: const Alignment(0, 0),
                child: finalWidget );
          } else {
            // left
            finalWidget = Align( 
                alignment: const Alignment(-1.0, 0),
                child: finalWidget );
          }
        }

        if (((item._flag & wxALL) != 0) && (item._border != 0)) {
          final double b = item._border.toDouble();
          finalWidget = Padding(padding: 
            EdgeInsetsGeometry.fromLTRB(
              (item._flag & wxLEFT) == 0 ? 0 : b, 
              (item._flag & wxTOP) == 0 ? 0 : b, 
              (item._flag & wxRIGHT) == 0 ? 0 : b, 
              (item._flag & wxBOTTOM) == 0 ? 0 : b), 
            child: finalWidget);
        }

        if (proportion != 0) {
          Expanded exp = Expanded(flex: proportion, child: finalWidget);
          finalWidget = exp;
        }

        children.add( finalWidget );
      }

      Widget col = 
        (hasExpanded) 
        ? IntrinsicWidth (
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: children
          )
        )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children
          );

      return  ReportSize( child: col, 
          onSizeChange: (size) {
            _setSizeInternal( WxSize(size.width.floor(),size.height.floor()) );
          }
        );
    }
  }
}
