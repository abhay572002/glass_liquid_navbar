import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_liquid_navbar/glass_liquid_navbar.dart';

void main() {
  const sampleItems = [
    LiquidNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    LiquidNavItem(
      icon: Icons.search_rounded,
      label: 'Explore',
    ),
    LiquidNavItem(
      icon: Icons.notifications_outlined,
      activeIcon: Icons.notifications_rounded,
      label: 'Alerts',
      badge: 5,
    ),
    LiquidNavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
      badge: 0,
    ),
  ];

  Widget buildHarness({
    required WidgetTester tester,
    required int initialIndex,
    ValueChanged<int>? onTap,
    MediaQueryData? mediaQuery,
    Brightness brightness = Brightness.light,
    bool isFullWidth = false,
    bool showLabels = true,
    bool enableDragScrub = true,
    bool enableShader = true,
    List<LiquidNavItem> items = sampleItems,
    Widget? fab,
  }) {
    if (mediaQuery != null) {
      tester.view.physicalSize = mediaQuery.size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    int currentIdx = initialIndex;
    return MaterialApp(
      theme: ThemeData(brightness: brightness, useMaterial3: true),
      home: StatefulBuilder(
        builder: (context, setInnerState) {
          final scaffold = Scaffold(
            extendBody: true,
            floatingActionButton: fab,
            body: const SizedBox.expand(),
            bottomNavigationBar: LiquidGlassNavbar(
              currentIndex: currentIdx,
              items: items,
              isFullWidth: isFullWidth,
              showLabels: showLabels,
              enableDragScrub: enableDragScrub,
              enableShader: enableShader,
              onTap: (value) {
                setInnerState(() => currentIdx = value);
                onTap?.call(value);
              },
            ),
          );

          if (mediaQuery != null) {
            return MediaQuery(data: mediaQuery, child: scaffold);
          }
          return scaffold;
        },
      ),
    );
  }

  testWidgets(
    'Renders items, handles rapid mid-spring taps, and triggers onTap',
    (WidgetTester tester) async {
      int? lastTapped;

      await tester.pumpWidget(
        buildHarness(
          tester: tester,
          initialIndex: 0,
          onTap: (i) => lastTapped = i,
          mediaQuery: const MediaQueryData(
            size: Size(390, 844),
            viewPadding: EdgeInsets.only(bottom: 34),
            padding: EdgeInsets.only(bottom: 34),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);

      // Tap Explore (0 -> 1), then interrupt mid-spring to Profile (1 -> 3)
      await tester.tap(find.text('Explore'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(lastTapped, 3);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Horizontal drag-to-scrub selects target tab and can be disabled',
    (WidgetTester tester) async {
      int? lastTapped;

      await tester.pumpWidget(
        buildHarness(
          tester: tester,
          initialIndex: 0,
          onTap: (i) => lastTapped = i,
          mediaQuery: const MediaQueryData(
            size: Size(390, 844),
            viewPadding: EdgeInsets.only(bottom: 34),
            padding: EdgeInsets.only(bottom: 34),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scrub from left (Home) to right across capsule
      final Offset start = tester.getCenter(find.text('Home'));
      await tester.dragFrom(start, const Offset(220, 0));
      await tester.pumpAndSettle();

      expect(lastTapped, isNotNull);
      expect(lastTapped, inInclusiveRange(1, 3));

      // Verify enableDragScrub: false ignores horizontal drag
      lastTapped = null;
      await tester.pumpWidget(
        buildHarness(
          tester: tester,
          initialIndex: 0,
          enableDragScrub: false,
          onTap: (i) => lastTapped = i,
          mediaQuery: const MediaQueryData(
            size: Size(390, 844),
            viewPadding: EdgeInsets.only(bottom: 34),
            padding: EdgeInsets.only(bottom: 34),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.dragFrom(
        tester.getCenter(find.text('Home')),
        const Offset(220, 0),
      );
      await tester.pumpAndSettle();

      expect(lastTapped, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Floating mode clears bottom safe area, keyboard viewInsets, horizontal cutouts, and FAB',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildHarness(
          tester: tester,
          initialIndex: 0,
          fab: FloatingActionButton(
            onPressed: () {},
            child: const Icon(Icons.add),
          ),
          mediaQuery: const MediaQueryData(
            size: Size(844, 390),
            viewPadding: EdgeInsets.only(left: 44, right: 44, bottom: 21),
            padding: EdgeInsets.only(left: 44, right: 44, bottom: 0),
            viewInsets: EdgeInsets.only(bottom: 120),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Rect capsuleRect = tester.getRect(find.byType(BackdropFilter));
      final Rect fabRect = tester.getRect(find.byType(FloatingActionButton));

      expect(capsuleRect.left, greaterThanOrEqualTo(44));
      expect(capsuleRect.right, lessThanOrEqualTo(844 - 44));
      expect(capsuleRect.bottom, lessThanOrEqualTo(390 - 21));
      expect(fabRect.bottom, lessThanOrEqualTo(capsuleRect.top));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Full-width mode docks to bottom edge while keeping labels above safe area',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildHarness(
          tester: tester,
          initialIndex: 1,
          isFullWidth: true,
          brightness: Brightness.dark,
          mediaQuery: const MediaQueryData(
            size: Size(390, 844),
            viewPadding: EdgeInsets.only(bottom: 34),
            padding: EdgeInsets.only(bottom: 34),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Rect barRect = tester.getRect(find.byType(BackdropFilter));
      final Rect labelRect = tester.getRect(find.text('Home'));

      expect(barRect.left, 0);
      expect(barRect.right, 390);
      expect(barRect.bottom, 844);
      expect(labelRect.bottom, lessThanOrEqualTo(844 - 34));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Long 5-tab labels maintain horizontal clearance inside rounded ends',
    (WidgetTester tester) async {
      const longItems = [
        LiquidNavItem(icon: Icons.dashboard_rounded, label: 'Dashboard'),
        LiquidNavItem(icon: Icons.storefront_rounded, label: 'Catalog'),
        LiquidNavItem(
            icon: Icons.verified_user_rounded, label: 'Verifications'),
        LiquidNavItem(icon: Icons.groups_rounded, label: 'Directory'),
        LiquidNavItem(
            icon: Icons.workspace_premium_rounded, label: 'Memberships'),
      ];

      await tester.pumpWidget(
        buildHarness(
          tester: tester,
          initialIndex: 0,
          items: longItems,
          brightness: Brightness.dark,
          mediaQuery: const MediaQueryData(
            size: Size(360, 800),
            viewPadding: EdgeInsets.only(bottom: 24),
            padding: EdgeInsets.only(bottom: 24),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Rect capsuleRect = tester.getRect(find.byType(BackdropFilter));
      final Rect firstRect = tester.getRect(find.text('Dashboard'));
      final Rect lastRect = tester.getRect(find.text('Memberships'));

      expect(firstRect.left, greaterThanOrEqualTo(capsuleRect.left + 8));
      expect(lastRect.right, lessThanOrEqualTo(capsuleRect.right - 8));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Supports badges (99+ cap), customIcon, showLabels: false, reduced motion, and tight bounds',
    (WidgetTester tester) async {
      const items = [
        LiquidNavItem(
          customIcon: Icon(Icons.bolt_rounded),
          label: 'Fast',
          badge: 120,
        ),
        LiquidNavItem(
          icon: Icons.star_rounded,
          label: 'Saved',
        ),
      ];

      await tester.pumpWidget(
        buildHarness(
          tester: tester,
          initialIndex: 0,
          items: items,
          showLabels: false,
          enableShader: false,
          mediaQuery: const MediaQueryData(
            size: Size(390, 844),
            disableAnimations: true,
            viewPadding: EdgeInsets.only(bottom: 20),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('99+'), findsOneWidget);
      expect(find.text('Fast'), findsNothing);

      // Tight constraints should collapse safely without overflow
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 60,
                height: 40,
                child: LiquidGlassNavbar(
                  currentIndex: 0,
                  items: items,
                  onTap: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
