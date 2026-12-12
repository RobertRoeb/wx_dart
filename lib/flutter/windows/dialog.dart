// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxDialog ----------------------

/// [WxDialog] a is toplevel window that usually asks the user for some input - although it can be informational only.
/// 
/// Different from a [WxFrame], a [WxDialog] is usually used modally, i.e. when the dialog is shown
/// using [showModal], no other window or frame on screen can receive any input such as mouse clicks.
/// 
/// On small mobile devices, dialogs can be implemented either as a sheet appearing from the bottom
/// or a window filling out most of the screen. wxDart Web and wxDart Flutter on mobile devices
/// make an attempt to guess if the dialog needs to be full screen (based on hierarchy of windows),
/// but you can also force a full screen (not using a bottom sheet) using the wxDIALOG_TOUCH_FULLSCREEN
/// style flag.
/// 
/// On some platforms, a [WxDialog] will be automatically centred on its parent if no position
/// is given (Linux, Flutter) whereas on others platforms you need to call [centreOnParent]
/// after a call to [setSizer] or [setSizerAndFit]. When centering the dialog on the parent,
/// the algorithm can only take into account the control dimensions that are known at that time
/// but e.g. a [WxStaticBitmap] will load its bitmap asynchronously and therefore initially assumes
/// a size of zero. In order to get correct centering, you may need to pass the size of the bitmap
/// with the constructor like this 
/// ```dart
/// final statbm = WxStaticBitmap(this, -1, WxBitmapBundle.fromPNGAsset("image.png"), size: WxSize(300,200));
/// ```
/// 
/// [WxDialog] provides a way to place standard buttons at the bottom of the dialog and their
/// ordering will be done in platform dependent way, using the [createStdDialogButtonSizer] method.
/// On mobile platforms, button will often be places in the titlebar.
/// 
/// [wxDEFAULT_DIALOG_STYLE] is defined as (wxCAPTION | wxSYSTEM_MENU | wxCLOSE_BOX). You
/// way choose different style flags on mobile devices, where a caption is unusual (and system
/// menus and close boxes don't exist).
/// 
/// wxDart (Flutter, Native and Web) uses events ([WxInitDialogEvent] and [WxDialogValidateEvent])
/// to inform about when to transfer data to/from the dialog and when to validate input (see below).
/// 
/// Dialogs are most often closed with a button having a standard id like [wxID_OK] or [wxID_CANCEL]
/// and this is returned to the calling code for information. The return value from WxDialog.showModal()
/// is retrieved through a callback function.
/// ```dart
///     void showSomeDialog()
///     {
///       final dialog = MyDialog(this);
///       dialog.showModal( (ret, data) {
///         if (ret == wxID_OK) {
///           // Pressed OK
///         } else {
///           // Cancelled dialog
///         }
///       });
///     }
/// ```
/// 
/// If the return value is not relevant, you can pass null to [showModal]:
/// 
/// ```dart
///     void showSomeDialog()
///     {
///       final dialog = MyDialog(this);
///       dialog.showModal(null);
///     }
/// ```
/// [showModal] will also destroy the dialog, so you cannot call [showModal] twice.
/// 
/// Here is a simple example
/// 
/// ```dart
/// class MyDialog extends WxDialog {
///   MyDialog( super.parent, super.id, super.title, String data ) 
///   {
///     // create main sizer 
///     final mainSizer = WxColumn();
/// 
///     // create text field
///     final text = WxTextCtrl( this, -1, style: wxTE_MULTILINE );
///     // and tell main sizer to make it stretch and have a border
///     mainSizer.add( text, border: 5, flag: wxALL|wxEXPAND, proportion: 1 );
/// 
///     // create OK and Cancel buttons
///     final buttons = createStdDialogButtonSizer( wxOK|wxCANCEL );
/// 
///     // add button sizer to main sizer
///     mainSizer.addSizer( buttons, flag: wxALL|wxALIGN_RIGHT );
/// 
///     // Tell dialog to actually use the main sizer and to use it
///     // to determine the initial size
///     setSizerAndFit( mainSizer );
/// 
///     // Centre the dialog on the parent window where not already
///     // done automatically
///     centreOnParent();
/// 
///     // Transfer data to the dialog (controls). In many cases
///     // this can also be done when creating the control 
///     bindInitDialogEvent( (_) {
///       text.setValue( data );
///     });
///
///     // Validate entered data and transfer it somewhere if OK
///     bindDialogValidateEvent( (event) {
///       final newdata = text.getValue();
///       // do some test on newdata
///       if (newdata.length > 17) {
///         // text too long! veto event (don't allow to close the dialog)
///         event.veto();
///         return;
///       } else {
///         // data looks good, transfer data back
///         data = newdata;
///       }
///     }, -1); 
///   }
/// }
/// ``` 
/// 
/// # Events emitted
/// 
/// [InitDialog](/wxdart/wxGetInitDialogEventType.html) event gets sent when the dialog has been created. |
/// | ----------------- |
/// | void bindInitDialogEvent( void function( [WxInitDialogEvent] event ) ) |
/// | void unbindInitDialogEvent() |
/// 
/// [DialogValidate](/wxdart/wxGetDialogValidateEventType.html) event gets sent when the dialog is about to be closed. |
/// | ----------------- |
/// | void bindDialogValidateEvent( void function( [WxDialogValidateEvent] event ) ) |
/// | void unbindDialogValidateEvent() |

