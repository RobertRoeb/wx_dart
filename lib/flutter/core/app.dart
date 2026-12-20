// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- constants ----------------------

const int wxNO_IMAGE = -1;
const int wxNOT_FOUND = -1;

// ----------- appearance (light/dark mode) ------------

const int wxAPPEARANCE_SYSTEM = 0;
const int wxAPPEARANCE_LIGHT = 1;
const int wxAPPEARANCE_DARK = 2;

const int wxAPPEARANCE_RESULT_FAILURE = 0;
const int wxAPPEARANCE_RESULT_OK = 1;
const int wxAPPEARANCE_RESULT_CANNOT_CHANGE = 2;

// ----------- global access to BuildContext --------------

final _navigatorKey = GlobalKey<NavigatorState>();
final _scaffoldKey = GlobalKey<ScaffoldState>();

WxPoint _globalMousePosition = WxPoint.zero;

// ------------------------- wxApp ----------------------

  void _updateThemeData()
  {
    if (wxTheApp.isTouch())
    {
      _darkTheme = ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: wxTheApp._getSeedColor(),
            brightness: Brightness.dark,
          )
        );
      _lightTheme = ThemeData(
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: wxTheApp._getSeedColor(),
          )
        );        
    }
    else
    {
      _darkTheme = ThemeData(
          brightness: Brightness.dark,
          textTheme: TextTheme(
            bodyLarge: TextStyle(fontSize: 14.0),
            bodyMedium: TextStyle(fontSize: 13.0)
          ),
          inputDecorationTheme: InputDecorationTheme( 
            filled: true,
            isDense: true,
            // desktop: 2 instead of 12 pixels left and right of the text
            contentPadding: EdgeInsets.symmetric( horizontal: 2, vertical: 8 ),
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: wxTheApp._getSeedColor(),
            brightness: Brightness.dark,
          )
        );
      _lightTheme = ThemeData(
          brightness: Brightness.light,
          iconButtonTheme: IconButtonThemeData(
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
            )
          ),
          textButtonTheme: TextButtonThemeData(
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
            )
          ),
          inputDecorationTheme: InputDecorationTheme( 
            isDense: true,
            filled: true,
            border: UnderlineInputBorder(),
            // desktop: 2 instead of 12 pixels left and right of the text
            contentPadding: EdgeInsets.symmetric( horizontal: 2, vertical: 8 ),
          ),
          textTheme: TextTheme(
            bodyLarge: TextStyle(fontSize: 14.0),
            bodyMedium: TextStyle(fontSize: 13.0)
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: wxTheApp._getSeedColor(),
          ) );       
    }
  }

/// @nodoc

WxDartAppWidgetState? _theWxDartAppState;

ThemeData? _lightTheme;
ThemeData? _darkTheme;

/// @nodoc

