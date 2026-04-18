import 'package:flutter/material.dart';

class MenuCard extends StatelessWidget {

  final String title;
  final Color color;
  final Widget page;

  const MenuCard({
    super.key,
    required this.title,
    required this.color,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(

      onTap: (){
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context)=> page),
        );
      },

      child: Container(

        decoration: BoxDecoration(
          color: color.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(2,2)
            )
          ],
        ),

        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize:20,
              fontWeight: FontWeight.bold,
              color: Colors.white
            ),
          ),
        ),
      ),
    );
  }
}