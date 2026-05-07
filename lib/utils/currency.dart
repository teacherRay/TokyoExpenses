const double jpyToNzdRate = 0.0117;

String formatNzdFromJpy(double jpy) {
  return 'NZ\$${(jpy * jpyToNzdRate).toStringAsFixed(2)}';
}
