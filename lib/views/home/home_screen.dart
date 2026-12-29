import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../chat/chat_pane.dart';
import 'widgets/workspace_sidebar.dart';

/// Responsive Slack-like workspace shell.
///
/// Displays a persistent sidebar on wide screens (>= 768px) and a slide-out
/// navigation drawer on compact mobile screens.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= AppConstants.desktopBreakpoint;

        if (isWide) {
          return const Scaffold(
            body: Row(
              children: [
                WorkspaceSidebar(),
                Expanded(child: ChatPane()),
              ],
            ),
          );
        }

        return Scaffold(
          key: _scaffoldKey,
          drawer: Drawer(
            width: AppConstants.sidebarWidth,
            shape: const RoundedRectangleBorder(),
            child: WorkspaceSidebar(
              onConversationSelected: () {
                if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
          body: SafeArea(
            child: ChatPane(
              showMenuButton: true,
              onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
          ),
        );
      },
    );
  }
}
