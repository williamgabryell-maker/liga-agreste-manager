import 'package:flutter/material.dart';

import '../../../../core/ui/appbar/la_app_bar.dart';
import '../../../../core/ui/theme/app_colors.dart';
import 'side_menu.dart';

class HomeLayout extends StatelessWidget {
  const HomeLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const LaAppBar(title: 'Dashboard'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SideMenu(),
              const SizedBox(width: 24),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
