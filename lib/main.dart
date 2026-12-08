import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:glass_liquid_navbar/glass_liquid_navbar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const LiquidGlassDemoApp());
}

class LiquidGlassDemoApp extends StatefulWidget {
  const LiquidGlassDemoApp({super.key});

  @override
  State<LiquidGlassDemoApp> createState() => _LiquidGlassDemoAppState();
}

class _LiquidGlassDemoAppState extends State<LiquidGlassDemoApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liquid Glass Navbar Demo',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF3F5FA),
        colorSchemeSeed: const Color(0xFF0063E1),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF06080D),
        colorSchemeSeed: const Color(0xFF0A84FF),
      ),
      home: _DemoHomePage(
        themeMode: _themeMode,
        onToggleTheme: () {
          setState(() {
            _themeMode =
                _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
          });
        },
      ),
    );
  }
}

class _DemoHomePage extends StatefulWidget {
  const _DemoHomePage({
    required this.themeMode,
    required this.onToggleTheme,
  });

  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  @override
  State<_DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<_DemoHomePage> {
  int _currentIndex = 0;
  int _alertBadge = 4;
  bool _showLabels = true;
  bool _enableShader = true;
  bool _enableDragScrub = true;

  static const _accents = [
    Color(0xFF0063E1),
    Color(0xFF059669),
    Color(0xFFE11D48),
    Color(0xFF7C3AED),
  ];

  List<LiquidNavItem> get _items => [
        const LiquidNavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          label: 'Home',
        ),
        const LiquidNavItem(
          icon: Icons.explore_outlined,
          activeIcon: Icons.explore_rounded,
          label: 'Explore',
        ),
        LiquidNavItem(
          icon: Icons.notifications_outlined,
          activeIcon: Icons.notifications_rounded,
          label: 'Alerts',
          badge: _alertBadge > 0 ? _alertBadge : null,
        ),
        const LiquidNavItem(
          icon: Icons.tune_outlined,
          activeIcon: Icons.tune_rounded,
          label: 'Controls',
          badge: 0,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color activeColor =
        isDark ? Colors.white : _accents[_currentIndex % _accents.length];

    final SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _HomeFeedTab(
              isDark: isDark,
              onToggleTheme: widget.onToggleTheme,
            ),
            _ExploreGalleryTab(
              isDark: isDark,
              onToggleTheme: widget.onToggleTheme,
            ),
            _AlertsTab(
              isDark: isDark,
              alertCount: _alertBadge,
              onClearBadge: () => setState(() => _alertBadge = 0),
              onBumpBadge: () => setState(() => _alertBadge += 1),
              onToggleTheme: widget.onToggleTheme,
            ),
            _ControlsTab(
              isDark: isDark,
              showLabels: _showLabels,
              enableShader: _enableShader,
              enableDragScrub: _enableDragScrub,
              onToggleTheme: widget.onToggleTheme,
              onChangedShowLabels: (v) => setState(() => _showLabels = v),
              onChangedEnableShader: (v) => setState(() => _enableShader = v),
              onChangedDragScrub: (v) => setState(() => _enableDragScrub = v),
            ),
          ],
        ),
        bottomNavigationBar: LiquidGlassNavbar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          activeColor: activeColor,
          showLabels: _showLabels,
          enableShader: _enableShader,
          enableDragScrub: _enableDragScrub,
          items: _items,
        ),
      ),
    );
  }
}

