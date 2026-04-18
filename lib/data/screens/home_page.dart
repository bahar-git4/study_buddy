import 'package:flutter/material.dart';

// yeni
import 'widgets/menu_card.dart';

import 'planner_page.dart';
import 'pomodoro_page.dart';
import 'motivation_page.dart';
import 'exam_page.dart';
import 'grade_page.dart';
import 'priority_matrix_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Study Buddy 📚"),
        centerTitle: true,
      ),

      body: Padding(

        padding: const EdgeInsets.all(16),

        child: GridView.count(

          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,

          children: [

            MenuCard(
              title: "Ajanda 📅",
              color: Colors.orange,
              page: const PlannerPage(),
            ),

            MenuCard(
              title: "Pomodoro ⏱",
              color: Colors.green,
              page: const PomodoroPage(),
            ),

            MenuCard(
              title: "Motivasyon 💡",
              color: Colors.pink,
              page: const MotivationPage(),
            ),

            MenuCard(
              title: "Sınav 📊",
              color: Colors.purple,
              page: const ExamPage(),
            ),

            MenuCard(
              title: "Not Defteri 📝",
              color: Colors.teal,
              page: const GradePage(),
            ),

            MenuCard(
              title: "Priority Matrix 🗂",
              color: Colors.blue,
              page: const PriorityMatrixPage(),
            ),

          ],
        ),
      ),
    );
  }
}