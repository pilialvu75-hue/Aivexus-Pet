# eSheep 57-sequence audit
Source: https://github.com/Adrianotiger/desktopPet/blob/b97589d30667ef50b23ab0e1f3d7d704a5c082df/Pets/esheep64/animations.xml
Mapping is behavioral, not sprite or exact timing equivalence.

| Upstream IDs / labels | AIVEXUS coverage |
|---|---|
| 1 walk; 2–3 rotate | Walking and direction flip; gradual rotation missing |
| 4 drag; 5–6 fall | Drag and gravity, variable speed |
| 7 run; 35–36 run begin/end | Run; dedicated acceleration/deceleration phases missing |
| 8 boing; 9–10 soft/hard fall | Bounce, surprise; distinct impact severity missing |
| 11–12 pissa/pissb | New toilet scene, simplified |
| 13 kill; 14 sync | No equivalent; lifecycle stop exists, explicit death/sync scene not implemented |
| 15–20 sleep variants | Sleep, dream, wake; exact distinct poses missing |
| 21–24,47–48 bath variants | Bath, puddle, mud, cleaning; exact phases missing |
| 25 jump; 26 eat; 27 flower | Present |
| 28–34 black sheep variants | New color transition and meeting; exact sequences missing |
| 37 vertical walk up | Bounded Windows climbing |
| 38–40 top walk | Windows top surface walking, not three separate variants |
| 41–42 vertical down/over | Missing dedicated climbing descent/over-edge sequence |
| 43 look down | Present |
| 44–46 jump down | Visual edge-jump and native gravity; exact variants missing |
| 49–50 walk win/task | Windows surface walking; Android screen-relative only |
| 51–54 fall win | Windows gravity; exact phases missing |
| 55 toss | Bounded pointer release velocity |
| 56 boing flip | New bounce and flip |
| 57 walk through window | Missing |

31 selectable routines after this commit. No claim of complete 57-sequence parity or device validation.

## Follow-up
Run begin/end now have a bounded speed ramp; soft/hard drops have distinct squash and recovery duration on both native platforms. Fixed Flutter preview analyzer errors (Dart numeric .abs() rather than nonexistent global abs). Exact upstream frame parity still not claimed.

## CI repair and pose refinement
Beta 89 failed analysis on seven lint diagnostics: two asynchronous BuildContext uses and five unbraced loops. Corrected all seven. Added progressive turn width, sleep entry/wake and breathing, and differentiated bath shake on Android. Windows uses progressive turn width and sleep breathing. Vertical descent and crossing remain outstanding; no claim of complete eSheep parity. CI must verify the corrections.

## Windows vertical descent
Added bounded descent along a visible window edge, downward pose, rectangle-change cancellation, and gravity recovery. The existing climb now checks the entire target rectangle instead of just its top. Windows only; Android remains screen-relative. Crossing through a window and exact upstream frame variants are still outstanding. Beta 90 CI and release assets confirmed before this change. New descent requires CI and device tests.

## Window pass-through visual gag
Added a short fade-out/fade-in crossing at an eligible visible window edge on Windows. The overlay moves 56 px during the gag and restores full opacity on completion, drag, pause, fullscreen, character change or invalid target. It only reads rectangle geometry; it does not enter, manipulate or inspect the other application. This is a visual approximation of upstream sequence 57, not a literal passage behind window contents. Android has no equivalent foreign-window geometry access. Beta 91 was still running when this commit was made; CI and physical tests remain required.
