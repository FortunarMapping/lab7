import 'package:flutter/material.dart';
import 'package:lab7_102/screen/Course/Course_screen.dart';
import 'package:lab7_102/screen/Exam_results/exam_screen.dart';
import 'screen/student/student_screen.dart';

void main() {
  runApp(MyApp());
}

// ส่วนของ Stateless widget
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student',
      initialRoute: '/', // สามารถใช้ home แทนได้
      routes: {
        '/': (context) => StudentScreen(),
        '/second': (context) => CourseScreen(),
        '/third': (context) => ExamScreen(),
      },
      // home: StudentScreen(),
    );
  }
}
