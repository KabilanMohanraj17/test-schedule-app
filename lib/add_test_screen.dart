import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'slots.dart';

class AddTestScreen extends StatefulWidget {
  final DocumentSnapshot? testDoc;

  const AddTestScreen({super.key, this.testDoc});

  @override
  State<AddTestScreen> createState() => _AddTestScreenState();
}

class _AddTestScreenState extends State<AddTestScreen> {
  final Map<String, String> subjectFacultyMap = {
    'Digital Communication': 'Dr. G Prabha',
    'Algorithms: Design and Analysis': 'Dr. Uma Maheswari',
    'Secure Coding': 'Dr. Praveen K, Mr. Sai Vignesh, Dr.Jeevitha K P',
    'Artificial Intelligence and Neural Networks':
        'Ms. Avadhani Bindu, Dr . Praveen K',
    'Computer Networks': 'Dr. Sindhu V',
    'Computer Networks Lab':
        'Dr. Sindhu V, Dr. Aravind Vishnu S S, Dr.Sobin CC',
    'Environmental Science': 'Dr. Aravind Vishnu S S',
    'Soft Skills – I': 'Faculty',
    'Buisness Communication': 'Kavitha Raj',
    'Psychology for Engineers': 'Faculty',
    'Spiritual Practicum': 'Faculty',
    'Science Fiction': 'Dr.Aishwarya R'
  };

  /// MODES (with Other)
  final List<String> modes = ['Written', 'Online', 'Lab', 'Other'];

  late String selectedSubject;
  late String selectedMode;
  final TextEditingController otherModeController = TextEditingController();

  int startSlotIndex = 0;
  int endSlotIndex = 0;
  DateTime? selectedDate;

  bool get isEdit => widget.testDoc != null;

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      final d = widget.testDoc!;
      selectedSubject = d['subject'];

      final savedMode = d['mode'];
      if (modes.contains(savedMode)) {
        selectedMode = savedMode;
      } else {
        selectedMode = 'Other';
        otherModeController.text = savedMode;
      }

      final slot = d['slotRange'].split(' - ');
      startSlotIndex = slots.indexWhere((s) => s['name'] == slot[0]);
      endSlotIndex = slots.indexWhere((s) => s['name'] == slot[1]);

      final date = d['date'].split('/');
      selectedDate = DateTime(
        int.parse(date[2]),
        int.parse(date[1]),
        int.parse(date[0]),
      );
    } else {
      selectedSubject = subjectFacultyMap.keys.first;
      selectedMode = modes.first;
    }
  }

  @override
  void dispose() {
    otherModeController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime(DateTime.now().year + 1),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final faculty = subjectFacultyMap[selectedSubject]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Test' : 'Add Test'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          /// SUBJECT
          const Text('Subject'),
          DropdownButton<String>(
            value: selectedSubject,
            isExpanded: true,
            items: subjectFacultyMap.keys
                .map(
                  (s) => DropdownMenuItem(
                    value: s,
                    child: Text(s),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => selectedSubject = v!),
          ),
          Text('Faculty: $faculty'),

          const SizedBox(height: 16),

          /// MODE
          const Text('Mode'),
          DropdownButton<String>(
            value: selectedMode,
            isExpanded: true,
            items: modes
                .map(
                  (m) => DropdownMenuItem(
                    value: m,
                    child: Text(m),
                  ),
                )
                .toList(),
            onChanged: (v) {
              setState(() {
                selectedMode = v!;
                if (v != 'Other') {
                  otherModeController.clear();
                }
              });
            },
          ),

          /// OTHER MODE TEXT FIELD
          if (selectedMode == 'Other') ...[
            const SizedBox(height: 8),
            TextField(
              controller: otherModeController,
              decoration: const InputDecoration(
                labelText: 'Specify mode',
                border: OutlineInputBorder(),
              ),
            ),
          ],

          const SizedBox(height: 16),

          /// DATE
          ElevatedButton(
            onPressed: pickDate,
            child: Text(
              selectedDate == null
                  ? 'Choose Date'
                  : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
            ),
          ),

          const SizedBox(height: 16),

          /// START SLOT
          const Text('Start Slot'),
          DropdownButton<int>(
            value: startSlotIndex,
            items: List.generate(
              slots.length,
              (i) => DropdownMenuItem(
                value: i,
                child: Text(slots[i]['name']!),
              ),
            ),
            onChanged: (v) {
              setState(() {
                startSlotIndex = v!;
                if (endSlotIndex < v) endSlotIndex = v;
              });
            },
          ),

          const SizedBox(height: 16),

          /// END SLOT
          const Text('End Slot'),
          DropdownButton<int>(
            value: endSlotIndex,
            items: List.generate(slots.length, (i) {
              if (i < startSlotIndex) return null;
              return DropdownMenuItem(
                value: i,
                child: Text(slots[i]['name']!),
              );
            }).whereType<DropdownMenuItem<int>>().toList(),
            onChanged: (v) => setState(() => endSlotIndex = v!),
          ),

          const SizedBox(height: 24),

          /// SAVE / UPDATE
          ElevatedButton(
            onPressed: selectedDate == null
                ? null
                : () async {
                    final finalMode = selectedMode == 'Other'
                        ? otherModeController.text.trim()
                        : selectedMode;

                    if (finalMode.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please specify the mode'),
                        ),
                      );
                      return;
                    }

                    final data = {
                      'subject': selectedSubject,
                      'faculty': faculty,
                      'date':
                          '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                      'slotRange':
                          '${slots[startSlotIndex]['name']} - ${slots[endSlotIndex]['name']}',
                      'time':
                          '${slots[startSlotIndex]['start']} - ${slots[endSlotIndex]['end']}',
                      'mode': finalMode,
                    };

                    if (isEdit) {
                      await widget.testDoc!.reference.update(data);
                    } else {
                      await FirebaseFirestore.instance.collection('tests').add({
                        ...data,
                        'createdAt': Timestamp.now(),
                      });
                    }

                    Navigator.pop(context);
                  },
            child: Text(isEdit ? 'Update Test' : 'Save Test'),
          ),
        ],
      ),
    );
  }
}
