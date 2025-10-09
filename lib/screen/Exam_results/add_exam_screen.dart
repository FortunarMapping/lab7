import 'dart:convert';
import 'package:flutter/material.dart';
import '../../model/exam.dart';
import '../../model/course.dart';
import '../../model/student.dart';
import 'package:http/http.dart' as http;

class AddExamScreen extends StatefulWidget {
  final String? courseCode;
  const AddExamScreen({super.key, this.courseCode});
  @override
  State<AddExamScreen> createState() => _AddExamScreenState();
}

class _AddExamScreenState extends State<AddExamScreen> {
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
    exam = Exam(id: "", courseCode: "", studentCode: "", point: "M");
    selectedCourse = widget.courseCode;

    fetchCourses();
    fetchStudent();
    super.initState();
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
  Future<void> fetchStudent() async {
    final response = await http.get(
      Uri.parse("http://10.189.141.53:8080/api/Student.php"),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      // ✅ กรองไม่ให้ซ้ำด้วย courseCode
      final uniqueCodes = data.map((e) => e['student_code']).toSet().toList();

      setState(() {
        studentList = uniqueCodes
            .map((code) => Student(studentCode: code, studentName: "", gender: ""))
            .toList();
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Exam result"),
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await insertExam(
                Exam(
                  id: codeController.text,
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
            // ✅ Dropdown สำหรับเลือก course code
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
    Uri.parse('http://10.189.141.53:8080/api/exam.php'),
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
