import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pagination_grid_view/pagination_grid_view.dart';

void main() {
  group('PaginationGridView', () {
    testWidgets('renders items correctly', (tester) async {
      final items = ['Item 1', 'Item 2', 'Item 3', 'Item 4'];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PaginationGridView<String>(
              items: items,
              onLoadMore: () async {},
              itemBuilder: (context, item, index) => Text(item),
              crossAxisCount: 2,
              hasMoreData: false,
            ),
          ),
        ),
      );

      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
      expect(find.text('Item 3'), findsOneWidget);
      expect(find.text('Item 4'), findsOneWidget);
    });

    testWidgets('shows empty widget when no items', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PaginationGridView<String>(
              items: const [],
              onLoadMore: () async {},
              itemBuilder: (context, item, index) => Text(item),
              crossAxisCount: 2,
              hasMoreData: false,
              emptyWidget: const Text('Empty State'),
            ),
          ),
        ),
      );

      expect(find.text('Empty State'), findsOneWidget);
    });

    testWidgets('shows loading indicator when loading', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PaginationGridView<String>(
              items: const [],
              onLoadMore: () async {},
              itemBuilder: (context, item, index) => Text(item),
              crossAxisCount: 2,
              hasMoreData: false,
              isLoading: true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
