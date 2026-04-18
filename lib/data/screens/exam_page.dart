import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ExamPage extends StatefulWidget {
  const ExamPage({super.key});

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> {
  List<String> subjects = []; // dersler
  Map<String, TextEditingController> midtermControllers = {};
  Map<String, TextEditingController> finalControllers = {};
  Map<String, TextEditingController> makeupControllers = {};
  Map<String, double> averages = {};

  final TextEditingController newSubjectController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, Map<String, String>> dataToSave = {};
    for (var s in subjects) {
      dataToSave[s] = {
        'midterm': midtermControllers[s]?.text ?? '',
        'final': finalControllers[s]?.text ?? '',
        'makeup': makeupControllers[s]?.text ?? '',
      };
    }
    prefs.setString('examData', jsonEncode(dataToSave));
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('examData');
    if (data != null) {
      Map<String, dynamic> loaded = jsonDecode(data);
      setState(() {
        subjects = loaded.keys.toList();
        for (var s in subjects) {
          midtermControllers[s] = TextEditingController(text: loaded[s]['midterm']);
          finalControllers[s] = TextEditingController(text: loaded[s]['final']);
          makeupControllers[s] = TextEditingController(text: loaded[s]['makeup']);
          averages[s] = _calculateAverage(
            midtermControllers[s]!.text,
            finalControllers[s]!.text,
            makeupControllers[s]!.text,
          );
        }
      });
    }
  }

  double _calculateAverage(String mid, String fin, String makeup) {
    double m = double.tryParse(mid) ?? 0;
    double f = double.tryParse(fin) ?? 0;
    double mu = double.tryParse(makeup) ?? 0;

    // Eğer final < 50 ve bütünleme var ise final yerine al
    if (f < 50 && mu > 0) f = mu;

    return m * 0.4 + f * 0.6;
  }

  String _letterGrade(double avg) {
    if (avg >= 90) return 'AA';
    if (avg >= 85) return 'BA';
    if (avg >= 80) return 'BB';
    if (avg >= 75) return 'CB';
    if (avg >= 70) return 'CC';
    if (avg >= 65) return 'DC';
    if (avg >= 60) return 'DD';
    if (avg >= 50) return 'FD';
    return 'FF';
  }

  void _addSubject() {
    String newSub = newSubjectController.text.trim();
    if (newSub.isEmpty || subjects.contains(newSub)) return;
    setState(() {
      subjects.add(newSub);
      midtermControllers[newSub] = TextEditingController();
      finalControllers[newSub] = TextEditingController();
      makeupControllers[newSub] = TextEditingController();
      averages[newSub] = 0;
      newSubjectController.clear();
    });
    saveData();
  }

  void _removeSubject(String subject) {
    setState(() {
      subjects.remove(subject);
      midtermControllers.remove(subject);
      finalControllers.remove(subject);
      makeupControllers.remove(subject);
      averages.remove(subject);
    });
    saveData();
  }

  void _updateAverage(String subject) {
    setState(() {
      averages[subject] = _calculateAverage(
        midtermControllers[subject]?.text ?? '0',
        finalControllers[subject]?.text ?? '0',
        makeupControllers[subject]?.text ?? '0',
      );
    });
    saveData();
  }

  Widget _subjectCard(String subject) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    subject,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeSubject(subject),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: midtermControllers[subject],
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Vize',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _updateAverage(subject),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: finalControllers[subject],
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Final',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _updateAverage(subject),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: makeupControllers[subject],
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Bütünleme',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _updateAverage(subject),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Ortalama: ${averages[subject]?.toStringAsFixed(1) ?? '0'}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 16),
                Text(
                  'Harf: ${_letterGrade(averages[subject] ?? 0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sınav Notları 📊'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: newSubjectController,
                    decoration: const InputDecoration(
                      hintText: 'Yeni Ders Adı',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addSubject,
                  child: const Text('Ekle'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: subjects.map((s) => _subjectCard(s)).toList(),
            ),
          ),
        ],
      ),
    );
  }
}













