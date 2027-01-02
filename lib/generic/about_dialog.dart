// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2027-01-02
// Copyright:   (c) 2027 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- wxAboutDialogInfo ----------------------

/// What the about dialog of an application shows, see [wxAboutBox]
///
/// This class is implemented in pure Dart on all platforms.
///
/// ```dart
/// final info = WxAboutDialogInfo();
/// info.setName( 'My App' );
/// info.setVersion( '1.2' );
/// info.setDescription( 'Does something useful.' );
/// info.setCopyright( '(C) 2027 Me' );
/// wxAboutBox( info, this );
/// ```
///
/// | Set | Get | Shows |
/// | --- | --- | --- |
/// | [setName] | [getName] | the name of the application |
/// | [setVersion] | [getVersion] | its version |
/// | [setDescription] | [getDescription] | a short text about it |
/// | [setCopyright] | [getCopyright] | the copyright |
/// | [setLicence] | [getLicence] | the licence |
/// | [setWebSite] | [getWebSiteURL] | a link |
/// | [addDeveloper] | [getDevelopers] | who has written it |
class WxAboutDialogInfo {
  String _name = '';
  String _version = '';
  String _description = '';
  String _copyright = '';
  String _licence = '';
  String _url = '';
  String _urlDescription = '';
  List<String> _developers = <String>[];

  /// Sets the name of the application. Without it the dialog shows
  /// [WxApp.getAppDisplayName].
  void setName( String name ) {
    _name = name;
  }

  /// Returns the name of the application
  String getName() => _name.isEmpty ? wxTheApp.getAppDisplayName() : _name;

  /// Sets the version, e.g. "1.2". On macOS the native dialog shows the
  /// version of the application bundle if there is none.
  void setVersion( String version ) {
    _version = version;
  }

  /// Returns the version
  String getVersion() => _version;

  /// Sets a short text about the application, which may have several lines
  void setDescription( String description ) {
    _description = description;
  }

  /// Returns the text about the application
  String getDescription() => _description;

  /// Sets the copyright; "(C)" in it is shown as "©"
  void setCopyright( String copyright ) {
    _copyright = copyright;
  }

  /// Returns the copyright
  String getCopyright() => _copyright;

  /// Sets the text of the licence. The native dialog of macOS cannot show
  /// it, see [wxAboutBox].
  void setLicence( String licence ) {
    _licence = licence;
  }

  /// Returns the text of the licence
  String getLicence() => _licence;

  /// Sets the web site, shown as a link with the text [description]. The
  /// native dialog of macOS cannot show it, see [wxAboutBox].
  void setWebSite( String url, { String description = '' } ) {
    _url = url;
    _urlDescription = description;
  }

  /// Returns the address of the web site
  String getWebSiteURL() => _url;

  /// Returns the text of the link, the address if there is none
  String getWebSiteDescription() => _urlDescription.isEmpty ? _url : _urlDescription;

  /// Adds someone who has written the application
  void addDeveloper( String developer ) {
    _developers.add( developer );
  }

  /// Sets all who have written the application
  void setDevelopers( List<String> developers ) {
    _developers = List<String>.of( developers );
  }

  /// Returns those who have written the application
  List<String> getDevelopers() => List<String>.unmodifiable( _developers );
}

// ------------------------- wxGenericAboutBox ----------------------

/// Shows a dialog about the application made of the controls of wxDart, also
/// where [wxAboutBox] shows a native one
void wxGenericAboutBox( WxAboutDialogInfo info, [ WxWindow? parent ] ) {
  _WxGenericAboutDialog( info, parent ).showModal( (_, _) {} );
}

class _WxGenericAboutDialog extends WxDialog {
  _WxGenericAboutDialog( WxAboutDialogInfo info, WxWindow? parent )
    : super( parent, -1, 'About ${info.getName()}' )
  {
    final sizer = WxBoxSizer( wxVERTICAL );
    void addText( String text, { bool large = false } ) {
      if (text.isEmpty) return;
      final label = WxStaticText( this, -1, text, style: wxALIGN_CENTRE_HORIZONTAL );
      if (large) {
        final font = label.getFont();
        label.setFont( WxFont( font.getPointSize() * 1.5, weight: wxFONTWEIGHT_BOLD ) );
      }
      label.wrap( 320 );
      sizer.add( label, flag: wxALIGN_CENTER_HORIZONTAL | wxLEFT | wxRIGHT | wxTOP, border: 12 );
    }

    addText( info.getName(), large: true );
    if (info.getVersion().isNotEmpty) addText( 'Version ${info.getVersion()}' );
    addText( info.getCopyright().replaceAll( RegExp( r'\(c\)', caseSensitive: false ), '©' ) );
    addText( info.getDescription() );
    if (info.getDevelopers().isNotEmpty) addText( 'Developed by ${info.getDevelopers().join( ', ' )}' );
    if (info.getWebSiteURL().isNotEmpty) {
      sizer.add( WxHyperlinkCtrl( this, -1, info.getWebSiteDescription(), info.getWebSiteURL() ),
        flag: wxALIGN_CENTER_HORIZONTAL | wxLEFT | wxRIGHT | wxTOP, border: 12 );
    }
    addText( info.getLicence() );
    sizer.addSizer( createStdDialogButtonSizer( wxOK ), flag: wxEXPAND | wxALL, border: 12 );
    setSizerAndFit( sizer );
    centreOnParent();
  }
}
