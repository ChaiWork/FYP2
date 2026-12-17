# CareBeacon Mobile — Flutter Improve Design Findings

**Audit Skill:** `/flutter-improve-design` (Audit-Only · Zero Source Code Modified)  
**Catalog Source:** `https://raw.githubusercontent.com/kamranbekirovyz/skills/main/flutter-improve-design/DETAILS.md`  
**Reviewed App:** `D:\codingProject\FYP2\mobile`

---

**1. Match text selection to your app's colors**

`MaterialApp` applies default tinted colors for text selection in inputs. Match them to your brand colors instead.

**Link:** https://flutterpro.design/details/md/selection-color

**2. Preload Google Fonts so text doesn't swap fonts**

The google_fonts package downloads fonts on first use, so on a fresh install users see text in the default font for a split second before it swaps to yours. Not a good first impression. Preload the fonts during splash and text shows in the right typography from frame one.

**Link:** https://flutterpro.design/details/md/google-fonts-glitch

**3. Add haptic feedback to key moments**

The app feels flat when taps and results happen in silence. A subtle haptic vibration on a tab switch, a successful submit or an error makes the app feel responsive in the hand.

**Link:** https://flutterpro.design/details/md/haptic-feedback

**4. Show a friendly view when a widget breaks**

When a widget fails to build, users see an empty grey box in release. Show a friendly "Something went wrong" in the app's own colors instead.

**Link:** https://flutterpro.design/details/md/friendly-error-view

**5. Fade scrolling content under the status bar**

On pages with no app bar, scrolling content runs behind the status bar and collides with the clock and battery. A progressive fade at the top dissolves it as it slides under.

**Link:** https://flutterpro.design/details/md/progressive-fade

**6. Make horizontal lists feel scrollable**

A horizontal scrollable list might not always signal that it's scrollable. Especially when the visible content just fits the view and no item is cut in half. Fading the edge hints users that there's more and they can scroll it.

**Link:** https://flutterpro.design/details/md/shader-mask

**7. Scroll to top when the current bottom nav item is tapped again**

Tapping the bottom nav bar item you're already on should scroll that page to the top. It's muscle memory for native app users, so they'll expect it from your apps too.

**Link:** https://flutterpro.design/details/md/bottom-nav-reselect
