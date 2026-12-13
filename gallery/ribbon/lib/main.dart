// ---------------------------------------------------------------------------
// Test app for the WxRibbon.
//
// Page "Start":     Panel "Datei" (new, open, save)
//                   Panel "Bearbeiten" (undo, redo, cut,
//                                       copy, paste)
//                   Panel "Format" (bold, italic, underline as toggle tools,
//                                   font colour as dropdown tool)
//                   Panels "Text" (WxTextCtrl) and "Schrift" (WxComboBox), both with fixed size
//                   Panel "Shapes" (button bar as in the C++ sample: Circle, Cross,
//                                   Triangle (hybrid), Square, Polygon (dropdown))
// Page "View":      Panel "View" (light, dark)
//                   Panel "Actions" (3 Material icons: settings, delete, renew)
//                   Panel "Colours" (WxRibbonGallery with 12 colour swatches)
//                   Panel "Stil" (art provider: Flat or MSO)
// ---------------------------------------------------------------------------

import 'package:wx_dart/wx_dart.dart';

// Tool IDs
const int idNew = 1001;
const int idOpen = 1002;
const int idSave = 1003;
const int idUndo = 1010;
const int idRedo = 1011;
const int idCut = 1012;
const int idCopy = 1013;
const int idPaste = 1014;
const int idBold = 1020;
const int idItalic = 1021;
const int idUnderline = 1022;
const int idColour = 1023;
const int idCircle = 1040;
const int idCross = 1041;
const int idTriangle = 1042;
const int idSquare = 1043;
const int idPolygon = 1044;
const int idColourRed = 1050;
const int idColourGreen = 1051;
const int idColourBlue = 1052;
const int idPolyTriangle = 1053;
const int idPolyPentagon = 1054;
const int idPolyHexagon = 1055;
const int idStyleFlat = 1060;
const int idStyleMso = 1061;
const int idLight = 1030;
const int idDark = 1031;
const int idSettings = 1070;
const int idDelete = 1071;
const int idCycle = 1072;
const int idColourGallery = 1080;
const int idSwatchFirst = 1100;   // + index in _swatches

const int idBackstageNew = 1150;
const int idBackstageOpen = 1151;
const int idBackstageSave = 1152;
const int idBackstageExit = 1153;
const int idListNew = 1154;
const int idListRecent = 1155;

// Value for setAppearance(): wxAPPEARANCE_DARK switches to dark, any other
// value to light (see documentation of WxApp.setAppearance).
const int _appearanceLight = 0;

// Toolbar icons: drawn directly on the 24x24 grid, output in 24x24 DIP.
// Drawing and output have the same size (factor 1), so that the lines lie exactly on
// whole pixels and are not smoothed: lines with 1 px width
// lie on x.5, lines with 2 px width on whole numbers.
const int _toolIconSize = 24;

WxBitmapBundle _tool( String shapes ) => WxBitmapBundle.fromSVG(
    '<svg xmlns="http://www.w3.org/2000/svg" width="$_toolIconSize" height="$_toolIconSize" '
    'viewBox="0 0 $_toolIconSize $_toolIconSize">$shapes</svg>',
    WxSize( _toolIconSize, _toolIconSize ) );

// Small SVG icons, so that no assets are needed.
// Drawn on a 16x16 grid, output in [size] x [size] DIP.
WxBitmapBundle _icon( String shapes, {int size = _toolIconSize} ) => WxBitmapBundle.fromSVG(
    '<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" '
    'viewBox="0 0 16 16">$shapes</svg>',
    WxSize( size, size ) );

// Large icons (32x32) for the button bar.
WxBitmapBundle _bigIcon( String shapes, {int size = 32} ) => WxBitmapBundle.fromSVG(
    '<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" '
    'viewBox="0 0 32 32">$shapes</svg>',
    WxSize( size, size ) );

const String _blue = '#3b6ea5';
const String _dark = '#333333';

