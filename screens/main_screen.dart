import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'home_screen.dart';
import 'workout_screen.dart';
import 'profile_screen.dart';
import 'attendance_screen.dart';

class MainScreen extends StatefulWidget {
  final String userName;

  const MainScreen({super.key, required this.userName});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with TickerProviderStateMixin {

  int currentIndex = 0;

  bool showProfileAnimation = false;
  bool showWorkoutAnimation = false;
  bool showAttendanceAnimation = false;

  late final AnimationController _controller;

  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this);

    screens = [
      HomeScreen(userName: widget.userName),
      const WorkoutScreen(),
      const AttendanceScreen(),
      ProfileScreen(userName: widget.userName),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Stack(
        children: [

          // 📱 Screen Content
          screens[currentIndex],

          // 👤 Profile Animation
          if (showProfileAnimation)
            Container(
              color: const Color.fromARGB(255, 159, 190, 249),
              child: Center(
                child: Lottie.asset(
                  'assets/animations/Profile_ani.json',
                  controller: _controller,
                  width: 200,
                  repeat: false,
                  onLoaded: (composition) {
                    _controller.duration = composition.duration;

                    _controller.forward(from: 0).whenComplete(() {
                      if (mounted) {
                        setState(() {
                          showProfileAnimation = false;
                          currentIndex = 3;
                        });
                      }
                    });
                  },
                ),
              ),
            ),

          // 💪 Workout Animation
          if (showWorkoutAnimation)
            Container(
              color: const Color.fromRGBO(255, 173, 216, 230),
              child: Center(
                child: Lottie.asset(
                  'assets/animations/dumbell.json',
                  controller: _controller,
                  width: 200,
                  repeat: false,
                  onLoaded: (composition) {
                    _controller.duration = composition.duration;

                    _controller.forward(from: 0).whenComplete(() {
                      if (mounted) {
                        setState(() {
                          showWorkoutAnimation = false;
                          currentIndex = 1;
                        });
                      }
                    });
                  },
                ),
              ),
            ),

          // 📊 Attendance Animation
          if (showAttendanceAnimation)
            Container(
              color: const Color.fromARGB(255, 232, 156, 63),
              child: Center(
                child: Lottie.asset(
                  'assets/animations/loading.json',
                  controller: _controller,
                  width: 200,
                  repeat: false,
                  onLoaded: (composition) {
                    _controller.duration = composition.duration;

                    _controller.forward(from: 0).whenComplete(() async {

                      await Future.delayed(
                        Duration(
                          milliseconds:
                              composition.duration.inMilliseconds ~/ 2,
                        ),
                      );

                      if (mounted) {
                        setState(() {
                          showAttendanceAnimation = false;
                          currentIndex = 2;
                        });
                      }
                    });
                  },
                ),
              ),
            ),

          // 🔥 Bottom Navigation
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  height: 65,
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(255, 255, 255, 1)
                        .withOpacity(0.08),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      navItem(Icons.home, 0),
                      navItem(Icons.fitness_center, 1),
                      navItem(Icons.show_chart, 2),
                      navItem(Icons.person, 3),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget navItem(IconData icon, int index) {
    bool isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () {

        if (currentIndex == index) return;

        if (index == 3) {
          setState(() {
            showProfileAnimation = true;
          });
        } else if (index == 1) {
          setState(() {
            showWorkoutAnimation = true;
          });
        } else if (index == 2) {
          setState(() {
            showAttendanceAnimation = true;
          });
        } else {
          setState(() {
            currentIndex = index;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF9370DB).withOpacity(0.2)
              : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected
              ? const Color(0xFF9370DB)
              : Colors.white54,
          size: 26,
        ),
      ),
    );
  }
}