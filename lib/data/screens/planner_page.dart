import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key});

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  final List<String> days = [
    "Pazartesi",
    "Salı",
    "Çarşamba",
    "Perşembe",
    "Cuma",
    "Cumartesi",
    "Pazar"
  ];

  final Map<String, Map<String, String>> notes = {}; // {gün: {saat: not}}

  final TextEditingController noteController = TextEditingController();

  final List<Color> dayColors = [
    Colors.orange.shade300,
    Colors.green.shade300,
    Colors.blue.shade300,
    Colors.purple.shade300,
    Colors.teal.shade300,
    Colors.pink.shade300,
    Colors.yellow.shade300,
  ];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("planner_notes");
    if (data != null) {
      setState(() {
        notes.clear();
        notes.addAll(Map<String, Map<String, String>>.from(
          jsonDecode(data).map((k, v) => MapEntry(k, Map<String, String>.from(v))),
        ));
      });
    }
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("planner_notes", jsonEncode(notes));
  }

  void _addNote(String day, String hour) {
    noteController.text = notes[day]?[hour] ?? "";
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$day - $hour:00'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(hintText: "Notunu buraya yaz"),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                notes[day] ??= {};
                notes[day]![hour] = noteController.text;
                _saveNotes();
              });
              Navigator.pop(context);
            },
            child: const Text('Kaydet'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajanda 📅"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(days.length, (dayIndex) {
            String day = days[dayIndex];
            Color color = dayColors[dayIndex];
            return Container(
              width: 120,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      day,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: 24,
                      itemBuilder: (context, hour) {
                        String noteText = notes[day]?[hour.toString()] ?? "";
                        return GestureDetector(
                          onTap: () => _addNote(day, hour.toString()),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            margin: const EdgeInsets.symmetric(vertical: 1, horizontal: 4),
                            decoration: BoxDecoration(
                              color: noteText.isNotEmpty
                                  ? Colors.white
                                  : Colors.transparent,
                              border: Border.all(color: Colors.black26),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "${hour.toString().padLeft(2,'0')}:00 ${noteText.isNotEmpty ? '→ $noteText' : ''}",
                              style: TextStyle(
                                fontSize: 12,
                                color: noteText.isNotEmpty ? Colors.black : Colors.black54,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}