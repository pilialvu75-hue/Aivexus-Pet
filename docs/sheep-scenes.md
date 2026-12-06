# Native sheep scene extension
Preserves sheep routines 0–10 (rest, fence/puddle, grazing, drink, flower, surprise, bath, roll, look) and adds 11 run, 12 dance, 13 wolf pursuit with friendship ending, 14 peaceful wolf encounter. Grazing head movement improved. Existing natural bleats, ears, tail, signed updater and all other characters unchanged. Native Windows and Android only; Flutter preview does not reproduce every scene. Temporary wolf is drawn inside existing overlay, not a second independently simulated pet. These are original simplified scenes, not all 57 upstream eSheep animations. Build and device tests required.

## Sheep-only second extension
Adds scratch (15), sneeze (16), yawn/stretch (17), dream sleep (18), butterfly encounter (19), ball (23), hide/peek (24), mud-to-bath transition (25). IDs 20–22 remain reserved for custom animal scenes. All additions use existing native drawing and timer; prior routines and audio remain. These are original procedural approximations, not a complete port of all upstream eSheep frames. Preview parity, exact collision, climbing, final artwork and physical-device validation remain pending.

## Sheep-only physics refinement
Adds bounded recent-pointer release velocity, decaying horizontal toss momentum, distinct native drag/airborne poses, fence crossing checks against the descending foot span, prop cleanup on contact and skips jump when there is no room for an obstacle. Windows sheep falls under gravity when leaving a window surface. Android cannot inspect other apps' window geometry; only its own screen/overlay obstacles are supported. These checks are procedural and do not claim pixel-accurate collisions or climbing. Other character catalogs and audio unchanged. Verify fence success/failure, wet recovery, stationary release, fast toss, screen bounds, pause and existing wolf scenes on hardware.

## Sheep-only third extension
Adds three original visual routines 26 (affection), 27 (celebration), 28 (moon contemplation), avoids consecutive identical random sheep routines, adds periodic blinking and progressive wake-up poses. Windows-only bounded climbing attempts use nearby visible window rectangle edges, stop on invalid/moved targets, and return to existing surface physics. Android uses screen-relative motion only, without accessibility or foreign-window inspection. This is not a full reproduction of the 57 upstream sprite sequences; native and device validation still required. Other character catalog/audio unchanged.

## Manual native scene selection
All 26 sheep routine IDs are selectable in the Windows tray Scenes submenu and Android app Test scene dialog (IT/FR/EN/ES). Selection resets the existing native scene, clears obstacles and resumes animation. Android requires overlay permission and an active sheep service; Windows requires the sheep selected. Manual choice uses existing native routines rather than a second engine. This does not yet reproduce all native scenes inside Flutter preview or all upstream eSheep sequences. CI and actual device validation required.

## Flutter preview parity pass
All 26 sheep scene choices now play a time-limited original 2D preview on Android and Windows, with props and representative poses. Android can explicitly launch the selected native scene using a single foreground-service start carrying its scene ID (avoids the previous two-command race). Windows native selection remains in tray. Preview is a visual approximation, not identical physics or all 57 upstream frames; test both platforms. No new dependencies or other character changes.

## eSheep sequence audit and additional scenes
Compared all 57 upstream sequence labels at pinned commit b97589d30667ef50b23ab0e1f3d7d704a5c082df. They are animation phases, not 57 distinct stories. Added five selectable original routines: black sheep color transition (29), toilet break (30), bounce/flip (31), edge-jump visual (32), meeting another sheep (33). All appear in native and Flutter scene catalogs. Edge-jump here is a visual pose, not a new geometric traversal. Other sheep interaction is a temporary drawn partner. No upstream images/audio copied. See the coverage matrix for remaining phases.

## Original sheep visual refinement and CI fix
Beta 92 Android build succeeded; Windows failed C2672 due to mixed LONG/int std::clamp arguments in descent target. Cast target to int. Added layered fleece shading, highlights, ear interiors, wool forelock, nose and eye highlights on all three renderers; Windows also adds hoof shading. Preserves 31 scene IDs and no additional dependencies. This is procedural art refinement, not final sprite artwork. Verify new CI and real-device visual quality.

## Gait and head-motion continuity
Sheep only: interpolated gait strength and head dip in native renderers, staggered four-leg phases, faster run cadence, bounded animation phase; Flutter preview uses a fade-in/out gait envelope and head-dip envelope. Preserves scene IDs and no dependencies. Beta 93 was still running at the initial check; compilation and device tests for this change are pending.