class WxDialog extends WxTopLevelWindow {
  /// Creates a dialog with the given [id] and [title].
  /// 
  /// It will also install event handlers for default dialog buttons.
  WxDialog( super.parent, super.id, super.title, { super.pos, super.size, super.style = wxDEFAULT_DIALOG_STYLE } )
  {
    bindButtonEvent( _onButton, wxID_YES );
    bindButtonEvent( _onButton, wxID_NO );
    bindButtonEvent( _onButton, wxID_OK );
    bindButtonEvent( _onButton, wxID_APPLY );
    bindButtonEvent( _onButton, wxID_CANCEL );
  }

  int _retCode = 0;
  int _affirmativeId = wxID_OK;
  int _escapeId = wxID_CANCEL;
  bool _isModal = false;
  bool _hasSentInitEvent = false;
  int _buttonFlags = 0;
  bool _synchronous = false;
  bool _makeFit = false;
  bool _rebuildDialog = false;
  void Function( int, dynamic )? _onReturn;
  
  /// Associate [sizer] with this window and resize it to make it fit the 
  /// minimal constraints of it. Under wxDart Flutter, the fitting is automatically
  /// achieved by the Flutter layout mechanism. 
  @override
  void setSizerAndFit( WxSizer sizer ) {
    super.setSizerAndFit( sizer );
    _makeFit = true;
  }

  /// Returns ID that closes the dialog with user indicating to accept the
  /// input (like hitting OK). 
  /// 
  /// Default is wxID_OK.
  int getAffirmativeId() {
    return _affirmativeId;
  }

  /// Sets ID that closes the dialog like hitting OK. Default is wxID_OK.
  void setAffirmativeId( int id ) {
    _affirmativeId = id;
  }

  /// Returns ID that closes the dialog like hitting ESC.
  /// 
  /// Default is wxID_CANCEL.
  int getEscapeId() {
    return _escapeId;
  }
  /// Sets ID that closes the dialog like hitting ESC. Default is wxID_CANCEL.
  void setEscapeId( int id ) {
    _escapeId = id;
  }

  /// Returns a sizer with buttons in a platform dependent order
  /// and layout. For possible values of [flag], see [createStdDialogButtonSizer]
  WxSizer createButtonSizer( int flags ) {
    return createStdDialogButtonSizer( flags );
  }

  WxSizer createSeparatedButtonSizer( int flags ) {
    return createStdDialogButtonSizer( flags );
  }

