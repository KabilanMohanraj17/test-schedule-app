import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_test_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  bool isCR = false;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  // ---------- WAVE TEXT ----------
  Widget buildWaveText(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(text.length, (i) {
        return AnimatedBuilder(
          animation: _waveController,
          builder: (_, child) {
            final wave = sin((_waveController.value * 2 * pi) + (i * 0.6));
            return Transform.translate(
              offset: Offset(0, wave * 6),
              child: child,
            );
          },
          child: Text(
            text[i],
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
              color: Colors.indigo,
            ),
          ),
        );
      }),
    );
  }

  // ---------- DATE PARSER ----------
  DateTime parseDate(dynamic date) {
    if (date is Timestamp) return date.toDate();
    if (date is String) {
      final p = date.split('/');
      return DateTime(
        int.parse(p[2]),
        int.parse(p[1]),
        int.parse(p[0]),
      );
    }
    return DateTime.now();
  }

  // ---------- TIME ----------
  String formatTo12Hour(String range) {
    final parts = range.split(' - ');
    return '${_to12(parts[0])} - ${_to12(parts[1])}';
  }

  String _to12(String time) {
    final t = time.split(':');
    int h = int.parse(t[0]);
    final m = t[1];
    final period = h >= 12 ? 'PM' : 'AM';
    h = h % 12;
    if (h == 0) h = 12;
    return '$h:$m $period';
  }

  // ---------- BADGE ----------
  String badge(DateTime d) {
    final today = DateTime.now();
    final base = DateTime(today.year, today.month, today.day);
    final diff = d.difference(base).inDays;
    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'TOMORROW';
    return 'UPCOMING';
  }

  Color badgeColor(String b) {
    if (b == 'TODAY') return Colors.red;
    if (b == 'TOMORROW') return Colors.orange;
    return Colors.green;
  }

  // ---------- CR LOGIN ----------
  Future<void> crLogin() async {
    final controller = TextEditingController();
    String error = '';

    final success = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('CR Verification'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Enter CR Password'),
                ),
                if (error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child:
                        Text(error, style: const TextStyle(color: Colors.red)),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (controller.text == 'cybercrremote') {
                    Navigator.pop(context, true);
                  } else {
                    setDialogState(() => error = 'Incorrect CR password');
                  }
                },
                child: const Text('Verify'),
              ),
            ],
          );
        });
      },
    );

    if (success == true) setState(() => isCR = true);
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: const [
            Text('Test Schedule'),
            Text(
              'Cyber Security – Section B',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isCR ? Icons.logout : Icons.lock),
            onPressed: isCR ? () => setState(() => isCR = false) : crLogin,
          ),
        ],
      ),
      floatingActionButton: isCR
          ? FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddTestScreen(),
                  ),
                );
              },
            )
          : null,
      body: Column(
        children: [
          const SizedBox(height: 12),
          buildWaveText('CYS B'),
          const SizedBox(height: 6),
          const Text(
            'Stay updated. Stay prepared.',
            style: TextStyle(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('tests').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);

                final docs = snapshot.data!.docs
                    .where((d) => !parseDate(d['date']).isBefore(today))
                    .toList()
                  ..sort((a, b) =>
                      parseDate(a['date']).compareTo(parseDate(b['date'])));

                if (docs.isEmpty) {
                  return const Center(child: Text('No upcoming tests 🎉'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final d = docs[i];
                    final b = badge(parseDate(d['date']));

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    d['subject'],
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: badgeColor(b),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    b,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                if (isCR)
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  AddTestScreen(testDoc: d),
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () async {
                                          await d.reference.delete();
                                        },
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Faculty: ${d['faculty']}'),
                            Text('Date: ${d['date']}'),
                            Text('Time: ${formatTo12Hour(d['time'])}'),
                            Text('Slot: ${d['slotRange']}'),
                            Text('Mode: ${d['mode']}'),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
