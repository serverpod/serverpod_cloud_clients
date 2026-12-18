import 'package:serverpod_cloud_cli/util/output/output.dart';

/// Prints a row for each call that recorded subscription ends: the ends it
/// recorded, published, and failed to record, and the ones that remain.
class SubscriptionEndsTextUi extends OutputWidget {
  const SubscriptionEndsTextUi();

  @override
  OutputWidget build(final OutputContext context) {
    return FormattedStreamTableWidget(
      formatter: TextTableOutputFormatter<Map<String, Object?>>(
        columns: [
          TableColumnFormatter.forKey('Call', key: 'call'),
          TableColumnFormatter.forKey('Recorded', key: 'recorded'),
          TableColumnFormatter.forKey('Published', key: 'published'),
          TableColumnFormatter.forKey('Failed', key: 'failed'),
          TableColumnFormatter.forKey('Remaining', key: 'remaining'),
        ],
        utc: true,
      ),
      columnMinWidths: const [4, 8, 9, 6, 9],
      footerLines: (count) => ['-- $count calls --'],
    );
  }
}
