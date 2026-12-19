part of '../../wx_dart.dart';

// ------------------------- WxUILocale ----------------------

// wxLocaleCategory
const int wxLOCALE_CAT_NUMBER = 0;
const int wxLOCALE_CAT_DATE = 1;
const int wxLOCALE_CAT_MONEY = 2;
const int wxLOCALE_CAT_DEFAULT = 3;

// wxLocaleInfo
const int wxLOCALE_THOUSANDS_SEP = 0;
const int wxLOCALE_DECIMAL_POINT = 1;
const int wxLOCALE_SHORT_DATE_FMT = 2;
const int wxLOCALE_LONG_DATE_FMT = 3;
const int wxLOCALE_DATE_TIME_FMT = 4;
const int wxLOCALE_TIME_FMT = 5;

// wxLocaleName
const int wxLOCALE_NAME_LOCALE = 0;
const int wxLOCALE_NAME_LANGUAGE = 1;
const int wxLOCALE_NAME_COUNTRY = 2;

// wxLocaleForm
const int wxLOCALE_FORM_NATIVE = 0;
const int wxLOCALE_FORM_ENGLISH = 1;

// wxLocaleTagType
const int wxLOCALE_TAGTYPE_DEFAULT = 0;
const int wxLOCALE_TAGTYPE_SYSTEM = 1;
const int wxLOCALE_TAGTYPE_BCP47 = 2;
const int wxLOCALE_TAGTYPE_MACOS = 3;
const int wxLOCALE_TAGTYPE_POSIX = 4;
const int wxLOCALE_TAGTYPE_WINDOWS = 5;

// wxMeasurementSystem
const int wxMEASUREMENT_UNKNOWN = 0;
const int wxMEASUREMENT_METRIC = 1;
const int wxMEASUREMENT_NON_METRIC = 2;

// wxLayoutDirection
const int wxLayout_Default = 0;
const int wxLayout_LeftToRight = 1;
const int wxLayout_RightToLeft = 2;

// flags of compareStrings
const int wxCompare_CaseSensitive = 0;
const int wxCompare_CaseInsensitive = 1;

WxUILocale? _theUILocale;

/// Returns the locale used for formatting numbers (and later dates) in
/// the user interface, as `wxUILocale::GetCurrent()` in wxWidgets.
///
/// Until [WxUILocale.useDefault] is called, this is the "C" locale (a
/// point as decimal separator, as in wxWidgets).
WxUILocale wxGetUILocale() {
  _theUILocale ??= WxUILocale._();
  return _theUILocale!;
}

/// The locale of the user interface: the decimal separator and other
/// conventions for showing numbers, as `wxUILocale` in wxWidgets. It is
/// separate from the language of translations.
///
/// There is one object, returned by [wxGetUILocale]. The static methods
/// of `wxUILocale` in C++ are methods of this object.
///
/// ```dart
/// class MyApp extends WxApp {
///   @override
///   bool onInit() {
///     wxGetUILocale().useDefault();   // "2,50" on a German system
///     ...
///   }
/// }
///
/// final sep = wxGetUILocale().getInfo( wxLOCALE_DECIMAL_POINT );
/// ```
///
/// Controls such as [WxSpinCtrlDouble] show numbers with the decimal
/// separator of this locale. Call [useDefault] before creating them, as in
/// wxWidgets (in `onInit`).
///
/// In wxDart Web the locale of the system is the language of the browser
/// (separators from `Intl.NumberFormat`); in wxDart Flutter it is the
/// locale reported by Flutter, the separators come from a table of
/// common languages (custom separators set in the system settings are not
/// seen). In wxDart Native everything comes from wxWidgets.
///
/// # Selecting the locale
/// * [useDefault]
/// * [useLocaleName]
/// * [isSet]
/// * [getSystemLocaleTag]
///
/// # Information
/// * [getName]
/// * [getLocaleTag]
/// * [getInfo]
/// * [getLocalizedName]
/// * [usesMetricSystem]
/// * [getLayoutDirection]
/// * [compareStrings]
///
/// | Constants of getInfo() | Meaning |
/// | ----------------- | ----------------- |
/// | wxLOCALE_DECIMAL_POINT | decimal separator, e.g. "," |
/// | wxLOCALE_THOUSANDS_SEP | thousands separator, e.g. "." (empty in the "C" locale) |
/// | wxLOCALE_SHORT_DATE_FMT, wxLOCALE_LONG_DATE_FMT, wxLOCALE_DATE_TIME_FMT, wxLOCALE_TIME_FMT | not yet in wxDart Web and Flutter (empty) |
///
/// | Constants of usesMetricSystem() | Value |
/// | ----------------- | ----------------- |
/// | wxMEASUREMENT_UNKNOWN | 0 |
/// | wxMEASUREMENT_METRIC | 1 |
/// | wxMEASUREMENT_NON_METRIC | 2 |
class WxUILocale {
  WxUILocale._();