const String _svgNew =
    '<path d="M3 1h7l3 3v11H3z" fill="#ffffff" stroke="$_blue" stroke-width="1.2"/>'
    '<path d="M10 1v3h3" fill="none" stroke="$_blue" stroke-width="1.2"/>';

WxBitmapBundle _iconNew() => _tool(
    '<path d="M5.5 2.5h9l4 4v15h-13z" fill="#ffffff" stroke="$_blue"/>'
    '<path d="M14.5 2.5v4h4" fill="none" stroke="$_blue"/>' );

WxBitmapBundle _iconOpen() => _tool(
    '<path d="M2.5 6.5h7l2 2.5h10v11h-19z" fill="#f2c14e" stroke="#9a7416"/>' );

WxBitmapBundle _iconSave() => _tool(
    '<path d="M3.5 3.5h14l3 3v14h-17z" fill="#ffffff" stroke="$_blue"/>'
    '<path d="M7.5 3.5v6h8v-6M6.5 20.5v-7h11v7" fill="none" stroke="$_blue"/>' );

WxBitmapBundle _iconUndo() => _tool(
    '<path d="M7 5L3 9l4 4M3 9h10a5 5 0 0 1 0 10H9" fill="none" stroke="$_dark" stroke-width="2"/>' );

WxBitmapBundle _iconRedo() => _tool(
    '<path d="M17 5l4 4-4 4M21 9H11a5 5 0 0 0 0 10h4" fill="none" stroke="$_dark" stroke-width="2"/>' );

WxBitmapBundle _iconCut() => _tool(
    '<path d="M7 3l10 13M17 3L7 16" fill="none" stroke="$_dark" stroke-width="2"/>'
    '<circle cx="6" cy="19" r="2.5" fill="none" stroke="$_dark" stroke-width="2"/>'
    '<circle cx="18" cy="19" r="2.5" fill="none" stroke="$_dark" stroke-width="2"/>' );

const String _svgCopy =
    '<rect x="2" y="2" width="8" height="9" fill="#ffffff" stroke="$_blue" stroke-width="1.2"/>'
    '<rect x="6" y="5" width="8" height="9" fill="#ffffff" stroke="$_blue" stroke-width="1.2"/>';

WxBitmapBundle _iconCopy() => _tool(
    '<rect x="3.5" y="3.5" width="11" height="13" fill="#ffffff" stroke="$_blue"/>'
    '<rect x="9.5" y="7.5" width="11" height="13" fill="#ffffff" stroke="$_blue"/>' );

WxBitmapBundle _iconPaste() => _tool(
    '<rect x="4.5" y="4.5" width="15" height="17" fill="#f2c14e" stroke="#9a7416"/>'
    '<rect x="8.5" y="2.5" width="7" height="4" fill="#ffffff" stroke="#9a7416"/>' );

const String _svgBold =
    '<path d="M4 2h5a3 3 0 0 1 0 6H4zM4 8h6a3 3 0 0 1 0 6H4z" '
    'fill="none" stroke="$_dark" stroke-width="1.8"/>';

WxBitmapBundle _iconBold() => _tool(
    '<path d="M7 4h6a4 4 0 0 1 0 8H7zM7 12h7a4 4 0 0 1 0 8H7z" fill="none" stroke="$_dark" stroke-width="2"/>' );

WxBitmapBundle _iconItalic() => _tool(
    '<path d="M10 4h9M5 20h9M15 4L9 20" fill="none" stroke="$_dark" stroke-width="2"/>' );

WxBitmapBundle _iconUnderline() => _tool(
    '<path d="M6 3v8a6 6 0 0 0 12 0V3M4 21h16" fill="none" stroke="$_dark" stroke-width="2"/>' );

const String _svgLight =
    '<circle cx="8" cy="8" r="3" fill="#f2c14e" stroke="#9a7416" stroke-width="1.2"/>'
    '<path d="M8 1v2M8 13v2M1 8h2M13 8h2M3 3l1.4 1.4M11.6 11.6L13 13M3 13l1.4-1.4M11.6 4.4L13 3" '
    'stroke="#9a7416" stroke-width="1.2"/>';