  /// Returns a [WxSizer] containing a horizontal element
  /// separating logical groups in a platform dependent way.
  /// It may return the incoming [sizer] unchanged.
  WxSizer createSeparatedSizer( WxSizer sizer ) {
    return sizer;
  }

/// Returns a sizer with standard dialotg buttons in a platform dependent order
/// and layout. For possible values of [flag], see [createStdDialogButtonSizer]
/// and sets the respective affirmative and escape IDs that close the dialog,
/// 
/// # flag 
/// [ constant | value |
/// | -------- | -------- |
/// | wxYES | button with id wxID_YES |
/// | wxNO | button with id wxID_NO |
/// | wxYES_NO | 2 button with id wxID_NO and wxID_YES |
/// | wxOK | button with id wxID_OK |
/// | wxCANCEL | button with id wxID_CANCEL |
/// | wxAPPLY | button with if wxID_APPLY |
/// | wxHELP | button with if wxID_HELP |
  WxSizer createStdDialogButtonSizer( int flags )
  {
    _buttonFlags = flags;
    WxBoxSizer sizer = WxBoxSizer( wxHORIZONTAL );
    if ((flags & wxHELP) != 0) {
      sizer.add( WxButton(this, wxID_HELP, "Help"), flag: wxALL, border: 10  );
      sizer.addStretchSpacer();
    } else {
      sizer.addStretchSpacer();
    }
    if ((flags & wxYES) != 0) {
      _affirmativeId = wxID_YES;
      sizer.add( WxButton(this, wxID_YES, "Yes" ), flag: wxALL, border: 10 );
    }
    if ((flags & wxNO) != 0) {
      _escapeId = wxID_NO;
      sizer.addSpacer(30);
      sizer.add( WxButton(this, wxID_NO, "No"), flag: wxALL, border: 10 );
    }
    if ((flags & wxOK) != 0) {
      sizer.add( WxButton(this, wxID_OK, "Ok" ), flag: wxALL, border: 10 );
    }
    if ((flags & wxAPPLY) != 0) {
      _affirmativeId = wxID_APPLY;
      sizer.addSpacer(30);
      sizer.add( WxButton(this, wxID_APPLY, "Apply"), flag: wxALL, border: 10 );
    }
    if ((flags & wxCANCEL) != 0) {
      sizer.addSpacer(30);
      sizer.add( WxButton(this, wxID_CANCEL, "Cancel"), flag: wxALL, border: 10 );
    }
    return sizer;
  }

  /// Returns a [WxSizer] containing a text message in a platform dependant way.
  WxSizer createTextSizer( String message ) {
    final ret = WxBoxSizer( wxVERTICAL );
    ret.add( WxStaticText( this, -1, message, style: wxST_WRAP  ) );
    return ret;
  }

  /// Returns the return code of the dialog once it has been closed. 
  /// The return code is the ID of the button that closed the dialog,
  /// often either of [wxID_OK] or [wxID_CANCEL].
  /// 
  /// For modal dialogs, the way to be informed about the return
  /// code is via the callback given to [showModal]
  int getReturnCode( ) {
    return _retCode;
  }

  void _onButton( WxCommandEvent event ) 
  {
    final id = event.getId();
    if (id == getAffirmativeId())
    {
      final wxevent = WxDialogValidateEvent( id: getId() );
      wxevent.setEventObject( this );
      processEvent( wxevent );
      if (wxevent.isAllowed()) {
        _endDialog( id );
      }
    } else 
    if (id == wxID_APPLY) {
      final wxevent = WxDialogValidateEvent( id: getId() );
      wxevent.setEventObject( this );
      processEvent( wxevent );
    } else 
    if (id == getEscapeId()) {
      _endDialog( id );
    }
  }

  void _endDialog( int retCode ) {
    if (_isModal) {
      endModal( retCode );
    } else {
      // ???
    }
  }

  /// Returns true if the dialog is a modal dialog (blocking input
  /// to all other windows)
  bool isModal() {
    return _isModal;
  }

  /// Closes the modal dialog with the given [retCode]. The code that
  /// created and showed the dialog will be informed about this
  /// return code via the callback given to [showModal]
  void endModal( int retCode ) {
    _retCode = retCode;
    _isModal = false;
    if (_synchronous) {
      if (_onReturn != null) {
        _onReturn!( _retCode, null );
      }
    }
    destroy();
  }

