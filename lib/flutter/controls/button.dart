// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

/// Represents a button.
/// 
/// It may contain a text label and/or an image ([WxBitmapBundle]) using
/// [setBitmap]. Different platforms may enforce different buttons sizes
/// as per the system's standard. 
/// 
/// Using buttons with certain pre-defined IDs like [wxID_OK], [wxID_CANCEL]
/// or [wxID_APPLY] in a [WxDialog] will automatically close the dialog
/// using event handlers in [WxDialog]. See also [WxDialog.setAffirmativeId].
/// 
/// Example usage
/// ```dart
///  final myButton = WxButton( parent, -1, "Start it!");
///  myButton.bindButtonEvent((_)
///  {
///    // actually start something!
///  }, -1);
///```
///
/// Main interface
/// * [setLabel]
/// * [getLabel]
/// * [setBackgroundColour]
/// * [getBackgroundColour]
///
/// # Events emitted
/// [Button](/wxdart/wxGetButtonEventType.html) event gets sent when the button is pressed. |
/// | ----------------- |
/// | void bindButtonEvent( void function( [WxCommandEvent] event ), int id ) |
/// | void unbindButtonEvent( int id ) |
/// 
/// # Windows styles
/// | constant | meaning |
/// | -------- | -------- |
/// | wxBU_LEFT | 0x0040 |
/// | wxBU_TOP | 0x0080 |
/// | wxBU_RIGHT | 0x0100 |
/// | wxBU_BOTTOM | 0x0200 |
/// | wxBU_ALIGN_MASK | ( wxBU_LEFT \| wxBU_TOP \| wxBU_RIGHT \| wxBU_BOTTOM ) |
/// | wxBU_EXACTFIT | 0x0001 |
/// | wxBU_NOTEXT | 0x0002 |
/// | wxBORDER_NONE | a flat button: no frame and no background until the mouse is over it (as in wxWidgets) |
/// 
class WxButton extends WxAnyButton {
  WxButton( super.parent, super.id, String label, { super.pos = wxDefaultPosition, super.size = wxDefaultSize, super.style = 0 } ) 
  {
    if ((_id == wxID_OK) && label.isEmpty) {
      setLabel( "Ok" );
    } else 
    if ((_id == wxID_CANCEL) && label.isEmpty) {
      setLabel( "Cancel" );
    } else 
    if ((_id == wxID_YES) && label.isEmpty) {
      setLabel( "Yes" );
    } else 
    if ((_id == wxID_NO) && label.isEmpty) {
      setLabel( "No" );
    } else {
      setLabel( label );
    }
  }

  bool _isHover = false;
  WxColour ?_buttonColour;

  /// Sets the background colour of the button
  @override 
  void setBackgroundColour( WxColour col ) {
    _buttonColour = col;
  }
  
  /// Gets the background colour of the button. This may
  /// not reflect the actual colour which may be transparent or
  /// complex.
  @override 
  WxColour getBackgroundColour() {
    if (_buttonColour == null) {
      return super.getBackgroundColour();
    }
    return _buttonColour!;
  }

  @override
  Widget _build( BuildContext context )
  {
    Widget? bitmap;
    WxBitmap? wxbitmap; 
    if (_bitmapLabel != null) {
      wxbitmap = _bitmapLabel;
    }
    if (_isHover && (_bitmapCurrent != null)) {
      wxbitmap = _bitmapCurrent;
    }

    if (wxbitmap != null)
    {
      if (wxbitmap.isOk()) {
        bitmap = RawImage( image: wxbitmap._image!, scale: wxbitmap.getScaleFactor(), fit: BoxFit.fitHeight );
      } else {
        wxbitmap._addListener( this );
      }
    }

    // wxBORDER_NONE: a flat button without frame
    final flat = hasFlag( wxBORDER_NONE );
    ButtonStyle? flatButtonStyle;
    if (!wxTheApp.isTouch())
    {
      flatButtonStyle = OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.symmetric(horizontal: 10),
        minimumSize: Size(80,16),
        backgroundColor:  (_buttonColour == null) ? null : Color.fromARGB( 
                _buttonColour!.getAlpha(),
                _buttonColour!.getRed(),
                _buttonColour!.getGreen(),
                _buttonColour!.getBlue() ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(5)),
        ),
        side: flat ? BorderSide.none : null,
      );
    } 
    else
    {
      if (_buttonColour != null || flat) {
        flatButtonStyle = OutlinedButton.styleFrom(
        side: flat ? BorderSide.none : null,
        backgroundColor: (_buttonColour == null) ? null : Color.fromARGB( 
                _buttonColour!.getAlpha(),
                _buttonColour!.getRed(),
                _buttonColour!.getGreen(),
                _buttonColour!.getBlue() ),
      );
      }
    }

    return _buildControl( context, 
      MouseRegion(
        onExit: (event) {
          _isHover = false;
          _setState();
        },
        onHover: (event)  {
          _isHover = true;
          _setState();
        },
        child:
          bitmap == null 
          ? SizedBox( height: fromDIP(32).toDouble(), child:
            OutlinedButton(
              style: flatButtonStyle,
              onPressed: () {
                WxCommandEvent event = WxCommandEvent( wxGetButtonEventType(), getId() );
                event.setEventObject( this );
                processEvent( event ); 
              }, 
              /*
              style: ButtonStyle( 
                shape: WidgetStateProperty<OutlinedBorder?>.all,
              ),
              */
              child: Text ( _labelText ) 
            ) )
          : MaterialButton( 
            // wxBORDER_NONE: flat, highlighted only under the mouse, as
            // wxGTK (GTK_RELIEF_NONE) and wxMSW; without it a thin frame
            elevation: flat ? 0 : null,
            hoverElevation: flat ? 0 : null,
            highlightElevation: flat ? 0 : null,
            onPressed:() {
              WxCommandEvent event = WxCommandEvent( wxGetButtonEventType(), getId() );
              event.setEventObject( this );
              processEvent( event ); 
            }, 
            color: (_buttonColour == null) ? null : Color.fromARGB( 
                _buttonColour!.getAlpha(),
                _buttonColour!.getRed(),
                _buttonColour!.getGreen(),
                _buttonColour!.getBlue() ),
            minWidth: 16,
            padding: EdgeInsetsGeometry.all(0),
            shape: RoundedRectangleBorder(
              side: flat ? BorderSide.none : BorderSide( width: 0.5 ),
              borderRadius: BorderRadius.all(Radius.circular(4))
            ),
            child: 
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                Padding(padding: EdgeInsetsGeometry.all(3), child: bitmap ),
                // no label (e.g. a WxBitmapButton): no space for it either,
                // a small button would overflow otherwise
                if (_label.isNotEmpty)
                  Padding(padding: EdgeInsetsGeometry.only( right: 8), child: Text ( _label ) )
              ])
            ) 
      ) );
    }
}
