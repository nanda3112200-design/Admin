import 'package:flutter/material.dart';

import '../../presentation/notifications/admin_notification_screen.dart';

class AdminScaffold extends StatefulWidget {
  final Widget child;
  final String title;
  const AdminScaffold({Key? key, required this.child, this.title = 'Admin'}) : super(key: key);

  @override
  State<AdminScaffold> createState() => _AdminScaffoldState();
}

class _AdminScaffoldState extends State<AdminScaffold> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [Text(widget.title), const SizedBox(width: 12), const _Breadcrumb()]),
        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminNotificationScreen()))),
          PopupMenuButton<String>(onSelected: (v) { if (v == 'logout') {/* TODO logout */} }, itemBuilder: (_) => [const PopupMenuItem(value: 'profile', child: Text('Profile')), const PopupMenuItem(value: 'logout', child: Text('Logout'))]),
        ],
      ),
      drawer: isMobile ? Drawer(child: _buildSidebar()) : null,
      body: Row(children: [
        if (!isMobile)
          AnimatedContainer(duration: const Duration(milliseconds: 200), width: _collapsed ? 72 : 220, child: _buildSidebar()),
        Expanded(child: Column(children: [Expanded(child: widget.child)])),
      ]),
      floatingActionButton: isMobile ? FloatingActionButton(child: const Icon(Icons.menu), onPressed: () => setState(() => _collapsed = !_collapsed)) : null,
    );
  }

  Widget _buildSidebar() {
    return Container(
      color: Colors.grey.shade100,
      child: ListView(padding: EdgeInsets.zero, children: [
        DrawerHeader(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [Text('Admin Name', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text('Role: Admin')])),
        ListTile(leading: const Icon(Icons.dashboard), title: const Text('Dashboard'), onTap: () {/* navigate */}),
        ListTile(leading: const Icon(Icons.message), title: const Text('Tickets'), onTap: () {/* navigate */}),
        ListTile(leading: const Icon(Icons.notifications), title: const Text('Notifications'), onTap: () {/* navigate */}),
        ListTile(leading: const Icon(Icons.schedule), title: const Text('Cron'), onTap: () {/* navigate */}),
        ListTile(leading: const Icon(Icons.history), title: const Text('Audit Trail'), onTap: () {/* navigate */}),
        ListTile(leading: const Icon(Icons.settings), title: const Text('Config'), onTap: () {/* navigate */}),
      ]),
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Simple breadcrumb placeholder
    return Row(children: const [Text('Home / Admin', style: TextStyle(fontSize: 12, color: Colors.white70))]);
  }
}