class WxDartAppWidgetState extends State<WxDartAppWidget> 
  with TickerProviderStateMixin, WidgetsBindingObserver {
  WxDartAppWidgetState()
  {
    _theWxDartAppState = this;
  }

  final List <WxUIAnimation> _animationControllers = [];
  late final AppLifecycleListener _listener;
  double _screenWidth = 1280;
  double _screenHeight = 800;
  bool _idleScheduled = false;

  @override
  void initState()
  {
    super.initState();
    WidgetsBinding.instance.addObserver( this );

    _listener = AppLifecycleListener( onExitRequested: () async
    {
      if (theTLW != null) {
        if (theTLW!.isBeingDeleted()) {  // close event has been sent already
          return ui.AppExitResponse.exit;  
        }
        WxCloseEvent event = WxCloseEvent( wxGetCloseWindowEventType(), id: theTLW!.getId() );
        event.setCanVeto(true);
        if (theTLW!.processEvent(event)) {
          if (event.getVeto()) {
            return ui.AppExitResponse.cancel;
          }
        }
      }
      return ui.AppExitResponse.exit;
    }, onShow: () {
        final event = WxActivateEvent( wxGetActivateAppEventType(), active: true );
        event.setEventObject(wxTheApp);
        wxTheApp.processEvent(event);
    }, onResume: () {
        final event = WxActivateEvent( wxGetActivateAppEventType(), active: true );
        event.setEventObject(wxTheApp);
        wxTheApp.processEvent(event);
    }, onRestart: () {
        final event = WxActivateEvent( wxGetActivateAppEventType(), active: true ); // de-hibernate ?
        event.setEventObject(wxTheApp);
        wxTheApp.processEvent(event);
    }, onHide: () {
        final event = WxActivateEvent( wxGetActivateAppEventType(), active: false );
        event.setEventObject(wxTheApp);
        wxTheApp.processEvent(event);
    }, onInactive: () {
        final event = WxActivateEvent( wxGetHibernateEventType(), active: false );
        event.setEventObject(wxTheApp);
        wxTheApp.processEvent(event);
    }, onPause: () {
        final event = WxActivateEvent( wxGetActivateAppEventType(), active: false );
        event.setEventObject(wxTheApp);
        wxTheApp.processEvent(event);
    });
  }

  // the device pixel ratio for which the windows were last told
  double _devicePixelRatio = WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;

  // Also called when the device pixel ratio changes, e.g. when the window
  // is moved to a monitor with a different scaling. Then all windows get a
  // WxDPIChangedEvent, as from wxWidgets on macOS, GTK3 and Windows. Called
  // for every change of the window size as well, so it must stay cheap.
  @override
  void didChangeMetrics()
  {
    super.didChangeMetrics();
    final ratio = WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
    if (ratio == _devicePixelRatio) return;
    final oldRatio = _devicePixelRatio;
    _devicePixelRatio = ratio;
    for (final current in List<WxTopLevelWindow>.of(_topLevelWindows)) {
      current._sendDPIChangedEvent( oldRatio, ratio );
    }
  }

  @override
  void didChangePlatformBrightness()
  {
    super.didChangePlatformBrightness();
    wxTheApp._onSystemAppearanceChanged();
  }

  @override
  void dispose()
  {
    WidgetsBinding.instance.removeObserver( this );
    _listener.dispose();
    for (final animation in _animationControllers) {
      animation.dispose();
    }
    super.dispose();
  }

  void _doSetState()
  {
    setState(() {
      // update it!
    });
  }

  void _wakeUpIdle() async
  {
      if (!_idleScheduled) {
        _idleScheduled = true;
        await Future.delayed( const Duration( milliseconds: 0 ));
        WidgetsBinding.instance.addPostFrameCallback((_) {
          for (final tlw in _topLevelWindows) {
            tlw._callRecursiveOnInternalIdle( tlw );
          }
          _idleScheduled = false;
        });        
      }
  }

  @override
  Widget build(BuildContext context)
  {
    _screenWidth = MediaQuery.sizeOf(context).width;
    _screenHeight = MediaQuery.sizeOf(context).height;

    if (!_idleScheduled) {
      _wakeUpIdle();
    }

    if (theTLW == null) {
      return Text( "There is no WxFrame for WxApp to show!" );
    }
    
    _updateThemeData();

    final Map<ShortcutActivator, Intent>  shortcuts = {};
    WxMenuBar ?menuBar = theTLW!.getMenuBar();
    if (menuBar != null) { 
      menuBar._addShortcuts( shortcuts );
    }

    return MouseRegion(
      onHover: (event) {
        _globalMousePosition = WxPoint( event.position.dx.floor(), event.position.dy.floor() );
      },
      child:
      MaterialApp(
        title: wxTheApp.getAppDisplayName(),
        color: wxTheApp._getSeedColor(),
        themeMode: wxTheApp.isDark() ? ThemeMode.dark : ThemeMode.light,
        darkTheme: _darkTheme,
        theme: _lightTheme,      
        home: Shortcuts(
          shortcuts: shortcuts,
          child:  theTLW!._build( context ),
        ),
        navigatorKey: _navigatorKey
    ) );
  }
}

/// @nodoc

class WxDartAppWidget extends StatefulWidget {
  const WxDartAppWidget({super.key});

  @override
  State<WxDartAppWidget> createState() => WxDartAppWidgetState();
}

/// Global reference to the single instance of your WxApp
late WxApp wxTheApp;
List <WxTopLevelWindow> _topLevelWindows = [];