  Widget _buildTitleBar()
  {
    final p = wxTheApp.getPrimaryAccentColour();
    Color accent = Color.fromARGB( p.alpha, p.red, p.green, p.blue );

    Widget titleBar = 
          MouseRegion(
            cursor: SystemMouseCursors.grab,
            child:
            Padding(
              padding: EdgeInsets.only( left: 5, right: 30 ),
              child: 
              Container(
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15.0),
                    topRight: Radius.circular(15.0),
                  ), 
                ),
                child: Padding( 
                  padding: EdgeInsets.all(3),
                  child: Center( child: Text( _title ) ) )
          )  )                           
      );

    return titleBar;
  }

  // standard buttons shown in the title bar of a bottom sheet (cancelling
  // ones on the left, confirming ones on the right), see _takeSheetButtons()
  final List<WxButton> _sheetButtonsLeft = [];
  final List<WxButton> _sheetButtonsRight = [];
  WxButton? _sheetHelpButton;

  /// In a bottom sheet, the standard buttons (OK, Cancel, ...) are shown in
  /// its title bar, so that they stay visible when the content scrolls.
  /// The buttons themselves are hidden; a tap in the title bar presses them.
  void _takeSheetButtons()
  {
    _sheetButtonsLeft.clear();
    _sheetButtonsRight.clear();
    _sheetHelpButton = null;
    void take( int id, List<WxButton> list ) {
      final button = findWindow( id );
      if (button is! WxButton || !button.isShown()) return;
      if (_sheetButtonsLeft.contains(button) || _sheetButtonsRight.contains(button)) return;
      list.add( button );
      button.hide();
    }
    take( getEscapeId(), _sheetButtonsLeft );
    take( wxID_NO, _sheetButtonsLeft );
    // help as a "?" icon after the cancelling buttons
    take( wxID_HELP, _sheetButtonsLeft );
    if (_sheetButtonsLeft.isNotEmpty && _sheetButtonsLeft.last.getId() == wxID_HELP) {
      _sheetHelpButton = _sheetButtonsLeft.last;
    }
    take( wxID_APPLY, _sheetButtonsRight );
    take( getAffirmativeId(), _sheetButtonsRight );
    take( wxID_YES, _sheetButtonsRight );
  }

  Widget _sheetAction( WxButton button, Color colour )
  {
    void press() {
      if (!button.isEnabled()) return;
      final event = WxCommandEvent( wxGetButtonEventType(), button.getId() );
      event.setEventObject( button );
      event.setString( button.getLabelText() );
      button.processEvent( event );
    }
    if (button == _sheetHelpButton) {
      return IconButton(
        icon: const Icon( Icons.help_outline ),
        color: colour,
        tooltip: button.getLabelText(),
        constraints: const BoxConstraints( minWidth: 44, minHeight: 44 ),
        onPressed: press,
      );
    }
    return TextButton(
      style: TextButton.styleFrom( minimumSize: const Size(48, 44), foregroundColor: colour ),
      onPressed: press,
      child: Text( button.getLabelText(), style: const TextStyle( fontWeight: FontWeight.w600 ) ),
    );
  }

  Widget _buildTitleBarTouch()
  {
    final p = wxTheApp.getPrimaryAccentColour();
    Color accent = Color.fromARGB( p.alpha, p.red, p.green, p.blue );
    final textColour = wxTheApp.isDark() ? Colors.white : Colors.black;

    if (_sheetButtonsLeft.isNotEmpty || _sheetButtonsRight.isNotEmpty) {
      return Container(
        height: 44,
        decoration: (hasFlag(wxCAPTION)) ? BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(8.0),
            topRight: Radius.circular(8.0),
          ),
        ) : null,
        padding: const EdgeInsets.symmetric( horizontal: 2 ),
        child: CustomMultiChildLayout( delegate: _SheetTitleLayout(), children: [
          LayoutId( id: _SheetTitleLayout.left, child: Row( mainAxisSize: MainAxisSize.min,
            children: [ for (final b in _sheetButtonsLeft) _sheetAction( b, textColour ) ] ) ),
          LayoutId( id: _SheetTitleLayout.right, child: Row( mainAxisSize: MainAxisSize.min,
            children: [ for (final b in _sheetButtonsRight) _sheetAction( b, textColour ) ] ) ),
          LayoutId( id: _SheetTitleLayout.title, child: Text( _title,
            maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis,
            style: TextStyle( color: textColour, fontWeight: FontWeight.w600 ) ) ),
        ] ),
      );
    }

    Widget titleBar = 
          MouseRegion(
            cursor: SystemMouseCursors.grab,
            child:
              Container(
                decoration: (hasFlag(wxCAPTION)) ? BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8.0),
                    topRight: Radius.circular(8.0),
                  ), 
                ) : null,
                child: Padding( 
                  padding: EdgeInsets.all(3),
                  child: Center( child: 
                    Text( _title, style: TextStyle( color: wxTheApp.isDark() ? Colors.white : Colors.black)  ) ) )
          )                           
      );

    return titleBar;
  }

  bool _isNumberOfAncestorGreaterThan( WxWindow current, int number, int start )
  {
    start++;
    if (start > number) return true;
    for (final child in current._children)
    {
      if (!child.isShown()) continue;
      if (child is WxTopLevelWindow) continue;
      if (child is WxButton) continue;
      if (_isNumberOfAncestorGreaterThan(child, number,start)) return true;
    }

    return false;
  }

  void showModal( void Function( int, dynamic )? onReturn )
  {
    // on touch devices, dialogs with much content (or with the style
    // wxDIALOG_TOUCH_FULLSCREEN) are shown in full screen, others as a
    // bottom sheet
    if (wxTheApp.isTouch() && (hasFlag(wxDIALOG_TOUCH_FULLSCREEN) || _isNumberOfAncestorGreaterThan(this,4,0)))
    {
      final ok = findWindow( wxID_OK );
      if (ok != null) {
        ok.hide();
      }
      final cancel = findWindow( wxID_CANCEL );
      if (cancel != null) {
        cancel.hide();
      }
      final apply = findWindow( wxID_APPLY );
      if (apply != null) {
        apply.hide();
      }
      _isModal = true;
      _synchronous = true;
      _onReturn = onReturn;
          if (!_hasSentInitEvent)
            {
              final event = WxInitDialogEvent( id: getId() );
              event.setEventObject( this );
              processEvent( event );
              _hasSentInitEvent = true;
            }
      super.show();
      return;
    }

    _showModalAsync().then( (id) {
      if (onReturn != null) {
        onReturn( id, null );
      }
    });
  }

  /// Wraps [child] in IntrinsicHeight if the dialog has no given height
  Widget _wrapIntrinsicHeight( Widget child ) {
    if (_initialSize.y != -1) return child;
    return IntrinsicHeight( child: child );
  }

  Future<int> _showModalAsync( ) async
  {
    BuildContext? parentContext = _navigatorKey.currentContext;
    if (parentContext == null) {
      return wxID_CANCEL;
    } 
    _isModal = true;

    // showXXX pushes the dialog
    _hasBeenPushed = true;

    if (wxTheApp.isTouch())
    {
      final double screenWidth = MediaQuery.sizeOf(parentContext).width;
      double windowWidth = screenWidth-10;
      _takeSheetButtons();

      await showModalBottomSheet<void>(
          context: parentContext,
          // the sheet may become as high as the screen below the status bar
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Colors.transparent,
          builder: (BuildContext context)
          {
          if (!_hasSentInitEvent)
            {
              final event = WxInitDialogEvent( id: getId() );
              event.setEventObject( this );
              processEvent( event );
              _hasSentInitEvent = true;
            }
            // An on-screen keyboard pushes the sheet up instead of covering it
            return Padding(
              padding: EdgeInsets.only( bottom: MediaQuery.viewInsetsOf(context).bottom ),
              child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topRight: Radius.circular(15.0),
                        topLeft: Radius.circular(15.0)),
                    color: wxTheApp.isDark() ? Colors.grey[800] : Colors.white,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withAlpha(80),
                          spreadRadius: 0,
                          blurRadius: 8,
                          offset: Offset(0, 4))
                    ]),
                width: windowWidth,
                // height: windowHeight,
                child: Padding(
                    padding: EdgeInsets.all(5),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // the title bar (with OK/Cancel) stays at the top
                        _buildTitleBarTouch(),
                        // The content is as high as it needs, at most as high
                        // as the rest of the screen; if it is higher, it scrolls
                        Flexible(
                          child: SingleChildScrollView(
                            child: _initialSize.y == -1
                          ? super._build(context)
                          : SizedBox( height: _initialSize.y.toDouble(), child: super._build(context) ),
                          ),
                        ),
                        // room for the home indicator / gesture bar
                        SizedBox( height: max( 30.0, MediaQuery.paddingOf(context).bottom ) )
                      ]
                    )
                    
                    )));
          }).whenComplete( () {
            if (_retCode == 0) {
              _retCode = wxID_CANCEL;
            }
          }); 
      return _retCode;
    }


    await showDialog( 
      context: parentContext, 
      barrierDismissible: true,
      builder: (BuildContext context)
      {
          if (!_hasSentInitEvent)
          {
            final event = WxInitDialogEvent( id: getId() );
            event.setEventObject( this );
            processEvent( event );
            _hasSentInitEvent = true;
          }
          return  
          _buildTLW( parentContext, 
            // Material controls (DropdownButton of WxChoice, ink effects)
            // need a Material ancestor. showModalBottomSheet() and the
            // Scaffold of full-screen dialogs provide one, showDialog() not.
            Material( type: MaterialType.transparency, child:
            FloatingDialog(
              onClose:() {
                _endDialog( wxID_CANCEL );
              },
              dialogLeft: _position.x == -1 ? null : _position.x.toDouble(),
              dialogTop: _position.y == -1 ? null : _position.y.toDouble(),
              autoCenter: (_position.x == -1) && (_position.y == -1), // FloatingDialog does this internally anyways
              child: 
              IntrinsicWidth( 
              // Without a given height, the dialog is as high as its content
              // needs (as with setSizerAndFit() in wxWidgets). Without
              // IntrinsicHeight, the Expanded below would get the height of
              // the screen, and so would items with a proportion > 0.
              child: _wrapIntrinsicHeight(
              // nothing may be painted outside of the dialog
              ClipRect( 
              child: SizedBox(
                width: _initialSize.x == -1 ? (_makeFit ? null : 500) : _initialSize.x.toDouble(),
                height: _initialSize.y == -1 ? null : _initialSize.y.toDouble(),
                child: 
                Padding(
                  padding: EdgeInsets.all(5),
                  child: _title.isEmpty 
                    ? super._build(context) 
                    : Column( 
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row( 
                          mainAxisSize: MainAxisSize.max,
                          children:[
                            Expanded( 
                              child: _buildTitleBar(),
                            ) 
                          ] 
                        ), 
                        Expanded( child: Row( 
                          children:[
                            Expanded( 
                              child: 
                                Container( 
                                  child: super._build(context) )
                            )
                          ]
                        ) )
                      ]
                    )
                )
              ) ) )
            ) ) )
            );
        }
      ).whenComplete(() {
          if (_retCode == 0) {
            _retCode = wxID_CANCEL;
          }
        
      },); 
    
    return _retCode;
  }

  // This only gets called when the dialog does not fit on a small 
  // screen (see beginning of showModal())
  @override
  Widget _build(BuildContext context)
  {
    List<Widget> actions = [];
    if ((_buttonFlags & wxOK) != 0)
    {
      actions.add( TextButton( 
              child: Text( "Ok" ),
              onPressed: () {
                WxCommandEvent event = WxCommandEvent( wxGetButtonEventType(), wxID_OK );
                event.setEventObject( this );
                processEvent( event ); 
              }
            ));
    }
    if ((_buttonFlags & wxAPPLY) != 0)
    {
      actions.add( TextButton( 
              child: Text( "Apply" ),
              onPressed: () {
                WxCommandEvent event = WxCommandEvent( wxGetButtonEventType(), wxID_APPLY );
                event.setEventObject( this );
                processEvent( event ); 
              }
            ));
    }
    return Scaffold(
      appBar: AppBar(  
        title: Text(_title),
        actions: actions.isEmpty ? null : actions,
      ),
      body:
        SizedBox(
          // fill out the entire width of the (small screen)
          width: double.infinity,
          child: _doBuildChildrenWithOrWithoutSizer( context ),
        ) 
    );
  }
}