class _HomeFeedTab extends StatelessWidget {
  const _HomeFeedTab({
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  static const _stories = [
    (
      title: 'Pacific Coast',
      subtitle: 'Golden Hour Drive',
      c1: Color(0xFFFF6B6B),
      c2: Color(0xFFFFA94D),
      icon: Icons.wb_sunny_rounded,
      imageUrl: 'https://picsum.photos/seed/coast/600/400',
    ),
    (
      title: 'Alpine Ridge',
      subtitle: 'Highland Trails',
      c1: Color(0xFF0063E1),
      c2: Color(0xFF38BDF8),
      icon: Icons.landscape_rounded,
      imageUrl: 'https://picsum.photos/seed/alpine/600/400',
    ),
    (
      title: 'Kyoto Garden',
      subtitle: 'Autumn Pavilions',
      c1: Color(0xFF059669),
      c2: Color(0xFF34D399),
      icon: Icons.park_rounded,
      imageUrl: 'https://picsum.photos/seed/kyoto/600/400',
    ),
    (
      title: 'Neon Tokyo',
      subtitle: 'Midnight Streets',
      c1: Color(0xFF7C3AED),
      c2: Color(0xFFF43F5E),
      icon: Icons.nightlife_rounded,
      imageUrl: 'https://picsum.photos/seed/tokyo/600/400',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final double bottomClearance =
        MediaQuery.viewPaddingOf(context).bottom + 112;
    final Color titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final Color subColor = isDark ? Colors.white70 : const Color(0xFF475569);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 112,
          backgroundColor:
              (isDark ? const Color(0xFF06080D) : const Color(0xFFF3F5FA))
                  .withValues(alpha: 0.96),
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsets.only(left: 20, bottom: 14),
            title: Text(
              'Liquid Glass',
              style: TextStyle(
                color: titleColor,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Switch Theme',
              onPressed: onToggleTheme,
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: _ArtworkBanner(
              title: 'Snell Refraction & Spring Physics',
              subtitle:
                  'Scroll vibrant cards behind the capsule or drag horizontally across tabs.',
              c1: Color(0xFF0063E1),
              c2: Color(0xFF9333EA),
              c3: Color(0xFFEC4899),
              imageUrl: 'https://picsum.photos/seed/liquidhero/900/500',
              height: 200,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 158,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _stories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = _stories[index];
                return SizedBox(
                  width: 154,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _VisualBackdrop(
                          imageUrl: item.imageUrl,
                          c1: item.c1,
                          c2: item.c2,
                          icon: item.icon,
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Color(0xBA000000),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                item.subtitle,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            child: Text(
              'Scrollable Refraction Feed',
              style: TextStyle(
                color: titleColor,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomClearance),
          sliver: SliverList.builder(
            itemCount: 14,
            itemBuilder: (context, index) {
              final story = _stories[index % _stories.length];
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF121622) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.06),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 148,
                      width: double.infinity,
                      child: _VisualBackdrop(
                        imageUrl:
                            'https://picsum.photos/seed/card$index/800/420',
                        c1: story.c1,
                        c2: story.c2,
                        icon: story.icon,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [story.c1, story.c2],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(story.icon, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${story.title} · Story #${index + 1}',
                                  style: TextStyle(
                                    color: titleColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Watch colors & crisp edges refract through the floating glass bar below.',
                                  style: TextStyle(
                                    color: subColor,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ExploreGalleryTab extends StatelessWidget {
  const _ExploreGalleryTab({
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  static const _palettes = [
    (Color(0xFF0EA5E9), Color(0xFF2563EB), 'Ocean Mist', Icons.waves_rounded),
    (Color(0xFFF97316), Color(0xFFEF4444), 'Solar Flare', Icons.flare_rounded),
    (Color(0xFF10B981), Color(0xFF047857), 'Emerald Canopy', Icons.eco_rounded),
    (
      Color(0xFF8B5CF6),
      Color(0xFFEC4899),
      'Aurora Prism',
      Icons.auto_awesome_rounded
    ),
    (
      Color(0xFFEAB308),
      Color(0xFFEA580C),
      'Amber Dunes',
      Icons.terrain_rounded
    ),
    (
      Color(0xFF06B6D4),
      Color(0xFF6366F1),
      'Glacier Ice',
      Icons.ac_unit_rounded
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final double bottomClearance =
        MediaQuery.viewPaddingOf(context).bottom + 112;
    final Color titleColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor:
              (isDark ? const Color(0xFF06080D) : const Color(0xFFF3F5FA))
                  .withValues(alpha: 0.96),
          title: Text(
            'Explore',
            style: TextStyle(color: titleColor, fontWeight: FontWeight.w800),
          ),
          actions: [
            IconButton(
              onPressed: onToggleTheme,
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottomClearance),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.84,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              final item = _palettes[index % _palettes.length];
              return ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _VisualBackdrop(
                      imageUrl:
                          'https://picsum.photos/seed/explore$index/500/600',
                      c1: item.$1,
                      c2: item.$2,
                      icon: item.$4,
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xBF000000)],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$3,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            'Collection #${index + 1}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AlertsTab extends StatelessWidget {
  const _AlertsTab({
    required this.isDark,
    required this.alertCount,
    required this.onClearBadge,
    required this.onBumpBadge,
    required this.onToggleTheme,
  });

  final bool isDark;
  final int alertCount;
  final VoidCallback onClearBadge;
  final VoidCallback onBumpBadge;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final double bottomClearance =
        MediaQuery.viewPaddingOf(context).bottom + 112;
    final Color titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final Color subColor = isDark ? Colors.white70 : const Color(0xFF475569);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor:
              (isDark ? const Color(0xFF06080D) : const Color(0xFFF3F5FA))
                  .withValues(alpha: 0.96),
          title: Text(
            'Alerts ($alertCount)',
            style: TextStyle(color: titleColor, fontWeight: FontWeight.w800),
          ),
          actions: [
            TextButton(
              onPressed: onBumpBadge,
              child: const Text('+1 Badge'),
            ),
            TextButton(
              onPressed: onClearBadge,
              child: const Text('Clear'),
            ),
            IconButton(
              onPressed: onToggleTheme,
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottomClearance),
          sliver: SliverList.builder(
            itemCount: 14,
            itemBuilder: (context, index) {
              final bool unread = index < alertCount;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF121622) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: unread
                        ? const Color(0xFF0063E1).withValues(alpha: 0.35)
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.05)),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: unread
                          ? const Color(0xFFE11D48)
                          : const Color(0xFF0063E1),
                      child: Icon(
                        unread
                            ? Icons.notifications_active_rounded
                            : Icons.check_circle_outline_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unread
                                ? 'New Liquid Glass Update #${index + 1}'
                                : 'Archived Activity #${index + 1}',
                            style: TextStyle(
                              color: titleColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Spring simulation settled cleanly · 2m ago',
                            style: TextStyle(color: subColor, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ControlsTab extends StatelessWidget {
  const _ControlsTab({
    required this.isDark,
    required this.showLabels,
    required this.enableShader,
    required this.enableDragScrub,
    required this.onToggleTheme,
    required this.onChangedShowLabels,
    required this.onChangedEnableShader,
    required this.onChangedDragScrub,
  });

  final bool isDark;
  final bool showLabels;
  final bool enableShader;
  final bool enableDragScrub;
  final VoidCallback onToggleTheme;
  final ValueChanged<bool> onChangedShowLabels;
  final ValueChanged<bool> onChangedEnableShader;
  final ValueChanged<bool> onChangedDragScrub;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final double bottomClearance = media.viewPadding.bottom + 112;
    final Color titleColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor:
              (isDark ? const Color(0xFF06080D) : const Color(0xFFF3F5FA))
                  .withValues(alpha: 0.96),
          title: Text(
            'Navbar Controls',
            style: TextStyle(color: titleColor, fontWeight: FontWeight.w800),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottomClearance),
          sliver: SliverList.list(
            children: [
              SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle:
                    const Text('Switch between light and dark crystal glass'),
                value: isDark,
                onChanged: (_) => onToggleTheme(),
              ),
              SwitchListTile(
                title: const Text('Show Tab Labels'),
                subtitle: const Text('Display text labels beneath icons'),
                value: showLabels,
                onChanged: onChangedShowLabels,
              ),
              SwitchListTile(
                title: const Text('Refraction Fragment Shader'),
                subtitle: const Text(
                  'Snell refraction + dispersion (falls back to blur when off)',
                ),
                value: enableShader,
                onChanged: onChangedEnableShader,
              ),
              SwitchListTile(
                title: const Text('Horizontal Drag-to-Scrub'),
                subtitle:
                    const Text('Slide across the capsule with throw physics'),
                value: enableDragScrub,
                onChanged: onChangedDragScrub,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Live Safe Area Insets',
                        style: TextStyle(
                          color: titleColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'viewPadding: ${media.viewPadding}\n'
                        'padding: ${media.padding}\n'
                        'size: ${media.size.width.toStringAsFixed(0)} x '
                        '${media.size.height.toStringAsFixed(0)}',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArtworkBanner extends StatelessWidget {
  const _ArtworkBanner({
    required this.title,
    required this.subtitle,
    required this.c1,
    required this.c2,
    required this.c3,
    required this.imageUrl,
    required this.height,
  });

  final String title;
  final String subtitle;
  final Color c1;
  final Color c2;
  final Color c3;
  final String imageUrl;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _VisualBackdrop(
              imageUrl: imageUrl,
              c1: c1,
              c2: c2,
              c3: c3,
              icon: Icons.water_drop_rounded,
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x18000000), Color(0xC8000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisualBackdrop extends StatelessWidget {
  const _VisualBackdrop({
    required this.imageUrl,
    required this.c1,
    required this.c2,
    required this.icon,
    this.c3,
  });

  final String imageUrl;
  final Color c1;
  final Color c2;
  final Color? c3;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final Widget proceduralArtwork = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: c3 != null ? [c1, c2, c3!] : [c1, c2],
        ),
      ),
      child: CustomPaint(
        painter: _ArtWavePainter(),
        child: Center(
          child: Icon(
            icon,
            size: 52,
            color: Colors.white.withValues(alpha: 0.35),
          ),
        ),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        proceduralArtwork,
        Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) return child;
            return AnimatedOpacity(
              opacity: frame == null ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 280),
              child: child,
            );
          },
        ),
      ],
    );
  }
}

class _ArtWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14);
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.24),
      size.shortestSide * 0.34,
      circlePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.16, size.height * 0.78),
      size.shortestSide * 0.26,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