/// Represents the application itself. Keeps track of the top window
/// and adds support setting dark/light mode appearance and theme colours.
/// 
/// [isTouch] returns true if the app is running on a touch device and 
/// adapts the interface accordingly. This is also true if the app is
/// running in a browser on a smart phone or tablet (mobile web).
/// 
/// You can override this function to change the detection or to always
/// test you app in touch mode. Adaptation to touch interfaces are currently
/// only implemented in wxDart Flutter.
/// 
/// # Global objects 
/// | Object | value |
/// | -------- | -------- |
/// |  [wxTheApp]  |  Reference to the single instance of your app | 
/// 
/// Main interface:
/// * [onInit] can be overridden
/// * [onExit] can be overridden
/// * [run]
/// * [isTouch] can be overridden
/// * [getTextScale]
/// * [setAppearance]
/// * [isDark]
/// 
/// Main toplevel window
/// * [getTopWindow]
/// * [setTopWindow]
/// 
/// App name
/// * [setAppName]
/// * [getAppName]
/// 
/// Theme colours
/// * [setAccentColour]
/// * [getAccentColour]
/// * [getPrimaryAccentColour]
/// * [getSecondaryAccentColour]
/// * [getColourOnAccent]
/// 
/// # Events emitted
/// [Idle](/wxdart/wxGetIdleEventType.html) event gets sent when the app is idle |
/// | ----------------- |
/// | void bindIdleEvent( OnIdleEventFunc ) |
/// | void unbindIdleEvent() |
/// [ActivateApp](/wxdart/wxGetActivateAppEventType.html) event gets sent when the app gets activated or deactivated |
/// | ----------------- |
/// | void bindActivateAppEvent( OnActivateEventFunc ) |
/// | void unbindActivateAppEvent() |
/// [Hibernate](/wxdart/wxGetHibernateEventType.html) event gets sent when the app gets hibernated |
/// | ----------------- |
/// | void bindHibernateEvent( OnActivateEventFunc ) |
/// | void unbindHibernateEvent() |
/// [QueryEndSession](/wxdart/wxGetQueryEndSessionEventType.html) event gets sent when the system wants to end the session (not yet sent in wxDart Flutter) |
/// | ----------------- |
/// | void bindQueryEndSessionEvent( OnCloseEventFunc ) |
/// | void unbindQueryEndSessionEvent() |
/// [EndSession](/wxdart/wxGetEndSessionEventType.html) event gets sent when session ends (not yet sent in wxDart Flutter) |
/// | ----------------- |
/// | void bindEndSessionEvent( OnCloseEventFunc ) |
/// | void unbindEndSessionEvent() |
/// 
/// An app needs to override [onInit] and create the main window there.
/// 
/// Example usage:
/// ```dart
///class MyFrame extends WxFrame {
///  MyFrame( WxWindow ?parent ) 
///  : super( parent, -1, "MyFrame demo", size: WxSize( 800, 600 ) )
///  {
///    final menubar = WxMenuBar();
///    final filemenu = WxMenu();
///    filemenu.appendItem( wxID_EXIT, "Quit\tCtrl-Q", help: "Run baby, run!" );
///    menubar.append(filemenu, "&File");
///    setMenuBar(menubar);
///
///    bindMenuEvent( (_) => close(false), wxID_EXIT );
///    bindCloseWindowEvent( (_) => destroy() );
///  }
///}
///
/// class MyApp extends WxApp {
///   MyApp();
/// 
///   @override
///   bool onInit() {
///       MyFrame myFrame = MyFrame(null);
///       myFrame.show();
///     return true;
///   }
/// }
/// 
/// void main()
/// {
///   final myApp = MyApp();
///   myApp.run();
///   myApp.dispose();
/// }
/// ```

class WxApp extends WxEvtHandler
{
  WxApp()
  {
    // init engine
    WidgetsFlutterBinding.ensureInitialized();
    _wxInstallCharHook();

    _isTouch = ((defaultTargetPlatform == TargetPlatform.iOS) || 
                (defaultTargetPlatform == TargetPlatform.android));
    if (!wxIsWeb()) 
    {
      // init standard paths
      getApplicationDocumentsDirectory().then( (value) {
        WxStandardPaths._documentsDir = value.path;
      } );
      getApplicationSupportDirectory().then( (value) {
        WxStandardPaths._configDir = value.path;
      } );
      getTemporaryDirectory().then( (value) {
        WxStandardPaths._temporaryDir = value.path;
      } );

      var uri = Platform.script;
      var path = uri.toFilePath();
      if (path.isNotEmpty) {
        int pos = path.lastIndexOf( wxIsMSW() ? "\\" : "/" );
        if (pos != -1) {
          String filename = path.substring(pos+1);
          int posEnding = filename.lastIndexOf("." );
          if (posEnding != -1) {
            filename = filename.substring(0,posEnding);
          }
          _appName = filename;
          filename = filename.replaceAll("_", " ");
          _appDisplayName = filename;
        }
      }
    }
    wxTheApp = this;
    setAccentColour( WxColour(138, 184, 221) );  // standard light blue
    onInit();
  }

