import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:visibility_detector/visibility_detector.dart';

class SleepScoreScreen extends StatefulWidget {
  const SleepScoreScreen({super.key});

  @override
  State<SleepScoreScreen> createState() => _SleepScoreScreenState();
}

class _SleepScoreScreenState extends State<SleepScoreScreen>
    with SingleTickerProviderStateMixin {
  int score = 0;
  bool loading = true;

  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _anim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    fetchAndCalculateScore();
  }

  Future<void> fetchAndCalculateScore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('sleep-sessions')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      setState(() {
        score = 0;
        loading = false;
      });
      return;
    }

    final data = snapshot.docs.first.data();
    final snoreCount = data['snore-count'] ?? 0;

    // 🧠 SIMPLE SCORE LOGIC (based on your system)
    int calculated = 100;

    if (snoreCount <= 10) {
      calculated -= 0;
    } else if (snoreCount <= 30) {
      calculated -= 10;
    } else if (snoreCount <= 60) {
      calculated -= 25;
    } else {
      calculated -= 40;
    }

    setState(() {
      score = calculated.clamp(0, 100);
      loading = false;
    });

    _controller.forward();
  }

  String getBadge() {
    if (score >= 90) return "Excellent Sleep";
    if (score >= 75) return "Good Sleep";
    if (score >= 50) return "Fair Sleep";
    return "Poor Sleep";
  }

  Color getColor() {
    if (score >= 90) return Colors.green;
    if (score >= 75) return Colors.blue;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text(
          "Sleep Score",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),

      body: VisibilityDetector(
        key: const Key("sleep-score-screen"),
        onVisibilityChanged: (info) {
          if (info.visibleFraction > 0.5) {
            fetchAndCalculateScore();
          }
        },
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // 🌙 SCORE CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6A5AE0), Color(0xFF8E78FF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "Your Sleep Score",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // 🎯 Animated Score
                          AnimatedBuilder(
                            animation: _anim,
                            builder: (context, child) {
                              return Text(
                                "${(score * _anim.value).toInt()}",
                                style: const TextStyle(
                                  fontSize: 60,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 10),

                          // 🏷 BADGE
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              getBadge(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // 📊 INFO CARDS
                    _infoCard(
                      "Snore Impact",
                      "Based on your latest sleep session",
                      Icons.bar_chart,
                    ),

                    _infoCard(
                      "Health Insight",
                      score >= 75
                          ? "Your sleep quality is good 👍"
                          : "Try improving sleep posture 😴",
                      Icons.health_and_safety,
                    ),

                    _infoCard(
                      "Recommendation",
                      "Avoid sleeping on your back for better results",
                      Icons.lightbulb,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _infoCard(String title, String subtitle, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF6A5AE0).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF6A5AE0)),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
