import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Set<String> markedDays = {};
  int streak = 0;

  @override
  void initState() {
    super.initState();
    loadAttendance();
  }

  String formatDate(DateTime date) {
    return "${date.year}-${date.month}-${date.day}";
  }

  // 🔥 SAVE TO FIREBASE
  Future<void> saveAttendance(String date) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('attendance')
        .doc(date)
        .set({
      'date': date,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // 🔄 LOAD FROM FIREBASE
  Future<void> loadAttendance() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('attendance')
        .get();

    final loadedDays = snapshot.docs.map((doc) => doc.id).toSet();

    setState(() {
      markedDays = loadedDays;
      updateStreak();
    });
  }

  // 🔥 STREAK LOGIC
  void updateStreak() {
    int tempStreak = 0;
    DateTime today = DateTime.now();

    for (int i = 0; i < 30; i++) {
      String day = formatDate(today.subtract(Duration(days: i)));
      if (markedDays.contains(day)) {
        tempStreak++;
      } else {
        break;
      }
    }

    streak = tempStreak;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 236, 164, 75),
      body: SafeArea(
        child: Column(
          children: [

            const SizedBox(height: 20),

            // 🔥 HEADER
            const Text(
              "🔥 Your Consistency",
              style: TextStyle(
                color: Color.fromARGB(255, 0, 0, 0),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              "Build discipline daily 💪",
              style: TextStyle(color: Color.fromARGB(179, 0, 0, 0)),
            ),

            const SizedBox(height: 20),

            // 💜 STREAK CARD
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 239, 173, 97).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color.fromARGB(255, 239, 173, 60)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "🔥 $streak Day Streak",
                        style: const TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "Keep pushing!",
                        style: TextStyle(color: Color.fromARGB(179, 0, 0, 0)),
                      ),
                    ],
                  ),
                  const Icon(
                    Icons.local_fire_department,
                    color: Color.fromARGB(255, 255, 81, 81),
                    size: 35,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🧊 GLASS CALENDAR
            Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 239, 230, 142).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: TableCalendar(
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: _focusedDay,

                      selectedDayPredicate: (day) {
                        return _selectedDay != null &&
                            day.year == _selectedDay!.year &&
                            day.month == _selectedDay!.month &&
                            day.day == _selectedDay!.day;
                      },

                      onDaySelected: (selectedDay, focusedDay) async {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });

                        String formatted = formatDate(selectedDay);

                        if (!markedDays.contains(formatted)) {
                          markedDays.add(formatted);
                          await saveAttendance(formatted); // 🔥 SAVE
                        }

                        setState(() {
                          updateStreak();
                        });
                      },

                      calendarStyle: const CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: Colors.white24,
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: Color.fromARGB(255, 240, 177, 100),
                          shape: BoxShape.circle,
                        ),
                      ),

                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (context, day, focusedDay) {
                          String formatted = formatDate(day);

                          if (markedDays.contains(formatted)) {
                            return Container(
                              margin: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Color.fromARGB(255, 236, 164, 80),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${day.day}',
                                  style: const TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                                ),
                              ),
                            );
                          }
                          return null;
                        },
                      ),

                      headerStyle: const HeaderStyle(
                        titleTextStyle: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                        formatButtonVisible: false,
                        leftChevronIcon:
                            Icon(Icons.chevron_left, color: Color.fromARGB(255, 0, 0, 0)),
                        rightChevronIcon:
                            Icon(Icons.chevron_right, color: Color.fromARGB(255, 0, 0, 0)),
                      ),

                      daysOfWeekStyle: const DaysOfWeekStyle(
                        weekdayStyle: TextStyle(color: Color.fromARGB(179, 0, 0, 0)),
                        weekendStyle: TextStyle(color: Color.fromARGB(179, 0, 0, 0)),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 📊 LEGEND
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.circle, color: Color.fromRGBO(119, 83, 191, 1), size: 12),
                SizedBox(width: 5),
                Text("Completed", style: TextStyle(color: Color.fromARGB(179, 237, 236, 236))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
