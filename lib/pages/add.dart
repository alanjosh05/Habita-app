import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_application_1/models/task.dart';
import 'package:flutter_application_1/helpers/database_helper.dart';

class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _taskController = TextEditingController();

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadTasks();
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    if (_selectedDay == null) return;
    final tasks = await _dbHelper.getTasksForDay(_selectedDay!);
    setState(() {
      _tasks = tasks;
    });
  }

  Future<void> _addTask() async {
    final text = _taskController.text.trim();
    if (text.isEmpty || _selectedDay == null) return;

    final task = Task(name: text, date: _selectedDay!);
    await _dbHelper.insertTask(task);
    _taskController.clear();
    await _loadTasks();
  }

  Future<void> _removeTask(int taskId) async {
    await _dbHelper.deleteTask(taskId);
    await _loadTasks();
  }

  Future<void> _toggleTask(int taskId) async {
    await _dbHelper.toggleTask(taskId);
    await _loadTasks();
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
            // Calendar
            Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TableCalendar<Task>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                eventLoader: (day) {
                  if (isSameDay(day, _selectedDay)) return _tasks;
                  return [];
                },
                startingDayOfWeek: StartingDayOfWeek.monday,
                calendarStyle: CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                  markerSize: 6.0,
                  markersMaxCount: 3,
                  selectedDecoration: BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  todayDecoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  outsideDaysVisible: false,
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                  formatButtonDecoration: BoxDecoration(
                    border: Border.all(color: Colors.orange),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  formatButtonTextStyle: TextStyle(color: Colors.orange),
                  titleTextStyle: GoogleFonts.poppins(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.w600,
                  ),
                  leftChevronIcon: Icon(Icons.chevron_left, color: Colors.orange),
                  rightChevronIcon: Icon(Icons.chevron_right, color: Colors.orange),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: GoogleFonts.poppins(
                    fontSize: screenWidth * 0.03,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                  weekendStyle: GoogleFonts.poppins(
                    fontSize: screenWidth * 0.03,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[400],
                  ),
                ),
                onDaySelected: (selectedDay, focusedDay) {
                  if (!isSameDay(_selectedDay, selectedDay)) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                    _loadTasks();
                  }
                },
                onFormatChanged: (format) {
                  if (_calendarFormat != format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  }
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
              ),
            ),

            SizedBox(height: screenHeight * 0.025),

            // Add task input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    style: GoogleFonts.poppins(fontSize: screenWidth * 0.04),
                    decoration: InputDecoration(
                      hintText: "Add a new task...",
                      hintStyle: GoogleFonts.poppins(
                        color: Colors.grey,
                        fontSize: screenWidth * 0.04,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.04,
                        vertical: screenHeight * 0.015,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.orange, width: 2),
                      ),
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                SizedBox(width: screenWidth * 0.025),
                GestureDetector(
                  onTap: _addTask,
                  child: Container(
                    padding: EdgeInsets.all(screenWidth * 0.035),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.orange, Colors.redAccent],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.add,
                      color: Colors.white,
                      size: screenWidth * 0.065,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: screenHeight * 0.02),

            // Section header
            Text(
              "Tasks for ${_selectedDay != null ? "${_selectedDay!.day}/${_selectedDay!.month}/${_selectedDay!.year}" : "today"}",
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

            // Task list
            if (_tasks.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.04),
                child: Center(
                  child: Text(
                    "No tasks for this date",
                    style: GoogleFonts.poppins(
                      color: Colors.grey,
                      fontSize: screenWidth * 0.04,
                    ),
                  ),
                ),
              )
            else
              ..._tasks.map((task) {
                return Container(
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
                          onChanged: (_) => _toggleTask(task.id!),
                          activeColor: Colors.orange,
                        ),
                        Expanded(
                          child: Text(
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
                        ),
                        GestureDetector(
                          onTap: () => _removeTask(task.id!),
                          child: Icon(
                            Icons.delete_outline,
                            color: Colors.grey,
                            size: screenWidth * 0.055,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
