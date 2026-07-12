class TestModel {
  final String subject;
  final String faculty;
  final String date;
  final String startSlot;
  final String endSlot;
  final String time;
  final String mode;

  TestModel({
    required this.subject,
    required this.faculty,
    required this.date,
    required this.startSlot,
    required this.endSlot,
    required this.time,
    required this.mode,
  });

  TestModel copyWith({
    String? subject,
    String? faculty,
    String? date,
    String? startSlot,
    String? endSlot,
    String? time,
    String? mode,
  }) {
    return TestModel(
      subject: subject ?? this.subject,
      faculty: faculty ?? this.faculty,
      date: date ?? this.date,
      startSlot: startSlot ?? this.startSlot,
      endSlot: endSlot ?? this.endSlot,
      time: time ?? this.time,
      mode: mode ?? this.mode,
    );
  }
}
