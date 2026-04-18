import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class GradePage extends StatefulWidget {
  const GradePage({super.key});

  @override
  State<GradePage> createState() => _GradePageState();
}

class _GradePageState extends State<GradePage> {
  final Map<int, TextEditingController> lessonControllers = {};
  final Map<int, List<TextEditingController>> gradeControllers = {};
  final PageController pageController = PageController();
  final Map<int, String> pageLayouts = {}; // "lined" veya "grid"

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void addGrade(int pageIndex) {
    setState(() {
      gradeControllers[pageIndex]?.add(TextEditingController());
    });
    saveData();
  }

  void addPage() {
    int pageIndex = lessonControllers.length;
    setState(() {
      lessonControllers[pageIndex] = TextEditingController();
      gradeControllers[pageIndex] = [TextEditingController()];
      pageLayouts[pageIndex] = "lined";
    });
    saveData();
  }

  void toggleLayout(int pageIndex) {
    setState(() {
      pageLayouts[pageIndex] =
          pageLayouts[pageIndex] == "lined" ? "grid" : "lined";
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> dataToSave = {};
    for (var page in lessonControllers.keys) {
      dataToSave[page.toString()] = {
        'lesson': lessonControllers[page]?.text ?? '',
        'grades': gradeControllers[page]?.map((e) => e.text).toList() ?? [],
        'layout': pageLayouts[page] ?? "lined",
      };
    }
    await prefs.setString('grades', jsonEncode(dataToSave));
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    String? saved = prefs.getString('grades');
    if (saved != null) {
      Map<String, dynamic> decoded = jsonDecode(saved);
      setState(() {
        decoded.forEach((key, value) {
          int pageIndex = int.parse(key);
          lessonControllers[pageIndex] =
              TextEditingController(text: value['lesson'] ?? '');
          gradeControllers[pageIndex] = (value['grades'] as List<dynamic>)
              .map((g) => TextEditingController(text: g))
              .toList();
          pageLayouts[pageIndex] = value['layout'] ?? "lined";
        });
      });
    }
  }

  @override
  void dispose() {
    for (var c in lessonControllers.values) c.dispose();
    for (var list in gradeControllers.values) {
      for (var g in list) g.dispose();
    }
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Not Defteri 📝'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: addPage,
            tooltip: 'Yeni Ders Ekle',
          )
        ],
      ),
      body: PageView.builder(
        controller: pageController,
        itemCount: lessonControllers.keys.length,
        itemBuilder: (context, index) {
          Color bgColor =
              Colors.primaries[index % Colors.primaries.length].shade100;
          String layout = pageLayouts[index] ?? "lined";

          return Container(
            color: bgColor,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: lessonControllers[index],
                        decoration: const InputDecoration(
                          hintText: 'Ders Adı',
                          fillColor: Colors.white70,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => saveData(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        layout == "lined" ? Icons.grid_view : Icons.line_weight,
                      ),
                      onPressed: () => toggleLayout(index),
                      tooltip: 'Görünümü değiştir',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: layout == "lined"
                      ? ListView.builder(
                          itemCount: gradeControllers[index]?.length ?? 0,
                          itemBuilder: (context, i) {
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6),
                              child: TextField(
                                controller: gradeControllers[index]![i],
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  hintText: 'Not ${i + 1}',
                                  fillColor: Colors.white,
                                  filled: true,
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (_) => saveData(),
                              ),
                            );
                          },
                        )
                      : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 3,
                          ),
                          itemCount: gradeControllers[index]?.length ?? 0,
                          itemBuilder: (context, i) {
                            return TextField(
                              controller: gradeControllers[index]![i],
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'Not ${i + 1}',
                                fillColor: Colors.white,
                                filled: true,
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (_) => saveData(),
                            );
                          },
                        ),
                ),
                ElevatedButton.icon(
                  onPressed: () => addGrade(index),
                  icon: const Icon(Icons.add),
                  label: const Text('Not Ekle'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}