  // the BCP 47 tag, e.g. "de-DE"; empty for the "C" locale
  String _tag = '';
  bool _isSet = false;
  String _decimal = '.';
  String _thousands = '';

  /// Uses the locale of the system for the user interface. Returns true
  /// if it could be set.
  bool useDefault() {
    return _use( _systemLocaleTag() );
  }

  /// Uses the locale [localeName], a tag such as "de-DE" or "de_DE".
  /// Returns false if it is not valid.
  bool useLocaleName( String localeName ) {
    return _use( localeName );
  }

  bool _use( String name ) {
    final tag = name.trim().replaceAll( '_', '-' ).split( '.' ).first;
    if (!RegExp( r'^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})*$' ).hasMatch( tag )) return false;
    final (decimal, thousands) = _localeSeparators( tag );
    _tag = tag;
    _decimal = decimal;
    _thousands = thousands;
    _isSet = true;
    _uiLocaleChanged();
    return true;
  }

  /// Returns true if [useDefault] or [useLocaleName] was called
  bool isSet() => _isSet;

  /// Returns true: all locales are supported
  bool isSupported() => true;

  /// Returns true if this is the "C" locale (before [useDefault])
  bool isDefault() => !_isSet;

  /// Returns the tag of the locale of the system, see [getLocaleTag]
  String getSystemLocaleTag( { int tagType = wxLOCALE_TAGTYPE_DEFAULT } ) {
    return _formatTag( _systemLocaleTag().replaceAll( '_', '-' ), tagType );
  }

  /// Returns the name of the locale, e.g. "de_DE", or "C" before
  /// [useDefault]
  String getName() => _tag.isEmpty ? 'C' : _tag.replaceAll( '-', '_' );

  /// Returns the tag of the locale: "de-DE" (BCP 47, also the default)
  /// or "de_DE" (wxLOCALE_TAGTYPE_POSIX, wxLOCALE_TAGTYPE_MACOS)
  String getLocaleTag( { int tagType = wxLOCALE_TAGTYPE_DEFAULT } ) {
    return _tag.isEmpty ? 'C' : _formatTag( _tag, tagType );
  }

  String _formatTag( String tag, int tagType ) {
    if (tagType == wxLOCALE_TAGTYPE_POSIX || tagType == wxLOCALE_TAGTYPE_MACOS) {
      return tag.replaceAll( '-', '_' );
    }
    return tag;
  }

  /// Returns information about the locale, see the table above
  String getInfo( int index, { int cat = wxLOCALE_CAT_DEFAULT } ) {
    switch (index) {
      case wxLOCALE_DECIMAL_POINT: return _decimal;
      case wxLOCALE_THOUSANDS_SEP: return _thousands;
      default: return '';   // date and time formats: not yet
    }
  }

