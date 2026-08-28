import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/providers.dart';
import '../ride/ride_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _joinController = TextEditingController();

  @override
  void dispose() {
    _joinController.dispose();
    super.dispose();
  }

  Future<void> _createRide() async {
    final api = ref.read(apiClientProvider);
    try {
      final (session, role) = await api.createSession();
      if (!mounted) return;
      await _enterRide(session.id, role, joinCode: session.joinCode);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _joinRide() async {
    final code = _joinController.text.trim();
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a 6-character join code')),
      );
      return;
    }
    final api = ref.read(apiClientProvider);
    try {
      final (session, role) = await api.joinSession(code);
      if (!mounted) return;
      await _enterRide(session.id, role, joinCode: session.joinCode);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _enterRide(String sessionId, String role, {String? joinCode}) async {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RideScreen(sessionId: sessionId, role: role, joinCode: joinCode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Baikers'),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(child: Text(user.displayName)),
            ),
          IconButton(
            onPressed: () => ref.read(authStateProvider.notifier).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: _createRide,
              icon: const Icon(Icons.add_road),
              label: const Text('Create Ride (Leader)'),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _joinController,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Join Code',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _joinRide,
              icon: const Icon(Icons.group_add),
              label: const Text('Join Ride (Follower)'),
            ),
          ],
        ),
      ),
    );
  }
}