## Automated preview regression coverage
Extracted the existing stable 31-ID multilingual catalog into sheep_scenes.dart and added tests for IDs, language completeness, reserved-ID exclusion and painting every scene at five sampled phases in every avatar style. Tests exercise Flutter drawing without native overlays; they cannot establish visual quality, collision accuracy or physical-device performance. CI 93/94 was not yet complete when checked. No other character changed.

## Beta 95 verified; sequential device preview
CI 95 passed both platform builds and publication. Added Play all / Stop sequence and Replay in Flutter preview, with deterministic finite catalog traversal and a regression test. The last selected scene remains available for Android native launch even after preview ends. This facilitates manual review but does not certify native animation quality. New CI pending.

## UFO theatre prototype (scene 34)
Beta 96 CI verified successful before this change. Original 240-tick staged animation: independent saucer entrance, tractor beam, sheep struggle/lift, disappearance, return, drop and dizzy recovery. Native sound at lift respects existing effects setting. Uses identical authored 2D frame geometry in Flutter, Android and Windows; no external art or engines. This is a compact 96x96 stage, not a full-screen independent UFO window or final textured sprite artwork; physical testing, visual refinement and space/fire/bath follow-up are outstanding. 32 scene IDs total. CI pending.

## Android UFO build repair
Beta 97: Windows build and publication passed, Android debug and signed candidate failed with JVM MethodTooLargeException in PetOverlayService.<init>. Split the existing UFO frame initializer into bounded 12-frame methods and initialize lazily on first use; geometry and indices are unchanged. Prioritize a green two-platform build before extending the scene catalog. New CI pending.

## Independent desktop scenery draft
Beta 98 CI passed. Introduced separate small native non-focusable/non-touchable scenery windows for medium moon and UFO. Moon is fixed at three quarters screen width, upper tenth; UFO is up to three sheep widths, enters toward screen midpoint, pauses, tracks sheep horizontally and stays high. The real sheep rises and is hidden during capture, returns to its anchor. No desktop-sized overlay, no screen dimming. Android uses alpha .70 for touch-through compatibility; Windows layered nonactivating transparent windows. Lifecycle cleanup included. Beam and full dramatic choreography remain to be refined; preview still uses the original compact stage. Device testing is required to confirm input passthrough, proportions, position, and cancellation. Windows moon support also applies to existing wolf routine, no other wolf art changes.

## UFO beam and fixed altitude
Beta 99 CI successful. Added a narrow, temporary low-opacity beam as a separate noninteractive overlay on Android and Windows, with no background dimming. UFO height now derives from the original sheep ground anchor rather than the rising sheep's current y. Capture absence remains hidden during offscreen departure. Pause and screen-off/fullscreen cancel the capture and remove scenery; Android uses existing floor position and Windows restores original y. New CI and actual device input testing pending. Space/fire/bath scene still not implemented.

## Space reentry, first draft (scene 35)
Beta 100 CI passed. New selectable 8-second scene on Android/Windows and compact Flutter preview: quadratic fall from above, orange/yellow flames, separate translucent noninteractive bathtub, splash, temporary soot palette, foam and jump out. Existing sky overlay lifecycle is reused. New scene is independent of UFO and added to randomized catalog (33 scenes). Visuals are original procedural 2D shapes; device testing and fine artwork remain outstanding. No added dependencies. CI pending.

## Reentry refinement
Beta 101 CI passed. Continuous eased immersion/reemergence and exit arc replace abrupt vertical offsets; added animated smoke, a panic mouth, gradual soot removal, water and foam particles, final damped shake. Tub layout follows geometry changes and is invalidated during its scene. Shared timing across native and compact preview; procedural art still needs visual device review. No added dependencies. CI for this change pending.

## Dynamic desktop window interaction
Beta 102 CI passed. Windows: native window geometry target search, bounded parabolic jumps between distinct window tops, occasional scripted miss, cancellation when target moves/closes/minimizes, short edge hesitation, fearful leg motion, startup fall from top. Existing climb/descent and gravity are retained. Android: startup drop only, no inspection of other app windows or Accessibility permission. All target-window access is read-only. New CI pending; actual collision/occlusion and device behavior need testing. Art remains procedural; approved sprite atlas migration is separate.

## Approved retro sprite migration, first tranche
Beta 103 CI passed. Five actual frames cropped from the approved original generated atlas `atlante_pixel_art_delle_animazioni_della_pecora.png` (three walk, startled, front idle); background removed using connected silhouette and quantized to transparent 16-color 32x32 indexed art. Exact source pixel checksums verified during import. Identical hex-indexed frame data in Dart/Kotlin/C++; nearest-neighbor pixel runs rendered by existing Canvas/GDI, no decoding per tick, no engine dependencies. Chibi default walking/running/airborne fear/surprise use the new frames; remaining special routines and other styles keep existing drawing until migrated. Real sprite files/atlas metadata and remaining scenes still outstanding. CI and device visual tests pending.

