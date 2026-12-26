import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_pull_to_refresh_ce/liquid_pull_to_refresh.dart';

class _Tracker extends StatefulWidget {
  const _Tracker({required this.onDeactivate});
  final VoidCallback onDeactivate;
  @override
  State<_Tracker> createState() => _TrackerState();
}

class _TrackerState extends State<_Tracker> {
  @override
  void deactivate() {
    widget.onDeactivate();
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => ListView(
        children: List.generate(
            30, (i) => SizedBox(height: 50, child: Text('item $i'))),
      );
}

void main() {
  testWidgets('touching the list at the top does not re-parent the child',
      (tester) async {
    var deactivated = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: LiquidPullToRefresh(
          onRefresh: () async {},
          child: _Tracker(onDeactivate: () => deactivated++),
        ),
      ),
    ));
    final gesture = await tester.startGesture(tester.getCenter(find.text('item 2')));
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(deactivated, 0);
  });

  testWidgets('pull to refresh still calls onRefresh', (tester) async {
    var refreshed = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: LiquidPullToRefresh(
          onRefresh: () async => refreshed++,
          child: ListView(
            children: List.generate(
                30, (i) => SizedBox(height: 50, child: Text('item $i'))),
          ),
        ),
      ),
    ));
    await tester.fling(find.text('item 2'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(refreshed, 1);
  });

  testWidgets('enabled: false turns pulling off', (tester) async {
    var refreshed = 0;
    Widget app(bool enabled) => MaterialApp(
          home: Scaffold(
            body: LiquidPullToRefresh(
              enabled: enabled,
              onRefresh: () async => refreshed++,
              child: ListView(
                children: List.generate(
                    30, (i) => SizedBox(height: 50, child: Text('item $i'))),
              ),
            ),
          ),
        );
    await tester.pumpWidget(app(false));
    await tester.fling(find.text('item 2'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(refreshed, 0);

    await tester.pumpWidget(app(true));
    await tester.fling(find.text('item 2'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(refreshed, 1);
  });
}
