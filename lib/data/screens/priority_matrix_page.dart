import 'package:flutter/material.dart';

class PriorityMatrixPage extends StatefulWidget {
  const PriorityMatrixPage({super.key});

  @override
  State<PriorityMatrixPage> createState() => _PriorityMatrixPageState();
}

class _PriorityMatrixPageState extends State<PriorityMatrixPage> {

  Map<String, List<String>> tasks = {
    "urgentImportant": [],
    "importantNotUrgent": [],
    "urgentNotImportant": [],
    "notUrgentNotImportant": [],
  };

  String selectedCategory = "urgentImportant";
  final TextEditingController taskController = TextEditingController();

  void addTask() {
    if (taskController.text.isEmpty) return;

    setState(() {
      tasks[selectedCategory]!.add(taskController.text);
    });

    taskController.clear();
    Navigator.pop(context);
  }

  void openAddDialog() {

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Görev Ekle"),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            TextField(
              controller: taskController,
              decoration: const InputDecoration(
                hintText: "Görev yaz...",
              ),
            ),

            const SizedBox(height: 15),

            DropdownButton<String>(
              value: selectedCategory,
              items: const [

                DropdownMenuItem(
                  value: "urgentImportant",
                  child: Text("Acil & Önemli"),
                ),

                DropdownMenuItem(
                  value: "importantNotUrgent",
                  child: Text("Önemli ama Acil değil"),
                ),

                DropdownMenuItem(
                  value: "urgentNotImportant",
                  child: Text("Acil ama Önemsiz"),
                ),

                DropdownMenuItem(
                  value: "notUrgentNotImportant",
                  child: Text("Ne Acil Ne Önemli"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),
          ],
        ),

        actions: [
          TextButton(
            onPressed: addTask,
            child: const Text("Ekle"),
          )
        ],
      ),
    );
  }

  Widget buildTask(String task, String key) {

    return GestureDetector(

      onLongPress: () {

        setState(() {
          tasks[key]!.remove(task);
        });

      },

      child: Container(

        margin: const EdgeInsets.only(bottom: 6),

        padding: const EdgeInsets.all(10),

        decoration: BoxDecoration(

          color: Colors.white,
          borderRadius: BorderRadius.circular(8),

          boxShadow: const [
            BoxShadow(
              blurRadius: 3,
              color: Colors.black12,
            )
          ],
        ),

        child: Text(task),
      ),
    );
  }

  Widget buildQuadrant(String title, String key, Color color) {

    return Container(

      padding: const EdgeInsets.all(10),

      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        children: [

          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: color,
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: ListView(
              children: tasks[key]!
                  .map((task) => buildTask(task, key))
                  .toList(),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Priority Matrix"),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: openAddDialog,
        child: const Icon(Icons.add),
      ),

      body: Padding(

        padding: const EdgeInsets.all(12),

        child: GridView.count(

          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,

          children: [

            buildQuadrant(
              "Acil & Önemli",
              "urgentImportant",
              Colors.red,
            ),

            buildQuadrant(
              "Önemli ama Acil değil",
              "importantNotUrgent",
              Colors.green,
            ),

            buildQuadrant(
              "Acil ama Önemsiz",
              "urgentNotImportant",
              Colors.orange,
            ),

            buildQuadrant(
              "Ne Acil Ne Önemli",
              "notUrgentNotImportant",
              Colors.blue,
            ),
          ],
        ),
      ),
    );
  }
}