  /// Actually runs the app.
  void run()
  {
    if (theTLW != null) {
      _appWidget = WxDartAppWidget();
      runWidget(
        MultiViewApp(
          viewBuilder: (BuildContext context) => _appWidget!,
        ),
      );
    
/*
   //  it's all in, behind a flutter config --enable-windowing feature flag:
      runWidget(MultiWindowApp(initialWindows: [
        (BuildContext context) => createRegular(
            context: context,
            size: const Size(640, 480),
            builder: (BuildContext context) {
              _appWidget = WxDartAppWidget();
              return const _appWidget;
            })
      ]));
*/
    }
  }

  /// static function returning the main toplevel window
  static WxWindow? getMainTopWindow() {
    return theTLW;
  }

  /// Returns the main toplevel window
  WxWindow? getTopWindow() {
    return theTLW;
  }

  /// Sets the main toplevel window
  void setTopWindow( WxWindow window ) {
    if (window is WxFrame) {
      theTLW = window;
    }
  }

  String getApearanceName( ) {
    return "Flutter";
  }

  /// Returns true if currently running in dark mode
  bool isDark( ) {
    return _isDark;
  }

  /// Returns true if currently running on a touch device. 
  /// Override this to define your own criteria when an
  /// adaptive app should be in touch mode.
  bool isTouch() 
  {
    if (_theWxDartAppState != null) {
      if (_theWxDartAppState!._screenWidth < 700) {
        return true;
      }
    }
    return _isTouch;
  }

  bool isUsingDarkBackground( ) {
    return isDark();
  }

