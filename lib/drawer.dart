import 'package:flutter/material.dart';

class Drawerdemo extends StatelessWidget {
  const Drawerdemo({super.key});

  void _goHome(BuildContext context) {
    Navigator.pop(context);
    Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
  }

  void _go(BuildContext context, String route) {
    Navigator.pop(context);
    if (ModalRoute.of(context)?.settings.name != route) {
      Navigator.pushNamed(context, route);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout')),
        ],
      ),
    );
    if (ok == true) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            child: Text('Blood Bank',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          ListTile(leading: const Icon(Icons.home),        title: const Text('Home'),     onTap: () => _goHome(context)),
          ListTile(leading: const Icon(Icons.person),      title: const Text('Profile'),  onTap: () => _go(context, '/profile')),
          ListTile(leading: const Icon(Icons.bloodtype),   title: const Text('Donors'),   onTap: () => _go(context, '/donate')),
          ListTile(leading: const Icon(Icons.request_page),title: const Text('Requests'), onTap: () => _go(context, '/request')),
          ListTile(leading: const Icon(Icons.schedule),    title: const Text('Schedule'), onTap: () => _go(context, '/schedule')),
          ListTile(leading: const Icon(Icons.settings),    title: const Text('Settings'), onTap: () => _go(context, '/settings')),
          const Divider(),
          ListTile(leading: const Icon(Icons.logout),      title: const Text('Logout'),   onTap: () => _confirmLogout(context)),
        ],
      ),
    );
  }
}