## Retro sprite migration tranche 2
Beta 104 Android and Windows CI passed. Imported 17 additional original atlas crops (4 run, 5 jump, 5 roll, 3 sleep), transparent 32x32 indexed palette, verified decoded dimensions. 22 frames total in shared art manifest and three renderers. Selected Chibi routines now use dedicated sprites. Sleep entry/wake still simplified; some motion phases and all remaining theatrical props require further work and physical visual testing. CI pending.

## Window interaction sprite poses
Beta 105 passed Android and Windows CI. Added seven derived transparent pixel poses using nearest-neighbor rotations of previously imported atlas sprites (not new atlas crops): three climbing, one edge look, three fearful falling poses. Windows selects climbing poses during real window-edge traversal and jump stages according to normalized trajectory progress; vertical velocity follows the arc derivative. Edge hesitation renders immediately. Android uses fearful falling poses and edge-look scene, without inspecting other applications. Total 29 indexed sprites. Remaining scenery and theatrical graphics still pending. Device tests and this commit's CI are outstanding.

## Retro expressions and small daily actions
Beta 106 Android and Windows CI passed. Seven hand-edited derivatives of existing indexed sprites add front blink, smile, happy, yawn, sniff and two grazing/chewing poses (36 total). Chibi routines grazing, flower, yawning, affection and celebration now use retro sprites in native and Flutter renderers. Flowers and grass are small drawn props, not extracted atlas art. Blink is used in affection/celebration sequences, not yet normal walking. Visual and new CI verification pending.

## Retro bath and shake
Beta 107 CI passed. Three derived indexed poses (39 total) reuse the front sprite, with wet wool recoloring and alternating head displacement. Bath and wash routines use existing timings, limited water and foam particles, then a short drying shake. Native and Flutter preview updated. Visual and CI verification pending.

Beta 108 CI passed. The indexed archive now includes all 39 renderer frames; original atlas image is still unavailable in the repository. The three bath poses are derived, not original atlas crops.

## Turquoise master migration
Eleven direct crops from the approved turquoise master replace walking and selected frontal poses. Six right-facing walking frames are mirrored by native movement rendering. Palette index 5 is turquoise #20B9BE. Archive and three renderers contain 42 indexed frames; remaining poses are legacy and require migration. Original full-resolution board is not included in this commit. CI and device visual tests pending.

## 64 px master walk and run
Six walk and four run poses are directly cropped from the turquoise approved master and encoded as 64x64 indexed frames. The existing scaffold preparation checks the exact raw SHA-256 and generates identical tables for all three renderers. Old sheep style preferences are migrated once via a new key/file; custom avatars are unaffected. Android disables sprite edge smoothing and horizontal squash for Chibi. Other sequences remain on the legacy atlas until migrated. Physical device validation pending.

## Jump and roll master migration
Ten additional 64x64 frames are extracted from the approved turquoise board (five jump, five roll). Build-time cleanup removes disconnected pixels and lower lavender shadow pixels from the indexed master frames. Windows lookup uses generated array length, and native jumps distinguish ascent, apex and descent. Roll returns to the standing pose. All three renderers share the same 20-frame master. Legacy scenes and physical visual testing remain pending.

## 64px sleep and expressions
Ten direct crops from the approved turquoise board replace idle, blink, smile, cheer, surprise, drowsiness, three sleep poses, and post-roll dizziness. The crops are aspect-preserving, bottom-aligned and individually shadow-masked before indexing. The build validates the packed data SHA-256, frame size, visible pixels and unique IDs. Sleep now progresses from awake to crouched to lying and reverses at the end; affect/celebration cycle through facial poses. The yawn routine reuses the drowsy and open-mouth cheer frames (not a dedicated original yawn drawing). Remaining legacy scenes are unchanged. CI and device visual tests pending.

## 64px flowers, grazing and climbing
Nine additional 64x64 poses are cropped from the approved turquoise atlas (three flower, three grazing, three climb). Source crops mask away the printed props, platform and background; a build-time connected-component filter removes detached pixels without applying lower-row lavender stripping to these crops. All three renderers receive the same 39 indexed master frames. Flower and grazing routines progress through the three poses, with the grass diminishing and the existing procedural props kept separate; Windows mirrors props with the sheep. The existing Windows window-climbing state uses IDs 22–24. No new Android cross-app window access or climb behavior is introduced; these frames are shared assets, not a claim of Android window climbing. CI and physical visual tests pending.

