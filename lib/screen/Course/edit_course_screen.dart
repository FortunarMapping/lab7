import 'dart:convert';
import 'package:flutter/material.dart';
import '../../model/course.dart';
import 'package:http/http.dart' as http;

class EditCourseScreen extends StatefulWidget {
  final Course? course;
  const EditCourseScreen({super.key, this.course});
  @override
  State<EditCourseScreen> createState() => _EditCourseScreenState();
}

class _EditCourseScreenState extends State<EditCourseScreen> {
  Course? course;
  TextEditingController nameController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController creditController = TextEditingController();
  @override
  void initState() {
    print("initState"); // สาํ หรบั ทดสอบ
    super.initState();
    course = widget.course!;
    codeController.text = course!.courseCode;
    nameController.text = course!.courseName;
    creditController.text = course!.credit;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Course"),
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await updateCourse(
                Course(
                  courseCode: course!.courseCode,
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
              enabled: false,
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

Future<int> updateCourse(Course course) async {
  final response = await http.put(
    Uri.parse(
      'http://10.189.141.53:8080/api/course.php?course_code=' +
          course.courseCode,
    ),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'course_code': course.courseCode,
      'course_name': course.courseName,
      'credit': course.credit,
    }),
  );
  if (response.statusCode == 200) {
    // If the server did return a 200 OK response,
    // then parse the JSON.
    return response.statusCode;
  } else {
    // If the server did not return a 200 OK response,
    // then throw an exception.
    throw Exception('Failed to update course.');
  }
}