WxBitmapBundle _iconLight() => _icon( _svgLight, size: 32 );

WxBitmapBundle _iconDark() => _icon(
    '<path d="M11 2a6 6 0 1 0 3 11A6 6 0 0 1 11 2z" fill="#44506b" stroke="#222a3a" stroke-width="1.2"/>', size: 32 );

// Material icons in the size of the light/dark icons (32x32)
WxBitmapBundle _iconSettings() => WxBitmapBundle.fromMaterialIcon( WxMaterialIcon.settings, WxSize( 32, 32 ) );
WxBitmapBundle _iconDelete() => WxBitmapBundle.fromMaterialIcon( WxMaterialIcon.delete, WxSize( 32, 32 ) );
WxBitmapBundle _iconCycle() => WxBitmapBundle.fromMaterialIcon( WxMaterialIcon.autorenew, WxSize( 32, 32 ) );

WxBitmapBundle _iconColour() => _tool(
    '<path d="M6 16L12 3l6 13M8.5 11h7" fill="none" stroke="$_dark" stroke-width="2"/>'
    '<rect x="3" y="19" width="18" height="3" fill="#c0392b"/>' );

WxBitmapBundle _iconCircle() => _bigIcon(
    '<circle cx="16" cy="16" r="11" fill="#9fc5e8" stroke="$_blue" stroke-width="2"/>' );

WxBitmapBundle _iconCross() => _bigIcon(
    '<path d="M6 6l20 20M26 6L6 26" stroke="#c0392b" stroke-width="3.5" fill="none"/>' );

WxBitmapBundle _iconTriangle() => _bigIcon(
    '<path d="M16 4l13 23H3z" fill="#b6d7a8" stroke="#38761d" stroke-width="2"/>' );

WxBitmapBundle _iconSquare() => _bigIcon(
    '<rect x="5" y="5" width="22" height="22" fill="#ffe599" stroke="#9a7416" stroke-width="2"/>' );

const String _svgPolygon =
    '<path d="M16 3l11 8-4 14H9L5 11z" fill="#d5a6bd" stroke="#741b47" stroke-width="2"/>';

WxBitmapBundle _iconPolygon() => _bigIcon( _svgPolygon );

WxBitmapBundle _iconStyleFlat() => _bigIcon(
    '<rect x="4" y="6" width="24" height="20" fill="#e6e6e6" stroke="#888888" stroke-width="2"/>'
    '<path d="M4 12h24" stroke="#888888" stroke-width="2"/>' );

WxBitmapBundle _iconStyleMso() => _bigIcon(
    '<rect x="4" y="6" width="24" height="20" rx="5" fill="#ffffff" stroke="#185abd" stroke-width="2"/>'
    '<rect x="8" y="10" width="16" height="3" rx="1.5" fill="#185abd"/>' );

// Colours of the gallery: name and SVG colour
const List<(String, String)> _swatches = [
  ( "Red", "#c0392b" ), ( "Orange", "#e67e22" ), ( "Yellow", "#f1c40f" ),
  ( "Green", "#27ae60" ), ( "Teal", "#16a085" ), ( "Blue", "#2980b9" ),
  ( "Indigo", "#3f51b5" ), ( "Purple", "#8e44ad" ), ( "Pink", "#e91e63" ),
  ( "Brown", "#795548" ), ( "Grey", "#7f8c8d" ), ( "Black", "#2c3e50" ),
];

// A colour swatch for the gallery: all items of a gallery must have the same size
WxBitmapBundle _swatch( String colour ) => _bigIcon(
    '<rect x="3" y="3" width="26" height="26" rx="4" fill="$colour" stroke="#00000040" stroke-width="1.5"/>' );

class RibbonTestFrame extends WxFrame {