## 64px bath and shake
Six direct atlas crops (three shake poses and three sheep-in-tub poses) use the existing indexed master palette. Bath scenes progress from washing to rinsing and a clean expression, then alternate the shake poses and return to cheer. The tub is drawn within the sprite; the previous Chibi procedural puddle and bubble overlay is removed. All platforms use the same timing thresholds and 45 master frames. Source masks and quantization were inspected in an extraction preview; physical visual and performance validation remain pending.

## Turquoise master sky actors
The UFO (40x25) and moon (42x42) are direct indexed crops from the approved turquoise master sheet, using independent 16-color palettes and transparent backgrounds. The shared build generator emits the same data for Android, Windows and Flutter preview. Native sheep UFO and moon scenes use the current 64px frontal and surprised poses, rather than the old sheep; the legacy UFO sequence remains for non-Chibi paths. UFO size is bounded to twice the mascot window and a third of the usable display; moon size remains medium. Existing separate non-focusable, click-through actors and narrow translucent beam are retained. The preview uses a compact timed representation of the lift, disappearance and return. The custom wolf moon remains unchanged. This does not yet migrate the atmospheric return sequence or all special scenes. CI and device visual tests pending.

## 64px atmospheric return
Two direct flame-bearing crops from the approved sheet are indexed at 64x64, with local horn recoloring and the purple background removed. A third, derived soot pose reuses the surprised frame with dark wool while preserving the horn palette. The generator verifies the packed SHA-256, frame IDs and emits a shared 200-tick timeline: fall, two alternating flames, soot and splash, three existing bathtub poses, jump out, three shake poses, cheer. The separate landing tub actor is cleared at tick 94 for Chibi so the composite bath sprite does not overlap a second tub. Legacy styles retain their original sequence. There are now 47 direct-crop master frames plus one derived palette variant. CI and physical visual/performance tests pending.

## Chibi scene coverage and black sheep
All 33 catalog scenes now route the sheep through master sprite rendering when Chibi is selected. Ten previously legacy single-sheep scenes use a shared generated pose table and retain procedural props; the wolf is still procedural, but its sheep companion uses master poses. The meeting scene uses two scaled master sheep, one with the black fleece palette. Four old edge/fall IDs are aliases of approved poses rather than new drawings. Black fleece changes only palette entries 6,7,8,10, keeping turquoise horns. Existing non-Chibi styles remain available. Native scene motion and props are not identical to the compact preview; device testing remains necessary.

## Chibi reentry impact correction
The shared Chibi sequence now lasts 240 ticks (9.6 seconds): contact at 90, flame sprite remains through 95, residual flame particles shrink from 96 to 107, water droplets arc through tick 119, steam rises through 127, and composite bath begins at 128. Impact effects are drawn in the mascot window above the character and generated from a single table, with bounds and timeline assertions. Native landing is aligned to the tub waterline; the separate tub remains until the composite bath begins. Non-Chibi native timing remains unchanged. Preview is a compact representation, not a physical device test. Existing 64px assets reused; no dependencies.

## Reentry physics isolation and regression tests
Windows scene 35 now runs its own tick and trajectory before ordinary window-surface physics, preventing the generic dropped/landing branch from replacing the scene with routine 7. Android restores the previous 0.70 tub overlay alpha rather than increasing touch-obscuration risk. Flutter tests check all 240 timeline entries, water/flame/steam phase boundaries, effect rectangle bounds, and paint every tick. These are automated logic/paint tests, not a physical native overlay test.

## Approved wolf and lunar reveal
20 indexed 64x64 poses from the approved long-muzzle cartoon sheet, with transparent backgrounds and fixed gray/cream palette. The generator verifies the packed digest and emits a shared 240-tick moon reveal: sheep, suspicious glance, costume removal, exposed wolf, rising head, howl, costume restored. Removed fleece is a derived crop of the reveal pose. Native and Flutter use the same timeline; the existing moon actor stays small. Wolf selection and the sheep chase/friendship use the new wolf renderer; the old standalone werewolf routine now uses the approved howl poses rather than a separate biped rig. The standalone wolf uses the approved fixed palette, not the former color-customized procedural rig. Optional synthesized howl follows existing effects settings. Tests cover pose mapping and every preview tick. Device validation remains required.

## Wolf integration hardening
The preset retains its original approved gray palette, while user-selected fur colors tint the neutral fur entries without changing eyes, outlines or costume. The non-Chibi Flutter sheep scenes also use the new wolf. Windows mirrors partner offsets, isolates moon-scene motion from ordinary falling physics, and registers the three WAV resources with explicit newline characters. Android uses the existing lower-opacity moon overlay behavior to reduce touch-obscuration risk. No new runtime dependency.
