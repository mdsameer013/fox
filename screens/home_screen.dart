import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fokux/screens/ai_screen.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  final String userName;

  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  List<double> monthlyData = [12, 20, 8, 25, 15, 10];
  final List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];

  int streakCount = 0;

  double userWeight = 65;
  double userHeight = 1.7;

  List<Map<String, dynamic>> weightHistory = [];

  @override
  void initState() {
    super.initState();
    loadWeightHistory();
    loadUserData();

    // ✅ NEW (AUTO SYNC FROM ADMIN)
    syncAttendanceFromAdmin();
  }

  // ✅ NEW FUNCTION (MAIN PART)
  Future<void> syncAttendanceFromAdmin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final today = DateTime.now().toString().split(' ')[0];

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!userDoc.exists) return;

    final gymId = userDoc['gymId'];
    final memberId = userDoc['memberId'];

    final attendanceDoc = await FirebaseFirestore.instance
        .collection('gyms')
        .doc(gymId)
        .collection('members')
        .doc(memberId)
        .collection('attendance')
        .doc(today)
        .get();

    if (!attendanceDoc.exists) return;

    await markAttendanceAndUpdate();
  }

  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (doc.exists) {
      setState(() {
        streakCount = doc['streak'] ?? 0;
      });
    }
  }

  Future<void> markAttendanceAndUpdate() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final today = DateTime.now().toString().split(' ')[0];

    final userRef =
        FirebaseFirestore.instance.collection('users').doc(user.uid);

    final attendanceRef =
        userRef.collection('attendance').doc(today);

    final attendanceDoc = await attendanceRef.get();

    if (attendanceDoc.exists) return;

    await attendanceRef.set({
      'date': today,
      'completed': true,
    });

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);

      int currentStreak = snapshot['streak'] ?? 0;
      String? lastDate = snapshot['lastWorkoutDate'];

      int newStreak = 1;

      if (lastDate != null) {
        DateTime last = DateTime.parse(lastDate);
        int diff = DateTime.now().difference(last).inDays;

        if (diff == 1) {
          newStreak = currentStreak + 1;
        } else if (diff == 0) {
          return;
        } else {
          newStreak = 1;
        }
      }

      transaction.update(userRef, {
        'streak': newStreak,
        'lastWorkoutDate': today,
        'workoutsCompleted': FieldValue.increment(1),
      });
    });

    loadUserData();
  }

  Future<void> loadWeightHistory() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('weightHistory');

    if (data != null) {
      List decoded = jsonDecode(data);
      weightHistory =
          decoded.map((e) => Map<String, dynamic>.from(e)).toList();

      if (weightHistory.isNotEmpty) {
        userWeight = weightHistory.last['weight'];
      }
    }

    setState(() {});
  }

  Future<void> saveWeight(double weight) async {
    final prefs = await SharedPreferences.getInstance();

    String today = DateTime.now().toString().split(' ')[0];

    weightHistory.add({
      "date": today,
      "weight": weight,
    });

    weightHistory = weightHistory.where((entry) {
      DateTime date = DateTime.parse(entry['date']);
      return DateTime.now().difference(date).inDays <= 60;
    }).toList();

    await prefs.setString('weightHistory', jsonEncode(weightHistory));

    setState(() {
      userWeight = weight;
    });
  }

  double get bmi => userWeight / (userHeight * userHeight);

  String get bmiStatus {
    if (bmi < 18.5) return "Underweight";
    if (bmi < 25) return "Normal";
    return "Overweight";
  }

  void showTodayWorkout() {
    markAttendanceAndUpdate();

    List<String> workouts = [
      "Chest 💪",
      "Back 🏋️",
      "Legs 🦵",
      "Shoulders 🔥",
      "Arms 💥",
      "Full Body ⚡"
    ];

    int index = DateTime.now().weekday % workouts.length;

    showDialog(
      context: context,
      builder: (_) => Center(
        child: glassBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Today's Workout"),
              const SizedBox(height: 10),
              Text(workouts[index]),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              )
            ],
          ),
        ),
      ),
    );
  }

  void showDietPlan() {
    String? goal;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return Center(
            child: glassBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Select Goal"),
                  const SizedBox(height: 10),
                  DropdownButton<String>(
                    value: goal,
                    hint: const Text("Choose Goal"),
                    items: const [
                      DropdownMenuItem(value: "lose", child: Text("Lose Weight")),
                      DropdownMenuItem(value: "maintain", child: Text("Maintain")),
                      DropdownMenuItem(value: "gain", child: Text("Gain Muscle")),
                    ],
                    onChanged: (value) {
                      setStateDialog(() {
                        goal = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: goal == null
                        ? null
                        : () {
                            Navigator.pop(context);
                            showDietResult(goal!);
                          },
                    child: const Text("Generate"),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void showDietResult(String goal) {
    int day = DateTime.now().weekday;

    double calories =
        goal == "lose" ? userWeight * 25 :
        goal == "gain" ? userWeight * 35 :
        userWeight * 30;

    List<List<String>> diet;

    if (goal == "lose") {
      diet = [
        ["Oats + Apple", "Salad + Dal", "Soup", "Fruits"],
        ["Poha", "Veg + Roti", "Salad", "Nuts"],
        ["Upma", "Dal + Veg", "Soup", "Apple"],
        ["Smoothie", "Salad + Paneer", "Veg Bowl", "Banana"],
        ["Oats", "Veg + Dal", "Soup", "Dry Fruits"],
        ["Idli", "Sambar + Veg", "Salad", "Peanuts"],
        ["Fruits Bowl", "Light Rice + Dal", "Soup", "Juice"],
      ];
    } else if (goal == "gain") {
      diet = [
        ["Eggs + Milk", "Chicken + Rice", "Paneer + Roti", "Banana"],
        ["Omelette + Toast", "Egg Curry + Rice", "Chicken + Roti", "Shake"],
        ["Milk + Banana", "Paneer + Rice", "Eggs + Roti", "Dry Fruits"],
        ["Smoothie", "Chicken + Veg", "Paneer Bowl", "Milk"],
        ["Eggs", "Rice + Chicken", "Paneer + Roti", "Banana"],
        ["Milk + Oats", "Chicken Biryani", "Eggs", "Peanuts"],
        ["Paratha + Curd", "Chicken + Rice", "Paneer", "Shake"],
      ];
    } else {
      diet = [
        ["Poha", "Rice + Dal + Veg", "Roti + Paneer", "Fruits"],
        ["Upma", "Chapati + Sabzi", "Soup", "Nuts"],
        ["Oats", "Rice + Sambar", "Paneer", "Milk"],
        ["Eggs", "Chicken + Rice", "Roti + Veg", "Banana"],
        ["Smoothie", "Dal + Rice", "Paneer + Roti", "Dry Fruits"],
        ["Idli", "Veg Biryani", "Soup", "Peanuts"],
        ["Paratha", "Chicken + Roti", "Salad", "Juice"],
      ];
    }

    var today = diet[day - 1];

    showDialog(
      context: context,
      builder: (_) => Center(
        child: glassBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("🔥 ${goal.toUpperCase()}"),
              Text("Calories: ${calories.toStringAsFixed(0)} kcal"),
              const SizedBox(height: 10),
              Text("Breakfast: ${today[0]}"),
              Text("Lunch: ${today[1]}"),
              Text("Dinner: ${today[2]}"),
              Text("Snacks: ${today[3]}"),
              const SizedBox(height: 15),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void showWeightPopup() {
    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => Center(
        child: glassBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Weight History"),
              const SizedBox(height: 10),
              SizedBox(
                height: 120,
                child: ListView(
                  children: weightHistory.reversed.map((e) {
                    return Text("${e['date']}  -  ${e['weight']} kg");
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: "Add weight"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  double? val = double.tryParse(controller.text);
                  if (val != null) {
                    saveWeight(val);
                    Navigator.pop(context);
                  }
                },
                child: const Text("Save"),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget glassBox({required Widget child}) {
    return Material(
      color: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: const Color.fromARGB(255, 104, 109, 154)
                  .withOpacity(0.15),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: size.height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget.userName, style: const TextStyle(fontSize: 18)),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('🔥 $streakCount',
                            style: const TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: GestureDetector(
                            onTap: showWeightPopup,
                            child: buildCard('assets/images/weight.png'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: GestureDetector(
                            onTap: showTodayWorkout,
                            child: buildCard('assets/images/workout.png'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: buildCard('assets/images/progress.png'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AIScreen()),
                              );
                            },
                            child: buildCard('assets/images/ai.png'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: GestureDetector(
                            onTap: showDietPlan,
                            child: buildCard('assets/images/diet.png'),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  glassBox(
                    child: AspectRatio(
                      aspectRatio: 1.7,
                      child: BarChart(
                        BarChartData(
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    months[value.toInt()],
                                    style: const TextStyle(fontSize: 10),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: List.generate(monthlyData.length, (index) {
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: monthlyData[index],
                                  width: 12,
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  glassBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Weight Status"),
                        const SizedBox(height: 10),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            return SizedBox(
                              width: constraints.maxWidth,
                              child: LinearProgressIndicator(
                                value: (userWeight - 40) / 60,
                                minHeight: 10,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        Text("BMI: ${bmi.toStringAsFixed(1)} ($bmiStatus)"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildCard(String imagePath) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        imagePath,
        fit: BoxFit.cover,
      ),
    );
  }
}