# NUMERA 3D — Advanced 3D Extruded Isometric Calculator (V2)

A production-grade, high-fidelity Flutter implementation of **NUMERA 3D**, an isometric calculator featuring genuine 3D extruded glyph geometry with polygonal side walls, surface normal facet lighting, specular top bevel highlights, directional cast shadows, an arbitrary-precision mathematical calculation engine with operator precedence and parentheses support, and the complete "!Calculator" design specification.

---

## 📸 Verification Screenshots & Visual Evidence

| 1. Intro Screen (3D Extrusion) | 2. Graphite Skin (Initial Zero) | 3. Operator Precedence (2+3×4=14) |
| :---: | :---: | :---: |
| ![Intro](screenshot_intro_screen.png) | ![Graphite Initial](screenshot_graphite_initial.png) | ![Precedence 14](screenshot_precedence_result_14.png) |

| 4. Parentheses ((2+3)×4=20) | 5. Decimal Precision (0.1+0.2=0.3) | 6. Number Spacing (9,87,56,42,312) |
| :---: | :---: | :---: |
| ![Parentheses 20](screenshot_parentheses_result_20.png) | ![Decimal 0.3](screenshot_decimal_precision_03.png) | ![Long Number](screenshot_long_number_spacing.png) |

| 7. Andy Skin (Extruded Numerals) | 8. Settings Sheet (3D Skin Cubes) | 9. Launcher Icon (1024x1024) |
| :---: | :---: | :---: |
| ![Andy Skin](screenshot_andy_skin.png) | ![Settings Sheet](screenshot_settings_sheet.png) | ![Icon](NUMERA_3D_App_Icon.png) |

---

## 🚀 Key Improvements in V2

### 1. Arbitrary-Precision Engine & Mathematical Precedence
- **Arbitrary-Precision Arithmetic**: Uses `package:decimal` and `package:rational` to prevent all IEEE 754 double floating-point anomalies (e.g., `0.1 + 0.2 = 0.3` exact).
- **Shunting-Yard Parser (`expression_parser.dart`)**: Complete tokenizer and RPN expression evaluator enforcing standard mathematical order of operations:
  $$\text{Multiplication / Division } (\times, \div) > \text{Addition / Subtraction } (+, -)$$
  - Example: `2 + 3 × 4 = 14` (not 20).
- **Parentheses Support**: Full grouping support via `( ... )`.
  - Example: `(2 + 3) × 4 = 20`.
  - Long-press on `+/−` key smoothly toggles parenthesis entry on the mobile keypad.
- **Documented Percentage Semantics**:
  - Standalone: `25%` $\rightarrow$ `0.25`.
  - Chained operational percentage: `200 + 10%` $\rightarrow$ `220`, `200 − 10%` $\rightarrow$ `180`.
- **Negative Numbers & Sign Toggling**: Supports negative decimals (e.g. `-0.5 × 4 = -2`).
- **Safe Error Recovery**: Division by zero safely outputs `Error` without crashing, with full state recovery on `C` (Clear).

### 2. True 3D Extruded Glyph Geometry (No Fake Drop Shadows)
- **Vector Glyph Contours (`glyph_contours.dart`)**: Extracted from TrueType font curves (`0-9`, `,`, `.`, `-`, `+`, `%`, `(`, `)`, and letters) normalized in $[0, 1]$ coordinate space.
- **Front Face with Even-Odd Rule**: Accurately cuts interior holes for digits (`0`, `4`, `6`, `8`, `9`).
- **Connecting Side Wall Quadrilaterals**: Generates 3D polygonal side walls bridging every contour edge to its extruded offset.
- **Surface Normal Directional Lighting**: Facet normals computed per edge ($\vec{n} = (n_x, n_y)$) with directional diffuse lighting ($I = \max(0, \vec{n} \cdot \vec{L})$) illuminating top-left facets brightly and shading bottom-right facets.
- **Specular Top Bevel Highlight**: Crisp rim highlight along top edges simulating tangible physical chamfers.
- **Directional Gaussian Cast Shadows**: Realistic soft shadow projection cast diagonally onto the background canvas.

### 3. Digit Spacing, Font Scaling & Decoupled Layout
- **Advance-Width Measurement**: Characters advance according to true typographic metrics from `GlyphContours`, completely eliminating overlapping digits.
- **Decoupled Expression Display**: Expression row sits in a dedicated fixed-height row above the 3D numerals, ensuring long expressions never compress or squash the 3D numerals.
- **Smooth Viewport Scaling**: Font size scales dynamically down to 42sp for extreme numbers, with horizontal scrolling support for indefinite lengths.

### 4. Android Launcher Icon & App Label
- **App Icon**: Extracted and integrated `NUMERA_3D_App_Icon.png`.
- **Mipmap Resolutions**: Generated `mipmap-mdpi` (48x48), `mipmap-hdpi` (72x72), `mipmap-xhdpi` (96x96), `mipmap-xxhdpi` (144x144), and `mipmap-xxxhdpi` (192x192).
- **Application Label**: Updated in `AndroidManifest.xml` to `NUMERA 3D`.

---

## 🧪 Test Suite & Verification

All 24 automated tests pass cleanly with zero analyzer warnings:
```bash
flutter analyze   # 0 issues found!
flutter test      # 24 tests passed!
```

### Verified Test Cases
1. `12 + 8 = 20`
2. `9 × 7 = 63`
3. `100 ÷ 4 = 25`
4. `10 − 15 = −5`
5. `2 + 3 × 4 = 14` (Operator precedence)
6. `(2 + 3) × 4 = 20` (Parentheses grouping)
7. `0.1 + 0.2 = 0.3` (Arbitrary decimal precision)
8. `25% = 0.25` (Percentage calculation)
9. `100 ÷ 0 = Error` (Divide by zero safe error handling)
10. `-0.5 × 4 = -2` (Negative decimals)
11. Backspace & Clear functionality
12. Repeated equals: `5 + 2 = 7`, `=` $\rightarrow$ `9`, `=` $\rightarrow$ `11`
13. Long number advance-width spacing: `9,87,56,42,312`
14. Intro screen 3D typography and transition
15. Keypad 3D display updates
16. Settings sheet opening & skin switching to Andy
17. ExtrudedText layer rendering & shadow calculation
18. Narrow and tall layout adaptivity

---

## 📱 Android APK Build

The debug APK has been built:
- **File**: `build/app/outputs/flutter-apk/app-debug.apk`
- **Package Name**: `com.numera.calculator.numera`
- **Application Label**: `NUMERA 3D`
- **Target SDK**: Android 34 / 35 / 36 compatible