  /// Returns the name of the locale, its language or its country. In
  /// wxDart Web and Flutter these are the codes of the tag (e.g. "de",
  /// "DE"), not yet names.
  String getLocalizedName( int name, int form ) {
    final parts = _tag.split( '-' );
    switch (name) {
      case wxLOCALE_NAME_LANGUAGE: return parts.first;
      case wxLOCALE_NAME_COUNTRY: return _region() ?? '';
      default: return getLocaleTag();
    }
  }

  // the region of the tag, e.g. "DE", if there is one
  String? _region() {
    for (final part in _tag.split( '-' ).skip( 1 )) {
      if (RegExp( r'^([A-Za-z]{2}|\d{3})$' ).hasMatch( part )) return part.toUpperCase();
    }
    return null;
  }

  /// Returns whether the locale uses the metric system: everywhere except
  /// in the United States, Liberia and Myanmar; unknown for the "C"
  /// locale and tags without a region
  int usesMetricSystem() {
    final region = _region();
    if (region == null) return wxMEASUREMENT_UNKNOWN;
    return const { 'US', 'LR', 'MM' }.contains( region ) ? wxMEASUREMENT_NON_METRIC : wxMEASUREMENT_METRIC;
  }

  /// Returns the direction of the text: right to left for Arabic, Hebrew,
  /// Persian and Urdu
  int getLayoutDirection() {
    if (_tag.isEmpty) return wxLayout_Default;
    final language = _tag.split( '-' ).first.toLowerCase();
    return const { 'ar', 'he', 'fa', 'ur', 'yi' }.contains( language ) ? wxLayout_RightToLeft : wxLayout_LeftToRight;
  }

  /// Compares two strings: negative, 0 or positive. In wxDart Web and
  /// Flutter by the code points of the characters (not yet the order of
  /// the locale); [flags] may be wxCompare_CaseInsensitive.
  int compareStrings( String lhs, String rhs, { int flags = wxCompare_CaseSensitive } ) {
    if ((flags & wxCompare_CaseInsensitive) != 0) {
      return lhs.toLowerCase().compareTo( rhs.toLowerCase() );
    }
    return lhs.compareTo( rhs );
  }

  // ---- used by the controls ----

  // formats [value] with [digits] decimals and the decimal separator of
  // the locale (no thousands separator, as wxSpinCtrlDouble)
  String _formatDouble( double value, int digits ) {
    final text = value.toStringAsFixed( digits );
    return _decimal == '.' ? text : text.replaceFirst( '.', _decimal );
  }

  // reads a number written with the decimal separator of the locale or
  // with a point
  double? _parseDouble( String text ) {
    var t = text.trim();
    if (_decimal != '.') t = t.replaceFirst( _decimal, '.' );
    return double.tryParse( t );
  }
}

// Decimal and thousands separator of the common languages, for wxDart
// Flutter (wxDart Web asks the browser). Languages not listed use a point
// and a comma, as English.
(String, String) _tableSeparators( String tag ) {
  final parts = tag.split( '-' );
  final language = parts.first.toLowerCase();
  final region = parts.length > 1 ? parts.last.toUpperCase() : '';
  const nbsp = '\u00A0';
  // Switzerland and Liechtenstein: point and apostrophe, also in German
  if (region == 'CH' || region == 'LI') return ('.', '\u2019');
  switch (language) {
    case 'de': case 'nl': case 'it': case 'es': case 'id': case 'tr': case 'da': case 'el':
    case 'ro': case 'hr': case 'sl': case 'sr': case 'vi': case 'ca': case 'is':
      // Mexico and the US use the Spanish point
      if (language == 'es' && (region == 'MX' || region == 'US')) return ('.', ',');
      return (',', '.');
    case 'pt':
      return (',', region == 'BR' ? '.' : nbsp);
    case 'fr': case 'ru': case 'uk': case 'pl': case 'cs': case 'sk': case 'hu': case 'bg':
    case 'sv': case 'fi': case 'nb': case 'nn': case 'no': case 'et': case 'lv': case 'lt': case 'be':
      return (',', nbsp);
    default:
      return ('.', ',');
  }
}
