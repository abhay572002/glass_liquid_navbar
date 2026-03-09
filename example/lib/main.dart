import 'package:flutter/material.dart';
import 'package:glass_liquid_navbar/glass_liquid_navbar.dart';

void main() => runApp(const LiquidGlassDemo());

class LiquidGlassDemo extends StatelessWidget {
  const LiquidGlassDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liquid Glass Navbar Demo',
      debugShowCheckedModeBanner: false,
      // Force a theme or use system
      themeMode: ThemeMode.system, 
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F2F7),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const _DemoPage(),
    );
  }
}

class _DemoPage extends StatefulWidget {
  const _DemoPage();

  @override
  State<_DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<_DemoPage> {
  int _currentIndex = 0;
  bool _isFullWidth = false; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _PageContent(index: _currentIndex),
      bottomNavigationBar: LiquidGlassNavbar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        isFullWidth: _isFullWidth,
        showLabels: true,
        // No explicit theme passed -> Auto-detects Light/Dark from context
        items: const [
          LiquidNavItem(
            icon: Icons.home_rounded,
            label: 'Home',
          ),
          LiquidNavItem(
            icon: Icons.search_rounded,
            label: 'Search',
          ),
          LiquidNavItem(
            icon: Icons.add_rounded,
            label: 'New',
          ),
          LiquidNavItem(
            icon: Icons.radio_rounded,
            label: 'Radio',
          ),
          LiquidNavItem(
            icon: Icons.library_music_rounded,
            label: 'Library',
          ),
        ],
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.pink,
      Colors.purple
    ][index];

    return Container(
      color: isDark ? Colors.black : const Color(0xFFF2F2F7),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 80, 20, 120),
        itemCount: 20,
        itemBuilder: (context, i) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            height: 100,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(20),
              leading: Icon(Icons.star_rounded, color: color, size: 32),
              title: Text('List Item #$i', 
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold
                )),
              subtitle: Text('Scroll to see glass transparency',
                style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
            ),
          );
        },
      ),
    );
  }
}
