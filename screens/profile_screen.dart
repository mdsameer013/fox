import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;

  const ProfileScreen({super.key, required this.userName});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  int workouts = 0;
  int streak = 0;
  int hours = 0;

  @override
  void initState() {
    super.initState();
    loadStats(); // ✅ LOAD REAL DATA
  }

  // ================= LOAD =================
  Future<void> loadStats() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      workouts = prefs.getInt('workouts') ?? 0;
      streak = prefs.getInt('streak') ?? 0;
      hours = prefs.getInt('hours') ?? 0;
    });
  }

  // ================= LOGOUT =================
  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  void openSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Settings"),
        content: const Text("Settings coming soon ⚙️"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  void openHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Help"),
        content: const Text("Support coming soon 📩"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 159, 190, 249),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [

                const SizedBox(height: 20),

                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Color.fromARGB(255, 43, 199, 191),
                  child: Icon(Icons.person, size: 50),
                ),

                const SizedBox(height: 15),

                Text(
                  widget.userName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text("Stay consistent 💪"),

                const SizedBox(height: 30),

                // ✅ REAL DATA HERE
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ProfileStat(title: "Workouts", value: "$workouts"),
                    ProfileStat(title: "Streak", value: "$streak"),
                    ProfileStat(title: "Hours", value: "$hours"),
                  ],
                ),

                const SizedBox(height: 30),

                GestureDetector(
                  onTap: () => openSettings(context),
                  child: buildOption(Icons.settings, "Settings"),
                ),

                GestureDetector(
                  onTap: () => openHelp(context),
                  child: buildOption(Icons.help_outline, "Help"),
                ),

                GestureDetector(
                  onTap: () => logout(context),
                  child: buildOption(Icons.logout, "Logout"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildOption(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 83, 144, 235).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 15),
          Text(title),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios, size: 16),
        ],
      ),
    );
  }
}

// ================= STAT =================
class ProfileStat extends StatelessWidget {
  final String title;
  final String value;

  const ProfileStat({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(title),
      ],
    );
  }
}