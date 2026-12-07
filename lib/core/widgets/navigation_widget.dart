import 'package:flutter/material.dart';
import 'package:uber/core/widgets/bottom_nav_bar.dart';

class NavigationWidget extends StatefulWidget {
  const NavigationWidget({
    super.key,
    required this.screens,
    required this.items,
  });
  final List<Widget> screens;
  final List<BottomNavItem> items;
  @override
  State<NavigationWidget> createState() => _NavigationWidgetState();
}

class _NavigationWidgetState extends State<NavigationWidget> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xff161616),

      // Each screen handles its own SafeArea, so the system padding is
      // left alone here. Removing it used to push the top bar under the
      // notch on phones with a camera cutout.
      body: widget.screens[currentIndex],

      bottomNavigationBar: FloatingBottomNavBar(
        items: widget.items,
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
