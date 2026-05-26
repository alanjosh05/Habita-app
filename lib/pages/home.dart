import 'package:flutter/material.dart';
import 'package:flutter_application_1/component/chart.dart';
import 'package:flutter_application_1/helpers/database_helper.dart';
import 'package:flutter_application_1/models/task.dart';
import 'package:google_fonts/google_fonts.dart';

class Home_Page extends StatefulWidget {
  const Home_Page({super.key});

  @override
  State<Home_Page> createState() => _Home_PageState();
}

class _Home_PageState extends State<Home_Page> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Task> _todayTasks = [];
  double _completionPercentage = 0.0;
  List<double> _weeklyData = List.filled(7, 0.0);

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final tasks = await _dbHelper.getTasksForDay(DateTime.now());
    final percentage = await _dbHelper.getTodayCompletionPercentage();
    final weekMap = await _dbHelper.getWeeklyCompletionData();
    final weekList = List.generate(7, (i) => weekMap[i] ?? 0.0);

    setState(() {
      _todayTasks = tasks;
      _completionPercentage = percentage;
      _weeklyData = weekList;
    });
  }

  Future<void> _onToggleTask(int taskId) async {
    await _dbHelper.toggleTask(taskId);
    await _loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.035),
        child: ListView(
          children: [
            LineChartGraphWidget(weeklyData: _weeklyData),
            SizedBox(height: screenHeight * 0.025),
            Container(
              padding: EdgeInsets.all(screenWidth * 0.04),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange, Colors.redAccent],
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Task Completed",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.007),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: _completionPercentage,
                          color: const Color.fromARGB(151, 0, 0, 0),
                          minHeight: screenHeight * 0.01,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.025),
                      Text(
                        "${(_completionPercentage * 100).toInt()}%",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: screenWidth * 0.045,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's tasks",
                  style: GoogleFonts.poppins(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                SizedBox(
                  height: 1,
                  child: Container(
                    decoration: BoxDecoration(color: Colors.black12),
                  ),
                ),
                if (_todayTasks.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: screenHeight * 0.04),
                    child: Center(
                      child: Text(
                        "No tasks for today",
                        style: GoogleFonts.poppins(
                          color: Colors.grey,
                          fontSize: screenWidth * 0.04,
                        ),
                      ),
                    ),
                  )
                else
                  ..._todayTasks.map((task) => Container(
                    margin: EdgeInsets.only(top: screenHeight * 0.015),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color.fromARGB(214, 255, 255, 255),
                          const Color.fromARGB(255, 234, 234, 234),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      child: Row(
                        children: [
                          Checkbox(
                            value: task.isCompleted,
                            onChanged: (_) => _onToggleTask(task.id!),
                            activeColor: Colors.orange,
                          ),
                          Text(
                            task.name,
                            style: GoogleFonts.poppins(
                              fontSize: screenWidth * 0.045,
                              fontWeight: FontWeight.w600,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: task.isCompleted ? Colors.grey : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
