import 'dart:convert';
import 'package:flutter/material.dart';
import '../../model/course.dart';
import 'package:http/http.dart' as http;

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});
  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  Course? course;
  TextEditingController nameController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController creditController = TextEditingController();
  @override
  void initState() {
    print("initState"); // สาํ หรบั ทดสอบ
    course = Course(courseCode: "", courseName: "", credit: "M");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Course"),
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await insertCourse(
                Course(
                  courseCode: codeController.text,
                  courseName: nameController.text,
                  credit: creditController.text,
                ),
              );
              if (rt != 0) {
                Navigator.pop(context, true);
              }
            },
            icon: const Icon(Icons.save),
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(5.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Course Code',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Course Name',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: creditController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Credit',
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

Future<int> insertCourse(Course course) async {
  final response = await http.post(
    Uri.parse('http://10.189.141.53:8080/api/course.php'),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'course_code': course.courseCode,
      'course_name': course.courseName,
      'credit': course.credit,
    }),
  );
  return response.statusCode;
}
