import 'dart:convert';
import 'package:flutter/material.dart';
import '../../model/exam.dart';
import '../../model/course.dart';
import '../../model/student.dart';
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
  TextEditingController pointController = TextEditingController();
  List<Student> studentList = []; // ✅ เก็บ course จาก DB
  String? selectedStudent;
  List<Course> courseList = []; // ✅ เก็บ course จาก DB
  String? selectedCourse;
  @override
  void initState() {
    print("initState"); // สาํ หรบั ทดสอบ
    super.initState();
    exam = widget.exam!;
    codeController.text = exam!.id;
    selectedStudent = exam!.studentCode;
    selectedCourse = exam!.courseCode;
    pointController.text = exam!.point;

    fetchCourses();
    fetchStudents();
  }

  Future<void> fetchCourses() async {
    final response = await http.get(
      Uri.parse("http://10.189.141.53:8080/api/course.php"),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      // ✅ กรองไม่ให้ซ้ำด้วย courseCode
      final uniqueCodes = data.map((e) => e['course_code']).toSet().toList();

      setState(() {
        courseList = uniqueCodes
            .map((code) => Course(courseCode: code, courseName: "", credit: ""))
            .toList();
      });
    }
  }

  Future<void> fetchStudents() async {
    final response = await http.get(
      Uri.parse("http://10.189.141.53:8080/api/Student.php"),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      // ✅ กรองไม่ให้ซ้ำด้วย courseCode
      final uniqueCodes = data.map((e) => e['student_code']).toSet().toList();

      setState(() {
        studentList = uniqueCodes
            .map(
              (code) => Student(studentCode: code, studentName: "", gender: ""),
            )
            .toList();
      });
    }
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
                  courseCode: selectedCourse ?? "",
                  studentCode: selectedStudent ?? "",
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
              value: selectedStudent,
              items: studentList.map((s) {
                return DropdownMenuItem<String>(
                  value: s.studentCode,
                  child: Text(s.studentCode),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedStudent = value;
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Student Code",
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedCourse,
              items: courseList.map((c) {
                return DropdownMenuItem<String>(
                  value: c.courseCode,
                  child: Text(c.courseCode),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCourse = value;
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Course Code",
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

Future<int> updateExam(Exam exam) async {
  final response = await http.put(
    Uri.parse('http://10.189.141.53:8080/api/exam.php?id=${exam.id}'),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'course_code': exam.courseCode,
      'student_code': exam.studentCode,
      'point': exam.point,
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
