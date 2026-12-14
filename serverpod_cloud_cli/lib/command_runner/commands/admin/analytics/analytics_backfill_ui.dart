import 'package:serverpod_cloud_cli/util/output/output.dart';

/// Prints a row for each call of the analytics backfill: the internal events
/// it processed per source, the analytics events the analytics system
/// dropped, and whether the backfill is done, busy, or must wait.
class AnalyticsBackfillTextUi extends OutputWidget {
  const AnalyticsBackfillTextUi();

  @override
  OutputWidget build(final OutputContext context) {
    return FormattedStreamTableWidget(
      formatter: TextTableOutputFormatter<Map<String, Object?>>(
        columns: [
          TableColumnFormatter.forKey('Call', key: 'call'),
          TableColumnFormatter.forKey('Owners', key: 'owners'),
          TableColumnFormatter.forKey(
            'Project lifecycle',
            key: 'project-lifecycle',
          ),
          TableColumnFormatter.forKey('Owner', key: 'owner'),
          TableColumnFormatter.forKey('Subscription', key: 'subscription'),
          TableColumnFormatter.forKey('Deploy', key: 'deploy'),
          TableColumnFormatter.forKey('Dropped', key: 'dropped'),
          TableColumnFormatter.forKey('Done', key: 'done'),
          TableColumnFormatter.forKey('Busy', key: 'busy'),
          TableColumnFormatter.forKey('Wait (s)', key: 'waitSeconds'),
        ],
        utc: true,
      ),
      columnMinWidths: const [4, 6, 17, 5, 12, 6, 7, 4, 4, 8],
      footerLines: (count) => ['-- $count calls --'],
    );
  }
}
