import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/ui/features/stats/summary_image.dart';

void main() {
  testWidgets('captures a rendered summary as PNG bytes', (tester) async {
    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: boundaryKey,
            child: const SizedBox(
              width: 120,
              height: 80,
              child: ColoredBox(color: Colors.blue),
            ),
          ),
        ),
      ),
    );

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final pngBytes = await tester.runAsync(
      () => captureSummaryPng(boundary, pixelRatio: 1),
    );

    expect(pngBytes, isNotNull);
    expect(pngBytes!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
  });
}
