import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(255, 173, 216, 230),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Workout",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const SizedBox(height: 20),

            // 🏠 HOME WORKOUT
            workoutCard(
              context,
              title: "Home Workout",
              subtitle: "No equipment needed",
              icon: Icons.home,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HomeWorkoutScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // 🏋️ GYM WORKOUT
            workoutCard(
              context,
              title: "Gym Workout",
              subtitle: "Train with equipment",
              icon: Icons.fitness_center,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GymWorkoutScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            // 🐱 LOTTIE ANIMATION
            SizedBox(
              height: 180,
              child: Lottie.asset(
                'assets/animations/cat.json',
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 Card Widget
  Widget workoutCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF9370DB),
              Color.fromARGB(255, 121, 105, 229),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9370DB).withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [

            const SizedBox(width: 20),

            // 🔹 Icon
            Icon(icon, color: Colors.white, size: 40),

            const SizedBox(width: 20),

            // 🔹 Text
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const Spacer(),

            const Padding(
              padding: EdgeInsets.only(right: 20),
              child: Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//
// 🏠 HOME WORKOUT SCREEN
//
class HomeWorkoutScreen extends StatelessWidget {
  const HomeWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          "Home Workout",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: const Center(
        child: Text(
          "Home Exercises Coming Soon 💪",
          style: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}

//
// 🏋️ GYM WORKOUT SCREEN
//
class GymWorkoutScreen extends StatelessWidget {
  const GymWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          "Gym Workout",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: const Center(
        child: Text(
          "Gym Exercises Coming Soon 🏋️",
          style: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}