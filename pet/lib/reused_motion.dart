// Adapted from eSheep MotionTrack.cs (MIT, Adriano Petrucci, 2016).
// Upstream b97589d30667ef50b23ab0e1f3d7d704a5c082df.
// Full notice distributed by prepare.py.
import 'dart:math' as math;
import 'dart:ui';

class MotionTrack {
  Offset _from = Offset.zero, _to = Offset.zero;
  double _started = 0, _duration = 0;
  bool initialized = false;
  void reset(Offset position, double now) {
    _from = _to = position;
    _started = now;
    _duration = 0;
    initialized = true;
  }
  Offset sample(double now) {
    final t = _duration <= 0 ? 1.0 :
      ((now - _started) / _duration).clamp(0.0, 1.0).toDouble();
    return _from + (_to - _from) * t;
  }
  void moveTo(Offset position, double now, double milliseconds) {
    if (!initialized) { reset(position, now); return; }
    _from = sample(now);
    _to = position;
    _started = now;
    _duration = math.max(1.0, milliseconds);
  }
  bool isMoving(double now) =>
    initialized && now < _started + _duration && _from != _to;
  void follow(double oldLeft, double newLeft, double ratio, double dy) {
    Offset transform(Offset p) => Offset(newLeft + (p.dx - oldLeft) * ratio, p.dy + dy);
    _from = transform(_from);
    _to = transform(_to);
  }
}

class DragVelocity {
  final _samples = <(double, Offset)>[];
  void reset(Offset p, double now) { _samples.clear(); add(p, now); }
  void add(Offset p, double now) {
    if (_samples.isNotEmpty && now <= _samples.last.$1) return;
    _samples.add((now,p));
    while (_samples.length > 2 && _samples[1].$1 <= now - 80) {
      _samples.removeAt(0);
    }
  }
  Offset tossForce(double now) {
    if (_samples.length < 2) return Offset.zero;
    final first = _samples.first, last = _samples.last;
    final elapsed = last.$1 - first.$1;
    if (elapsed < 8 || now - last.$1 > 80) return Offset.zero;
    return (last.$2 - first.$2) * (10 / elapsed);
  }
}
