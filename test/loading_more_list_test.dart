import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loading_more_list/loading_more_list.dart';

class _PagedSource extends LoadingMoreBase<int> {
  int loads = 0;

  @override
  bool get hasMore => loads < 2;

  @override
  Future<bool> loadData([bool isLoadMoreAction = false]) async {
    loads++;
    if (!isLoadMoreAction) {
      clear();
      add(1);
    } else {
      add(2);
    }
    return true;
  }
}

void main() {
  testWidgets('refreshes, appends a page and shows the end of the list',
      (WidgetTester tester) async {
    final _PagedSource source = _PagedSource();
    addTearDown(source.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoadingMoreList<int>(
            ListConfig<int>(
              sourceList: source,
              autoLoadMore: false,
              itemBuilder: (BuildContext context, int item, int index) =>
                  Text('Item $item'),
              indicatorBuilder:
                  (BuildContext context, IndicatorStatus status) =>
                      Text(status.toString()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(source.loads, 1);
    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 2'), findsNothing);
    expect(find.text(IndicatorStatus.loadingMoreBusying.toString()),
        findsOneWidget);

    expect(await source.loadMore(), isTrue);
    await tester.pumpAndSettle();

    expect(source.loads, 2);
    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 2'), findsOneWidget);
    expect(find.text(IndicatorStatus.noMoreLoad.toString()), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
