import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reorderables/reorderables.dart';

/// Two children, each with a text and a button that has its own semantics
/// container.
Widget _wrap({bool? mergeChildSemantics}) {
  Widget child(int i) => SizedBox(
        key: ValueKey(i),
        width: 200,
        height: 100,
        child: Column(
          children: [
            Text('Child $i'),
            Semantics(
              container: true,
              button: true,
              label: 'Menu $i',
              onTap: () {},
              child: const SizedBox(width: 40, height: 40),
            ),
          ],
        ),
      );
  final children = [child(0), child(1)];
  void onReorder(int oldIndex, int newIndex) {}
  return MaterialApp(
    home: Scaffold(
      body: mergeChildSemantics == null
          ? ReorderableWrap(onReorder: onReorder, children: children)
          : ReorderableWrap(
              mergeChildSemantics: mergeChildSemantics,
              onReorder: onReorder,
              children: children,
            ),
    ),
  );
}

void main() {
  testWidgets('merges everything inside a child into one node by default',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap());

    final text = tester.getSemantics(find.text('Child 0'));
    final button = tester.getSemantics(find.bySemanticsLabel('Menu 0'));
    expect(button.id, text.id);
    expect(text.getSemanticsData().hasAction(SemanticsAction.customAction),
        isTrue);
    handle.dispose();
  });

  testWidgets(
      'keeps the nodes inside a child and the move actions when mergeChildSemantics is false',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(mergeChildSemantics: false));

    final text = tester.getSemantics(find.text('Child 0'));
    final button = tester.getSemantics(find.bySemanticsLabel('Menu 0'));
    expect(button.id, isNot(text.id));
    expect(button.isMergedIntoParent, isFalse);
    expect(button.label, 'Menu 0');
    expect(button.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(text.getSemanticsData().hasAction(SemanticsAction.customAction),
        isTrue);
    handle.dispose();
  });
}
