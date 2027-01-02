part of '../../wx_dart.dart';

// ------------------------- wxAboutBox ----------------------

/// Shows the about dialog of the application
///
/// wxDart Native shows the dialog that is usual on the system. On macOS
/// it has the icon of the application and its name, version, copyright,
/// description and developers; if [info] has a licence or a web site, which
/// it cannot show, wxWidgets uses a dialog of its own, as in wxWidgets.
///
/// wxDart Web and wxDart Flutter show [wxGenericAboutBox].
///
/// On macOS the item with [wxID_ABOUT], in any menu of the menu bar, is moved
/// to the menu of the application:
///
/// ```dart
/// helpMenu.appendItem( wxID_ABOUT, 'About My App' );
/// bindMenuEvent( (_) => wxAboutBox( info, this ), wxID_ABOUT );
/// ```
void wxAboutBox( WxAboutDialogInfo info, [ WxWindow? parent ] ) => wxGenericAboutBox( info, parent );
