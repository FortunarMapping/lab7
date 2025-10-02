import 'dart:convert';
import 'package:flutter/material.dart';
import '../../model/exam.dart';
import 'package:http/http.dart' as http;

class EditExamScreen extends StatefulWidget {
  final Exam? exam;
  const EditExamScreen({super.key, this.exam});
  @override
  State<EditExamScreen> createState() => _EditExamScreenState();
}

class _EditExamScreenState extends State<EditExamScreen> {
  Exam? exam;
  TextEditingController codeController = TextEditingController();
  String nameController = "";
  String courseController = "";
  TextEditingController pointController = TextEditingController();
  @override
  void initState() {
    print("initState"); // สาํ หรบั ทดสอบ
    super.initState();
    exam = widget.exam!;
    codeController.text = exam!.id;
    courseController = exam!.courseCode;
    nameController = exam!.studentCode;
    pointController.text = exam!.point;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Exam"),
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await updateExam(
                Exam(
                  id: exam!.id,
                  courseCode: courseController,
                  studentCode: nameController,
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
            DropdownButtonFormField<String>(
              value: courseController,
              onChanged: (String? value) {
                setState(() {
                  courseController = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Course code',
                border: OutlineInputBorder(),
              ),
              items: ['F', 'M'].map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Row(
                    children: [const SizedBox(width: 10), Text(value)],
                  ),
                );
              }).toList(),
            ),
            DropdownButtonFormField<String>(
              value: nameController,
              onChanged: (String? value) {
                setState(() {
                  nameController = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Student code',
                border: OutlineInputBorder(),
              ),
              items: ['F', 'M'].map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Row(
                    children: [const SizedBox(width: 10), Text(value)],
                  ),
                );
              }).toList(),
            ),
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

Future<int> updateExam(Exam exam) async {
  final response = await http.put(
    Uri.parse(
      'http://172.16.44.23:8080/api/exam.php?exam_code=' +
          exam.id,
    ),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'exam_code': exam.courseCode,
      'exam_name': exam.studentCode,
      'gender': exam.point,
    }),
  );
  if (response.statusCode == 200) {
    // If the server did return a 200 OK response,
    // then parse the JSON.
    return response.statusCode;
  } else {
    // If the server did not return a 200 OK response,
    // then throw an exception.
    throw Exception('Failed to update exam.');
  }
}