  /// Returns the factor by which controls enlarge their text: their labels
  /// and the text in them are this much larger than the size of their
  /// font. Text drawn with [WxDC] and [WxGraphicsContext] keeps the size
  /// of the font; a control that draws its own labels multiplies the font
  /// size by this factor.
  ///
  /// In wxDart Flutter the text size of the system (the text scaler of
  /// Flutter, set in the accessibility settings of iOS and Android; 1 on
  /// most desktops), taken at 14 pt where the system scales text
  /// nonlinearly. In wxDart Web 15/13 on devices operated with fingers,
  /// else 1; in wxDart Native 1.
  ///
  /// ```dart
  /// dc.setFont( getFont().scaled( wxTheApp.getTextScale() ) );
  /// ```
  double getTextScale() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return 1.0;
    return MediaQueryData.fromView( views.first ).textScaler.scale( 14 ) / 14;
  }

  /// Returns true if the Command key takes the role of the Ctrl key, as
  /// on Apple platforms: shortcuts are then Command+key ([WxKeyEvent.cmdDown]
  /// tests it) and should be shown as such, e.g. "⌘B" instead of "Ctrl+B".
  ///
  /// In wxDart Web the platform of the browser decides (a browser on a Mac,
  /// an iPhone or an iPad), unlike [wxIsMac], which is false in a browser.
  /// In wxDart Flutter true on macOS and iOS, also in a browser there; in
  /// wxDart Native on macOS and iOS. Not part of wxWidgets.
  ///
  /// ```dart
  /// final String label = wxTheApp.usesCommandKey() ? '⌘B' : 'Ctrl+B';
  /// ```
  bool usesCommandKey() {
    return _wxCommandKeyIsMeta();
  }

  /// Switch to dark mode, if [mode] is wxAPPEARANCE_DARK and to 
  /// light mode otherwise. Switching at runtime is not supported
  /// under Windows in wxDart Native (but it is when using the 
  /// Flutter backend anywhere, including Windows).
  ///
  /// With wxAPPEARANCE_SYSTEM the app follows the setting of the system,
  /// also when it changes later (a [WxSysColourChangedEvent] is then sent
  /// to all windows).
  int setAppearance( int mode ) {
    _appearance = mode;
    if (mode == wxAPPEARANCE_SYSTEM) {
      _isDark = _systemIsDark();
    } else {
      _isDark = (mode == wxAPPEARANCE_DARK);
    }
    _setState();
    _updateTheme();
    return wxAPPEARANCE_RESULT_OK;
  }

  static bool _systemIsDark() =>
    WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;

  // The system switched between light and dark (from WxDartAppWidgetState)
  void _onSystemAppearanceChanged() {
    if (_appearance != wxAPPEARANCE_SYSTEM) return;
    final dark = _systemIsDark();
    if (dark == _isDark) return;
    _isDark = dark;
    _setState();
    _updateTheme();
  }

  /// Sets the application name
  void setAppName( String name ) {
    _appName = name;
  } 

  /// Returns the name of the application
  /// 
  /// If SetAppName() had been called, returns the string
  /// passed to it. Otherwise returns the program name.

  String getAppName() {
    return _appName;
  }

  /// Sets the user-visible application name
  /// 
  /// See [getAppDisplayName]
  void setAppDisplayName( String name ) {
    _appDisplayName = name;
  } 

  /// Returns the user-readable application name. 
  /// 
  /// The difference between this string and the one returned by
  /// [getAppName] is that this one is meant to be shown to the
  /// user and so should be used for the window titles, page headers
  /// and so on while the other one should be only used internally,
  /// e.g. for the file names or configuration file keys.
  String getAppDisplayName() {
    return _appDisplayName;
  }


  WxDartAppWidget? _appWidget;

  /// wxDart Flutter only: return the App Widget
  Widget? getFlutterWidget() {
    return _appWidget;
  }

  bool _isDark = false;
  // As set with setAppearance(); light until then (as before)
  int _appearance = wxAPPEARANCE_LIGHT;
  bool _isTouch = false;
  late WxColour _primaryAccent;
  late WxColour _secondaryAccent;
  late Color _seedColour;
  String _appName = "wxdart_app";
  String _appDisplayName = "wxDart";

  // Sets the main accents colour of the app for wxDart Flutter.
  // Typically used directly in selected areas and icons. Many
  // other colours including the backgrounds are derived from
  // this colour. 
  void setAccentColour( WxColour accent )
  {
    _primaryAccent = accent;
    _secondaryAccent = accent.changeLightness(60);
    _seedColour = Color.fromARGB( _primaryAccent.alpha, _primaryAccent.red, _primaryAccent.green, _primaryAccent.blue );
    _setState();
    _updateTheme();
  }

  void _updateTheme()
  {
    _updateThemeData();
    WxRendererNative._updateTheme();
    for (final current in _topLevelWindows) 
    {
      current._sendSysColourChangedEvent();
    }

    if (theTLW == null) return;
    _recursiveUpdateTheme( theTLW! );
  }

  void _recursiveUpdateTheme( WxWindow current )
  {
    current._updateTheme();
    for (final child in current._getChildren()) {
      _recursiveUpdateTheme( child );
    }
  }

  void _setState()
  {
    if (_appWidget != null) {
        if (_theWxDartAppState != null) {
          _theWxDartAppState!._doSetState();
        }
    }
  }

  /// Returns black or white, whichever is more readable on [background]
  /// (by default the accent colour returned by [getAccentColour]).
  ///
  /// See [WxColour.getContrastingColour]
  WxColour getColourOnAccent([WxColour? background]) {
    return (background ?? getAccentColour()).getContrastingColour();
  }

  /// Returns the accent colour set by [setAccentColour] ignoring whether or
  /// not the app is in dark or light mode
  /// 
  /// See [getPrimaryAccentColour] and [getSecondaryAccentColour]
  /// 
  /// Only available in Dart Flutter
  WxColour getAccentColour() {
    return _primaryAccent;
  }

  /// Returns the unchanged accent colour in light mode and a darkened tone
  /// of it in dark mode
  /// 
  /// See  [getSecondaryAccentColour]
  /// 
  /// Only available in Dart Flutter
  WxColour getPrimaryAccentColour() {
    return (_isDark) ? _secondaryAccent : _primaryAccent;
  }

  /// Returns a darkened tone of the accent colour in light mode and the unchanged accent
  /// colour in dark mode
  /// 
  /// See  [getPrimaryAccentColour]
  /// 
  /// Only available in Dart Flutter
  WxColour getSecondaryAccentColour() {
    return (!_isDark) ? _secondaryAccent : _primaryAccent;
  }

  Color _getSeedColor() {
    return _seedColour;
  }

  /// Override this and create main window here
  bool onInit() {
    return true;
  }

  /// Override this to return exit code other than 0 indicating an error has occurred
  int onExit() {
    return 0;
  }

  @override
  void dispose() {
    onExit();
    super.dispose();
  }
}
