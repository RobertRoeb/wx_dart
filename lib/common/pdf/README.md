# wxDart PDF output (`/common/pdf`)

A `WxGraphicsContext` that writes PDF, in pure Dart. No C++, no dart:io, no external package.

| File | Contents |
|---|---|
| `pdf_graphics_context.dart` | `WxPDFGraphicsContext`: overrides **every** method of `WxGraphicsContext`, plus `generate()` (async, with progress and cancel) |
| `pdf_graphics_path.dart` | `WxPDFGraphicsPath`: records PDF path operators (lines, rectangles, arcs → Bézier, ellipses, rounded rectangles, plus `addCurveToPoint`/`addQuadCurveToPoint`) |
| `pdf_graphics_bitmap.dart` | `WxPDFGraphicsBitmap`: holds a `WxImage` (or a `WxBitmap` that is converted asynchronously) or, with `fromJPEG()`, a JPEG file as it is; written only once per document, with alpha as `/SMask` |
| `pdf_text.dart` | `WxPDFFont`: standard and embedded fonts, WinAnsi encoding, text measurement |
| `pdf_truetype.dart` | `WxPDFTrueTypeFont`: reads a TrueType font and embeds the characters used as a subset |
| `pdf_std_fonts.dart` | **Generated**: glyph widths for the 12 standard text fonts (from the Adobe Core-14 AFM files, licence notice in the header) |
| `pdf_document.dart` | `WxPDFOutput`/`WxPDFMemoryOutput`, `WxPDFPaperSize`, `WxPDFProgress`, object writer with xref, matrix, number formatting |
| `../../native/pdf_file_output.dart` | `WxPDFFileOutput` (IOSink) and `wxPDFDeflate` (zlib). Needs dart:io, so it is **not** in `/common` |

## Integration

In `wx_dart.dart` (every variant):

```dart
import 'dart:async';
import 'dart:convert';
import 'dart:math';        // used unprefixed: sin, cos, tan, min, max, pi
import 'dart:typed_data';

part 'common/pdf/pdf_document.dart';
part 'common/pdf/pdf_text.dart';
part 'common/pdf/pdf_std_fonts.dart';
part 'common/pdf/pdf_truetype.dart';
part 'common/pdf/pdf_graphics_path.dart';
part 'common/pdf/pdf_graphics_bitmap.dart';
part 'common/pdf/pdf_graphics_context.dart';
```

For Native, also add `import 'dart:io';` and `part 'native/pdf_file_output.dart';`. If the paths differ, fix the `part of '../../wx_dart.dart';` lines.

**Assumptions** (not verifiable from `gdi.dart` alone):
- `WxGraphicsContext`, `WxGraphicsPath` and `WxGraphicsBitmap` have `_defaultConstructor()` in every variant (in Native they do).
- `WxColour(r, g, b[, a])` exists, and `getRGBA()` uses the wx convention (red = lowest byte). Everything that depends on this is in `_pdfRGBA()`.
- The constants `wxPENSTYLE_TRANSPARENT/DOT/LONG_DASH/SHORT_DASH/DOT_DASH`, `wxBRUSHSTYLE_TRANSPARENT`, `wxCAP_BUTT/PROJECTING` and `wxJOIN_ROUND/BEVEL` are defined in `/common`.

## Why "inherit the interface, override everything"

- `WxPDFGraphicsContext` **is a** `WxGraphicsContext`, so existing drawing code that receives a `WxGraphicsContext` works unchanged.
- It is constructed via `_defaultConstructor()` with `ownsHandle = false`. This creates no native object and attaches no finalizer.
- No intermediate layer (`WxCustomGraphicsContext`) is needed. It would only become worthwhile if a second pure Dart context came along (SVG, for example).
- **Risk:** if the generator adds a method to `WxGraphicsContext` and nobody overrides it here, the inherited version calls C++ with an invalid handle. One remedy is for the generator to emit an `abstract interface class WxGraphicsContextInterface`, which both the Native class and the PDF class `implement`. The compiler then enforces completeness.
- Every private member has the `_pdf` prefix. Because the file belongs to the same library, a member such as `_state` could otherwise accidentally override a private member of `WxObject`.

## Coordinates and units

The origin is at the top left with y pointing down, as on screen. 1 unit = 1 pt (1/72"). `startPage(0, 0)` uses `paperSize`. For millimetres: `gc.scale(72 / 25.4, 72 / 25.4)`.

## Text with the standard fonts

The 12 standard fonts that every PDF viewer has built in are used unless a font is embedded (see below). `WxFont` is mapped by family, weight and style (ROMAN → Times, TELETYPE/MODERN → Courier, everything else → Helvetica). Without a `WxFont`, use `setPDFFont(WxPDFFont.std(...))`. Text is written in WinAnsi (Windows-1252), which covers German and Western European languages and the euro sign. Other characters become `?`, unless there is a fallback font (see below).

`getTextExtent()`/`getPreciseTextExtent()` compute from the Dart tables. The results are therefore **identical on every platform**, which is the foundation for platform-independent line breaking.

## Embedded fonts

```dart
final regular = WxPDFTrueTypeFont.parse( bytes );   // of a .ttf, or .ttc with index:

// directly
gc.setPDFFont( WxPDFFont.trueType( regular, 12 ), wxBLACK );

// for every WxFont with this face name, as in code that also draws on the screen
gc.registerFont( regular );
gc.registerFont( bold );
gc.registerFont( sans, faceName: "Arial" );   // in place of another font
gc.setFont( WxFont( 12, faceName: "Liberation Serif" ), wxBLACK );
```

- Written as a Type 0 font with CIDFontType2, Identity-H and a `/ToUnicode` map (text can be searched and copied). Only the outlines of the characters used are embedded.
- Every character gets the next number (CID), also when several share a glyph. So pages are written immediately, the subset follows at the end of the document.
- Measured with the advance widths of the font: the same on every platform. `ascent`/`descent` come from the `hhea` table.
- Special spaces and hyphens (U+00A0, U+202F, U+00AD, U+2010, U+2011) the font lacks are shown with the normal ones; other missing characters come from the fallback fonts, or are a box if there are none.
- Fallback fonts: `gc.registerFallbackFont( dejaVuSans )` for text set with `setFont()`, `WxPDFFont.trueType( font, 12, fallbacks: [dejaVuSans] )` for `setPDFFont()`. They also serve the standard fonts (instead of `?`). A letter and its combining accents come from one font.
- Combining accents (U+0300 to U+036F) are placed on their letter by its outlines, without the GPOS table.
- `parse()` throws a `WxPDFFontException` for fonts whose licence settings (`fsType`) forbid embedding and for PostScript outlines (CFF, most `.otf`).
- `drawTextWithOffsets()` places every character of a line at a given position (kerning, character spacing, justified text), for the standard fonts, too.
- Example and tests: `samples/pdf_fonts`.

## Open items (TODO)

- Gradients (shading patterns): currently falls back to a single colour. Hatch brushes. Composition modes other than OVER.
- `resetClip()` only removes clips set since the last `pushState()`, because of a PDF limitation.
- JPEG pass-through for photos.
- Embedded fonts: PostScript outlines (CFF), shaping (ligatures, Arabic, Indic scripts, right to left), other instances of variable fonts than the default.
- Kerning (the KPX pairs from the AFM files, GPOS of embedded fonts, via `TJ`).
- Standard fonts: write `/Widths`; the viewer may use a replacement with other widths (the euro sign of Helvetica on macOS).
- `addCurveToPoint`/`addQuadCurveToPoint` in the Native binding of `WxGraphicsPath`.
