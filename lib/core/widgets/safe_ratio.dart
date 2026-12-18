/// A number a progress bar can take: always between 0 and 1, never NaN or
/// Infinity.
///
/// Screens feed progress bars from counts that can legitimately be zero — a new
/// company has no deals, no losses, no signups yet — and `0 / 0` is NaN, which
/// makes `LinearProgressIndicator` assert and takes the whole screen down.
double safeRatio(num part, num whole) {
  final double p = part.toDouble();
  final double w = whole.toDouble();
  if (!p.isFinite || !w.isFinite || w <= 0) return 0;
  return (p / w).clamp(0.0, 1.0);
}

/// Same, for a value that is already a share.
double safeShare(num value) {
  final double v = value.toDouble();
  if (!v.isFinite) return 0;
  return v.clamp(0.0, 1.0);
}
