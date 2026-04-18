import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'dart:async';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';


class MotivationPage extends StatefulWidget {
  const MotivationPage({super.key});

  @override
  State<MotivationPage> createState() => _MotivationPageState();
}

class _MotivationPageState extends State<MotivationPage>{
   final StreamController<int> selected = StreamController<int>();
  final Random random = Random();
  final List<String> activities = [
    'Kitap Oku 📚',
    'Dil Çalış 🌍',
    'Spor Yap 💪',
    'Meditasyon 🧘',
    'Kısa Mola ☕',
    'Motivasyon Sözü Oku ✨',
  ];
bool openedToday = false;
  String? giftQuote;
  final List<String> movieQuotes = [
    '“Hak ettiğini düşündüğün her şey için savaş!” – Avengers 🦸',
    '“Ben senin babanım!” – Star Wars 🤣',
    '“Ya hep ya hiç!” – Matrix 😎',
    '“Hasta olursan dinlenmekten korkma!” – Harry Potter 🧙',
    '“Kahkaha her zaman iyileştirir!” – Friends 😂',
  ];
   @override
  void initState() {
    super.initState();
    _checkGiftStatus();
  }
    Future<void> _checkGiftStatus() async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().substring(0, 10);
    String? lastOpened = prefs.getString('lastGiftOpened');

    setState(() {
      openedToday = lastOpened == today;
    });
  }
    void spinWheel() {
    int next = random.nextInt(activities.length);
    selected.add(next);
  }
Future<void> openGift() async {
    if (openedToday) return;
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().substring(0, 10);

    setState(() {
      openedToday = true;
      giftQuote = movieQuotes[random.nextInt(movieQuotes.length)];
    });

    await prefs.setString('lastGiftOpened', today);
  }

  @override
  void dispose() {
    selected.close();
    super.dispose();
  }
@override
Widget build (BuildContext context){
  return Scaffold(
     appBar: AppBar(title: const Text('Motivasyon 💡')),
     body: SingleChildScrollView(
       child: Padding(
        padding: const EdgeInsets.all(16),
         child: Column(
           children:[
            const Text('Motivasyon Çarkı', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
             const SizedBox(height: 12),
             SizedBox(
              height: 250,
              child: FortuneWheel(
                items:[
                     for (var activity in activities)
                     FortuneItem(
                      child: Text(activity, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                       style: FortuneItemStyle(
                        color: Colors.primaries[activities.indexOf(activity) % Colors.primaries.length].withOpacity(0.8),
                          borderColor: Colors.white,
                          borderWidth: 2,
                       ),
                     ), 
                ],
              ),
             ).animate().fadeIn(duration: 600.ms).slideY(duration: 600.ms, begin: 0.3),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: spinWheel,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                child: const Text('Çevir 🎯', style: TextStyle(color: Colors.white, fontSize: 20)),

              ),
              const SizedBox(height:30),
               const Text('Günlük Hediye Kutusu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: openGift,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: openedToday ? Colors.grey : Colors.pink,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(3, 3))],
                  ),
                  child: Icon(Icons.card_giftcard, size: 60, color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),
              if (openedToday && giftQuote != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    giftQuote!,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 20),
              if (openedToday && giftQuote != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    giftQuote!,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                 if (!openedToday)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Bugün kutunu açmadın! 🎉',
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                ),
           ],
         ),
       ),
     ),
  );
}
}