/// Lays out the title bar of a bottom sheet: buttons on the left and on the
/// right, the title centred if possible, otherwise in the space between them,
/// shortened with an ellipsis if it doesn't fit.
class _SheetTitleLayout extends MultiChildLayoutDelegate
{
  static const left = 'left';
  static const right = 'right';
  static const title = 'title';

  @override
  void performLayout( Size size )
  {
    final loose = BoxConstraints.loose( size );
    final l = layoutChild( left, loose );
    final r = layoutChild( right, loose );
    positionChild( left, Offset( 0, (size.height - l.height) / 2 ) );
    positionChild( right, Offset( size.width - r.width, (size.height - r.height) / 2 ) );

    const gap = 4.0;
    final side = max( l.width, r.width ) + gap;
    final free = max( 0.0, size.width - l.width - r.width - 2 * gap );
    final t = layoutChild( title, BoxConstraints( maxWidth: free, maxHeight: size.height ) );
    double x = (size.width - t.width) / 2;
    if (x < side) {
      // not enough room to centre it: put it between the buttons
      x = l.width + gap + (free - t.width) / 2;
    }
    positionChild( title, Offset( x, (size.height - t.height) / 2 ) );
  }

  @override
  bool shouldRelayout( _SheetTitleLayout oldDelegate ) => false;
}
