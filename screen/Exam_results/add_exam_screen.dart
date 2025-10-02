import 'dart:convert';
import 'package:flutter/material.dart';
import '../../model/exam.dart';
import 'package:http/http.dart' as http;

class AddExamScreen extends StatefulWidget {
  const AddExamScreen({super.key});
  @override
  State<AddExamScreen> createState() => _AddExamScreenState();
}

class _AddExamScreenState extends State<AddExamScreen> {
  Exam? exam;
  TextEditingController nameController = TextEditingController();
  TextEditingController courseController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController pointController = TextEditingController();
  @override
  void initState() {
    print("initState"); // สาํ หรบั ทดสอบ
    exam = Exam(id: "",courseCode: "", studentCode: "", point: "M");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Exam"),
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await insertExam(
                Exam(
                  id: codeController.text,
                  courseCode: courseController.text,
                  studentCode: nameController.text,
                  point: pointController.text,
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
                labelText: 'Student code',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: pointController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Point',
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

Future<int> insertExam(Exam exam) async {
  final response = await http.post(
    Uri.parse('http://172.16.44.23:8080/api/exam.php'),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'course_code': exam.courseCode,
      'student_code': exam.studentCode,
      'point': exam.point,
    }),
  );
  return response.statusCode;
}
