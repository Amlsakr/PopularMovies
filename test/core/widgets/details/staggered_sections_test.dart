import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/details/staggered_sections.dart';
import 'package:popular_movies/core/widgets/entrance.dart';

void main() {
  Widget wrap(Widget child, {bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  testWidgets('skips hidden sections and applies gap order and stable keys', (
    tester,
  ) async {
    late double defaultGap;

    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) {
            defaultGap = context.dimens.dim16;
            return const StaggeredSections(
              sections: [
                DetailsSection(id: 'first', child: Text('First')),
                DetailsSection(
                  id: 'hidden',
                  visible: false,
                  gapBefore: 99,
                  child: Text('Hidden'),
                ),
                DetailsSection(
                  id: 'second',
                  gapBefore: 24,
                  child: Text('Second'),
                ),
              ],
            );
          },
        ),
        disableAnimations: true,
      ),
    );

    expect(find.text('First'), findsOneWidget);
    expect(find.text('Hidden'), findsNothing);
    expect(find.text('Second'), findsOneWidget);

    final column = tester.widget<Column>(
      find.descendant(
        of: find.byType(StaggeredSections),
        matching: find.byType(Column),
      ),
    );

    expect(column.children, hasLength(4));
    expect((column.children[0] as SizedBox).height, defaultGap);
    final firstEntrance = column.children[1] as Entrance;
    expect(firstEntrance.key, const ValueKey<String>('first'));
    expect(firstEntrance.delay, AppConstants.entranceStep);
    expect(firstEntrance.offset, AppConstants.detailsEntranceOffset);

    expect((column.children[2] as SizedBox).height, 24);
    final secondEntrance = column.children[3] as Entrance;
    expect(secondEntrance.key, const ValueKey<String>('second'));
    expect(secondEntrance.delay, AppConstants.entranceStep * 2);
    expect(secondEntrance.offset, AppConstants.detailsEntranceOffset);
  });

  testWidgets('disables Entrance animation when reduce-motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const StaggeredSections(
          sections: [DetailsSection(id: 'only', child: Text('Only'))],
        ),
        disableAnimations: true,
      ),
    );

    expect(find.text('Only'), findsOneWidget);
    expect(find.byType(Animate), findsNothing);
  });

  testWidgets('wraps children in Animate when reduce-motion is disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const StaggeredSections(
          sections: [DetailsSection(id: 'only', child: Text('Only'))],
        ),
        disableAnimations: false,
      ),
    );

    expect(find.byType(Animate), findsOneWidget);

    await tester.pumpAndSettle();
  });
}
