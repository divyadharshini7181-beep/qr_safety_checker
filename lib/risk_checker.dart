enum RiskLevel { low, medium, high }

class RiskResult {
  final RiskLevel level;
  final List<String> reasons;
  RiskResult(this.level, this.reasons);
}

const shortDomains = [
  'bit.ly', 'tinyurl.com', 't.co', 'goo.gl', 'is.gd',
  'cutt.ly', 'rb.gy', 'scan.page', 'qrco.de',
];

RiskResult checkText(String text) {
  final reasons = <String>[];
  var score = 0;

  if (text.startsWith('upi://')) {
    final uri = Uri.tryParse(text);
    final name = uri?.queryParameters['pn'] ?? 'Unknown';
    final upiId = uri?.queryParameters['pa'] ?? 'Unknown';
    final amount = uri?.queryParameters['am'];
    reasons.add('UPI payment to: $name ($upiId)');
    if (amount != null) reasons.add('Amount: Rs. $amount');
    return RiskResult(RiskLevel.medium, reasons);
  }

  final uri = Uri.tryParse(text);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    return RiskResult(RiskLevel.low, ['This is plain text, not a link.']);
  }

  if (uri.scheme == 'http') {
    score += 2;
    reasons.add('Not secure (http), data can be seen by others.');
  }
  if (shortDomains.contains(uri.host)) {
    score += 2;
    reasons.add('Short link, real destination is hidden.');
  }
  if (RegExp(r'^\d+\.\d+\.\d+\.\d+$').hasMatch(uri.host)) {
    score += 3;
    reasons.add('Uses an IP address instead of a website name.');
  }
  if (uri.host.contains('xn--')) {
    score += 3;
    reasons.add('Look-alike characters in the domain name.');
  }

  if (reasons.isEmpty) reasons.add('No known risk found.');

  final level = score >= 4
      ? RiskLevel.high
      : score >= 2
          ? RiskLevel.medium
          : RiskLevel.low;
  return RiskResult(level, reasons);
}