// Adapted from OpenPets pet-motion-layout.ts, animation.ts and sprite-layout.ts.
// MIT, Copyright (c) 2026 OpenPets, revision 2f02bb04d872dec6923a47572343305235c63482.
import 'dart:math' as math;
import 'dart:ui';

enum SpriteState { idle, runningRight, runningLeft, waving, jumping, failed, waiting, running, review }

const reactions = <String, SpriteState>{
  'idle': SpriteState.idle, 'thinking': SpriteState.review,
  'working': SpriteState.running, 'editing': SpriteState.running,
  'running': SpriteState.running, 'testing': SpriteState.waiting,
  'waiting': SpriteState.waiting, 'waving': SpriteState.waving,
  'success': SpriteState.jumping, 'error': SpriteState.failed,
  'celebrating': SpriteState.jumping,
};

class SpriteClip {
  const SpriteClip(this.row, this.frames, this.durationMs, [this.iterations]);
  final int row, frames, durationMs;
  final int? iterations;
  int frameAt(double ms) {
    if (iterations != null && ms >= durationMs * iterations!) return frames - 1;
    return ((math.max(0.0, ms) % durationMs) * frames / durationMs).floor();
  }
}
const clips = <SpriteState, SpriteClip>{
  SpriteState.idle: SpriteClip(0,6,5500),
  SpriteState.runningRight: SpriteClip(1,8,1060),
  SpriteState.runningLeft: SpriteClip(2,8,1060),
  SpriteState.waving: SpriteClip(3,4,700,2),
  SpriteState.jumping: SpriteClip(4,5,840,2),
  SpriteState.failed: SpriteClip(5,8,1220,2),
  SpriteState.waiting: SpriteClip(6,6,1010),
  SpriteState.running: SpriteClip(7,6,820),
  SpriteState.review: SpriteClip(8,6,1030),
};
SpriteState mirrorDirectional(SpriteState state) => switch(state) {
  SpriteState.runningLeft => SpriteState.runningRight,
  SpriteState.runningRight => SpriteState.runningLeft,
  _ => state,
};

class SpriteLayout {
  const SpriteLayout(this.version);
  final int version;
  int get rows => version == 2 ? 11 : 9;
  static const columns = 8, frameWidth = 192, frameHeight = 208;
  Rect sourceRect(SpriteState state, double ms, {bool neutral = false}) {
    final clip = clips[state]!;
    final column = neutral && version == 2 && state == SpriteState.idle ? 6 : clip.frameAt(ms);
    return Rect.fromLTWH((column * frameWidth).toDouble(),
      (clip.row * frameHeight).toDouble(), frameWidth.toDouble(), frameHeight.toDouble());
  }
}

Rect calculateMotionBounds({required Size geometry, required Offset anchor,
  required Size carrier, double requestedScale = 1, double padding = 8,
  bool flipped = false}) {
  final values = [geometry.width,geometry.height,anchor.dx,anchor.dy,
    carrier.width,carrier.height,requestedScale,padding];
  if (values.any((v) => !v.isFinite) || geometry.width <= 0 ||
      geometry.height <= 0 || carrier.width <= 0 || carrier.height <= 0 ||
      requestedScale <= 0 || padding < 0 || anchor.dx < 0 ||
      anchor.dy < 0 || anchor.dx > geometry.width || anchor.dy > geometry.height) {
    throw ArgumentError('Invalid motion layout');
  }
  final foot = Offset(carrier.width / 2,carrier.height - padding);
  double ratio(double capacity, double extent) => extent == 0 ? double.infinity : capacity / extent;
  final fit = [ratio(foot.dx,anchor.dx),ratio(carrier.width-foot.dx,geometry.width-anchor.dx),
    ratio(foot.dy,anchor.dy),ratio(carrier.height-foot.dy,geometry.height-anchor.dy),
    ratio(carrier.width-2*padding,geometry.width),ratio(carrier.height-2*padding,geometry.height)]
    .reduce(math.min);
  if (!fit.isFinite || fit <= 0) throw ArgumentError('No usable envelope');
  final scale = math.min(requestedScale,fit);
  return Rect.fromLTWH(foot.dx-(flipped?geometry.width-anchor.dx:anchor.dx)*scale,
    foot.dy-anchor.dy*scale,geometry.width*scale,geometry.height*scale);
}