  WxFileStoreFile? current;

  RibbonTestFrame( WxWindow? parent )
      : super( parent, -1, "wxRibbon Test", size: WxSize( 900, 500 ) )
  {
    // --- Ribbon -----------------------------------------------------------
    final ribbon = WxRibbonBar( this );

    // ===== Page "Start" ====================================================
    final startPage = WxRibbonPage( ribbon, label: "Start" );

    final filePanel = WxRibbonPanel( startPage, label: "File", minimisedIcon: _icon( _svgNew, size: 16 ) );
    final fileTools = WxRibbonToolBar( filePanel );
    fileTools.addTool( idNew, _iconNew(), helpString: "New" );
    fileTools.addTool( idOpen, _iconOpen(), helpString: "Open" );
    fileTools.addTool( idSave, _iconSave(), helpString: "Save" );

    final editPanel = WxRibbonPanel( startPage, label: "Edit", minimisedIcon: _icon( _svgCopy, size: 16 ) );
    final editTools = WxRibbonToolBar( editPanel );
    editTools.addTool( idUndo, _iconUndo(), helpString: "Undo" );
    editTools.addTool( idRedo, _iconRedo(), helpString: "Redo" );
    editTools.addSeparator();
    editTools.addTool( idCut, _iconCut(), helpString: "Cut" );
    editTools.addTool( idCopy, _iconCopy(), helpString: "Copy" );
    editTools.addTool( idPaste, _iconPaste(), helpString: "Paste" );

    final formatPanel = WxRibbonPanel( startPage, label: "Format", minimisedIcon: _icon( _svgBold, size: 16 ) );
    final formatTools = WxRibbonToolBar( formatPanel );
    formatTools.addToggleTool( idBold, _iconBold(), helpString: "Bold" );
    formatTools.addToggleTool( idItalic, _iconItalic(), helpString: "Italic" );
    formatTools.addToggleTool( idUnderline, _iconUnderline(), helpString: "Underline" );
    formatTools.addDropdownTool( idColour, _iconColour(), helpString: "Colour" );

    // Panel with a WxTextCtrl. The panel has a fixed size for its content;
    // if there is not enough room in the ribbon, it is minimised. The children are arranged
    // by the sizer of the panel.
    final textPanel = WxRibbonPanel( startPage, label: "Text", minimisedIcon: _icon( _svgBold, size: 16 ) );
    textPanel.setFixedClientSize( WxSize( 170, 50 ) );
    final text = WxTextCtrl( textPanel, -1 );
    final textSizer = WxBoxSizer( wxVERTICAL );
    textSizer.addStretchSpacer();
    textSizer.add( text, flag: wxLEFT|wxRIGHT|wxEXPAND, border: 5 );
    textSizer.addStretchSpacer();
    textSizer.addSpacer( 20 );
    textPanel.setSizer( textSizer );

    // Panel with a WxComboBox, also with fixed size.
    final fontPanel = WxRibbonPanel( startPage, label: "Typeface", minimisedIcon: _icon( _svgBold, size: 16 ) );
    fontPanel.setFixedClientSize( WxSize( 170, 50 ) );
    final fontCombo = WxComboBox( fontPanel, -1,
        value: "Sans Serif",
        choices: [ "Sans Serif", "Serif", "Monospace", "Cursive" ] );
    final fontSizer = WxBoxSizer( wxVERTICAL );
    fontSizer.addStretchSpacer();
    fontSizer.add( fontCombo, flag: wxLEFT|wxRIGHT|wxEXPAND, border: 5 );
    fontSizer.addStretchSpacer();
    fontSizer.addSpacer( 20 );
    fontPanel.setSizer( fontSizer );

    // Panel "Shapes" as in the C++ sample (wxRibbonButtonBar with large buttons)
    final shapesPanel = WxRibbonPanel( startPage, label: "Shapes", minimisedIcon: _bigIcon( _svgPolygon, size: 16 ) );
    final shapes = WxRibbonButtonBar( shapesPanel );
    shapes.addButton( idCircle, "Circle", _iconCircle(), helpString: "Circle" );
    shapes.addButton( idCross, "Cross", _iconCross(), helpString: "Cross" );
    shapes.addHybridButton( idTriangle, "Triangle", _iconTriangle(), helpString: "Dreieck (Hybrid)" );
    shapes.addButton( idSquare, "Square", _iconSquare(), helpString: "Square" );
    shapes.addDropdownButton( idPolygon, "Polygon", _iconPolygon(), helpString: "Polygon (Dropdown)" );

    // ===== Page "View" ==================================================
    final viewPage = WxRibbonPage( ribbon, label: "View" );

    final themePanel = WxRibbonPanel( viewPage, label: "View", minimisedIcon: _icon( _svgLight, size: 16 ) );
    final themeTools = WxRibbonToolBar( themePanel );
    themeTools.addTool( idLight, _iconLight(), helpString: "Light mode" );
    themeTools.addTool( idDark, _iconDark(), helpString: "Dark mode" );

    // Three Material icons
    final actionPanel = WxRibbonPanel( viewPage, label: "Actions",
        minimisedIcon: WxBitmapBundle.fromMaterialIcon( WxMaterialIcon.settings, WxSize( 16, 16 ) ) );
    final actionTools = WxRibbonToolBar( actionPanel );
    actionTools.addTool( idSettings, _iconSettings(), helpString: "Settings" );
    actionTools.addTool( idDelete, _iconDelete(), helpString: "Delete" );
    actionTools.addTool( idCycle, _iconCycle(), helpString: "Recycle" );
/*
    // Gallery with colour swatches. If not all fit, the gallery can be scrolled
    // with the buttons on the right; the third button (the extension button)
    // sends a clicked event without an item.
    final colourPanel = WxRibbonPanel( viewPage, label: "Colours",
        minimisedIcon: _icon( '<rect x="2" y="2" width="12" height="12" rx="2" fill="#2980b9"/>', size: 16 ) );
    final colourGallery = WxRibbonGallery( colourPanel, id: idColourGallery );
    for (int i = 0; i < _swatches.length; i++) {
      final (name, colour) = _swatches[i];
      colourGallery.append( _swatch( colour ), idSwatchFirst + i, label: name, clientData: colour );
    }
    colourGallery.setSelection( colourGallery.getItem( 5 ) );
*/
    // Choice of the art provider
    final stylePanel = WxRibbonPanel( viewPage, label: "Stil",
        minimisedIcon: _bigIcon( _svgPolygon, size: 16 ) );
    final styleBar = WxRibbonButtonBar( stylePanel );
    styleBar.addButton( idStyleFlat, "Flat", _iconStyleFlat(), helpString: "Flat Art Provider" );
    styleBar.addButton( idStyleMso, "MSO", _iconStyleMso(), helpString: "Office Online Art Provider" );

    // --- Content below the ribbon ------------------------------------------
    final body = WxPanel( this, -1 );
    final info = WxStaticText( body, -1, "Nothing clicked yet", pos: WxPoint( 20, 20 ) );

    // --- Backstage (= file menu) ------------------------------------------------
    // Created after the body, so that it lies above it.
    final backstage = WxRibbonBackstage( ribbon );

    final templates = WxRibbonBackstageList( backstage, id: idListNew, title: "New" );
    templates.addEntry( "Empty document", subtitle: "Create an empty, new document", icon: _iconNew() );
    templates.addEntry( "Letter", subtitle: "Template with address", icon: _iconNew() );
    templates.addEntry( "Report", subtitle: "Templage with title page and table of contents", icon: _iconNew() );

    final recent = WxRibbonBackstageList( backstage, id: idListRecent, title: "Last used" );
    recent.addEntry( "Batman.docx", subtitle: "/home/alfred/Dokumente/Batman.docx" );
    recent.addEntry( "Notes.txt", subtitle: "/home/alfred/Dokumente/Notes.txt" );
    recent.addEntry( "Offer_2026.docx", subtitle: "/home/alfred/city_bribes/mayor/Offer_2026.docx" );
    recent.addEntry( "Gotham_city.docx", subtitle: "/home/alfred/Dokumente/Gotham_city.docx" );

    backstage.addItem( idBackstageNew, "New", icon: _iconNew(), page: templates );
    backstage.addItem( idBackstageOpen, "Open", icon: _iconOpen(), page: recent );
    backstage.addItem( idBackstageSave, "Save", icon: _iconSave() );
    backstage.addSeparator();
    backstage.addItem( idBackstageExit, "Quit" );
    ribbon.setBackstage( backstage, label: "File" );

    // --- Events -----------------------------------------------------------

    templates.bindRibbonBackstageListClickedEvent(
        (evt) => info.setLabel( "New from template: ${evt.getEntry()!.title}" ), idListNew );
    recent.bindRibbonBackstageListClickedEvent(
        (evt) => info.setLabel( "Open: ${evt.getEntry()!.subtitle}" ), idListRecent );
    bindRibbonBackstageItemClickedEvent( (_) => info.setLabel( "Saved" ), idBackstageSave );
    bindRibbonBackstageItemClickedEvent( (_) => destroy(), idBackstageExit );

    bindRibbonToolBarClickedEvent( (_) {
      final dialog = WxFileStoreDialog(this, "Open text", wildcard: "Text (*.txt)|*.txt");
      dialog.showModal((ret, file) async {
        if (ret != wxID_OK) return;
        current = file as WxFileStoreFile;
        // .setValue(await current!.readAsString());
        info.setLabel("opened $current");
      } );
    }, idOpen );

    bindRibbonToolBarClickedEvent( (_) {
      WxFileStoreDialog(this, "Save text", wildcard: "*.txt", defaultFile: "notes.txt",
          style: wxFD_SAVE | wxFD_OVERWRITE_PROMPT).showModal((ret, file) async {
        if (ret != wxID_OK) return;
        current = file as WxFileStoreFile;
        await current!.writeAsString("Hello, this is my note!.");
        info.setLabel("saved $current");
      });
    }, idSave );

    void bindTools( WxRibbonToolBar bar, Map<int,String> tools ) {
      tools.forEach( (id, text) {
        bar.bindRibbonToolBarClickedEvent( (_) => info.setLabel( "$text clicked" ), id );
      } );
    }

    bindTools( fileTools, { idNew: "New" } );
    bindTools( editTools, { idUndo: "Undo", idRedo: "Redo",
        idCut: "Cut", idCopy: "Copy", idPaste: "Insert" } );
    bindTools( formatTools, { idBold: "Bold", idItalic: "Italic", idUnderline: "Underline" } );

    {
      final names = { idCircle: "Circle", idCross: "Cross", idTriangle: "Triangle",
          idSquare: "Square", idPolygon: "Polygon" };
      names.forEach( (id, text) {
        shapes.bindRibbonButtonBarClickedEvent( (_) => info.setLabel( "$text clicked" ), id );
      } );
    }

    formatTools.bindRibbonToolBarClickedEvent(
        (_) => info.setLabel( "Colour clicked" ), idColour );
    // A dropdown never shows a menu itself: the ribbon only sends the event,
    // the application opens the menu (as in C++ with event.PopupMenu()).
    WxMenu colourMenu() {
      final menu = WxMenu();
      menu.appendItem( idColourRed, "Red" );
      menu.appendItem( idColourGreen, "Green" );
      menu.appendItem( idColourBlue, "Blue" );
      return menu;
    }
    formatTools.bindRibbonToolBarDropdownClickedEvent(
        (evt) => evt.popupMenu( colourMenu() ), idColour );

    WxMenu polygonMenu() {
      final menu = WxMenu();
      menu.appendItem( idPolyTriangle, "Dreieck" );
      menu.appendItem( idPolyPentagon, "Fünfeck" );
      menu.appendItem( idPolyHexagon, "Sechseck" );
      return menu;
    }
    shapes.bindRibbonButtonBarDropdownClickedEvent(
        (evt) => evt.popupMenu( polygonMenu() ), idPolygon );
    shapes.bindRibbonButtonBarDropdownClickedEvent(
        (evt) => evt.popupMenu( polygonMenu() ), idTriangle );

    void bindMenu( Map<int,String> items, String prefix ) {
      items.forEach( (id, text) {
        bindMenuEvent( (_) => info.setLabel( "$prefix: $text" ), id );
      } );
    }
    bindMenu( { idColourRed: "Red", idColourGreen: "Green", idColourBlue: "Blue" }, "Font colour" );
    bindMenu( { idPolyTriangle: "Triangle", idPolyPentagon: "Fünfeck", idPolyHexagon: "Sechseck" }, "Polygon" );

    fontCombo.bindComboboxEvent( (_) =>
        info.setLabel( "Font chosen: ${fontCombo.getValue()}" ), -1 );

    themeTools.bindRibbonToolBarClickedEvent( (_) {
      wxTheApp.setAppearance( _appearanceLight );
      info.setLabel( "Light mode chosen" );
    }, idLight );
    themeTools.bindRibbonToolBarClickedEvent( (_) {
      wxTheApp.setAppearance( wxAPPEARANCE_DARK );
      info.setLabel( "Dark mode chosen" );
    }, idDark );

    bindTools( actionTools, { idSettings: "Settings", idDelete: "Delete", idCycle: "Recycle" } );
/*
    // Clicked is sent for every click on an item, Selected only if the
    // selection changes.
    colourGallery.bindRibbonGalleryClickedEvent( (event) {
      final item = event.getGalleryItem()!;
      info.setLabel( "Colour chosen: ${item.getLabel()} (${item.getClientData()})" );
    }, idColourGallery );
    // The extension button (the lowest of the three buttons) sends a button
    // event. A real application would show all items in a larger popup here.
    colourGallery.bindButtonEvent( (_) =>
        info.setLabel( "Gallery extension button clicked" ), idColourGallery );
*/
    // Switch the art provider: afterwards the ribbon has to be realised again.
    void setStyle( WxRibbonArtProvider art, String name ) {
      ribbon.setArtProvider( art );
      ribbon.realize();
      layout();
      info.setLabel( "Art Provider: $name" );
    }
    styleBar.bindRibbonButtonBarClickedEvent(
        (_) => setStyle( WxRibbonFlatArtProvider(), "Flat" ), idStyleFlat );
    styleBar.bindRibbonButtonBarClickedEvent(
        (_) => setStyle( WxRibbonMSOArtProvider(), "MSO" ), idStyleMso );

    bindCloseWindowEvent( (_) => destroy() );

    setStyle( WxRibbonMSOArtProvider(), "MSO" );

    // --- Layout -----------------------------------------------------------
    // Only realise after all pages and panels have been built.
    ribbon.realize();

    final sizer = WxBoxSizer( wxVERTICAL );
    sizer.add( ribbon, flag: wxEXPAND );
    sizer.add( body, proportion: 1, flag: wxEXPAND );
    setSizer( sizer );
  }
}

// -------------------------------------------
void main()
{
  final myApp = RibbonTestApp();
  myApp.run();
  myApp.dispose();
}

class RibbonTestApp extends WxApp {
  RibbonTestApp();

  @override
  bool onInit() {
    if (wxIsWeb()) {
      final uri = Uri.base;
      WxFileStore.register(WxDropboxFileStore(appKey: 'jjkz3yvycytqegp', redirectUri: '${uri.origin}/auth.html'));
    }
    final frame = RibbonTestFrame( null );
    frame.show();
    return true;
  }
}

