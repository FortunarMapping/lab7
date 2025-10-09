import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '/model/exam.dart';
import '/model/student.dart';
import '/model/course.dart';
import 'add_exam_screen.dart';
import 'edit_exam_screen.dart';

class ExamScreen extends StatefulWidget {
  static const routeName = '/third';
  final String? courseCode;
  const ExamScreen({Key? key, this.courseCode}) : super(key: key);
  @override
  State<StatefulWidget> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  // กาํนหดตวัแปรขอ้ มูล exams
  late Future<List<Exam>> exams;
  late Future<List<Course>> courses;
  late Map<String, String> studentMap = {};
  late Map<String, String> courseMap = {};
  @override
  void initState() {
    print("initState"); // สาํ หรบั ทดสอบ
    super.initState();
    exams = fetchExams(widget.courseCode);
    courses = fetchCourse();
    loadStudents(); // ✅ โหลดรายชื่อนักศึกษา
    loadCourse(); // ✅ โหลดรายชื่อนักศึกษา
  }

  Future<void> loadStudents() async {
    final students = await fetchStudents();
    setState(() {
      studentMap = {for (var s in students) s.studentCode: s.studentName};
    });
  }

  Future<void> loadCourse() async {
    final students = await fetchCourse();
    setState(() {
      courseMap = {for (var s in students) s.courseCode: s.courseName};
    });
  }

  void _refreshData() {
    setState(() {
      print("setState"); // สาํ หรบั ทดสอบ
      exams = fetchExams();
      courses = fetchCourse();
      loadStudents(); //
      loadCourse(); //
    });
  }

  @override
  Widget build(BuildContext context) {
    print("build"); // สาํ หรบั ทดสอบ
    return Scaffold(
      appBar: AppBar(
        title: Text('Exam'),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddExamScreen(
                    courseCode: widget.courseCode, // ✅ ส่ง courseCode ปัจจุบัน
                  ),
                ),
              );
              if (result == true) {
                setState(() {
                  exams = fetchExams();
                });
              }
            },

            icon: Icon(Icons.add),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            SizedBox(
              // กำหนดความสูงเอง
              height: 150, // ปรับตามต้องการ
              child: const DrawerHeader(
                decoration: BoxDecoration(color: Colors.white),
                child: Text(
                  'List',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 25, // ลด font ให้พอดีด้วย
                  ),
                ),
              ),
            ),
            ListTile(
              title: const Text('Student'),
              onTap: () {
                Navigator.pushNamed(context, '/');
              },
            ),
            ListTile(
              title: const Text('Course'),
              onTap: () {
                Navigator.pushNamed(context, '/second');
              },
            ),
            ListTile(
              title: const Text('Exam results'),
              onTap: () {
                Navigator.pushNamed(context, '/third');
              },
            ),
            const Divider(),
            FutureBuilder<List<Course>>(
              future: courses,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CircularProgressIndicator();
                return Column(
                  children: snapshot.data!.map((s) {
                    return ListTile(
                      title: Text('${s.courseCode} - ${s.courseName}'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ExamScreen(courseCode: s.courseCode),
                          ),
                        );
                      },
                    );
                  }).toList(),
                );
              },
            ),
            const Divider(),
          ],
        ),
      ),
      body: Center(
        child: FutureBuilder<List<Exam>>(
          // ชนิดของขอ้ มูล
          future: exams, // ขอ้ มูล Future
          builder: (context, snapshot) {
            print("builder"); // สาํหรับทดสอบ
            print(snapshot.connectionState); // สาํ หรบั ทดสอบ
            // กรณีสถานะเป็น waiting ยงัไม่มีขอ้ มูลแสดงตวั loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }
            if (snapshot.hasData) {
              // กรณีมีขอ้ มูล
              return Column(
                children: [
                  Container(
                    // สร้างส่วน header ของลิสรายการ
                    padding: const EdgeInsets.all(5.0),
                    decoration: BoxDecoration(
                      color: Colors.teal.withAlpha(100),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Total ${snapshot.data!.length} items',
                        ), // แสดงจาํนวนรายการ
                      ],
                    ),
                  ),
                  Expanded(
                    // ส่วนของลิสรายการ
                    child:
                        snapshot.data!.length >
                            0 // กาํหนดเงืÉอนไขตรงนีÊ
                        ? ListView.separated(
                            padding: EdgeInsets.only(bottom: 80),
                            // กรณีมีรายการ แสดงปกติ
                            itemCount: snapshot.data!.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                title: Text(
                                  '${snapshot.data![index].studentCode},${studentMap[snapshot.data![index].studentCode] ?? 'Unknown'}',
                                ),
                                subtitle: Text(
                                  '${snapshot.data![index].courseCode},${courseMap[snapshot.data![index].courseCode] ?? 'Unknown'}',
                                ),
                                trailing: Wrap(
                                  children: [
                                    Text(
                                      '${snapshot.data![index].point} point',
                                    ),
                                    IconButton(
                                      onPressed: () async {
                                        // รอผลจากหน้าที่แก้ไข
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                EditExamScreen(
                                                  exam: snapshot.data![index],
                                                ),
                                          ),
                                        );
                                        // ถ้ามีการแก้ไข ให้รีเฟรช list
                                        if (result == true) {
                                          setState(() {
                                            exams = fetchExams();
                                          });
                                        }
                                      },
                                      icon: Icon(Icons.edit),
                                    ),
                                    IconButton(
                                      onPressed: () async {
                                        await showDialog(
                                          context: context,
                                          builder: (BuildContext context) =>
                                              AlertDialog(
                                                title: Text('Confirm Delete'),
                                                content: Expanded(
                                                  child: Text(
                                                    "Do you want to delete: " +
                                                        snapshot
                                                            .data![index]
                                                            .studentCode,
                                                  ),
                                                ),
                                                actions: <Widget>[
                                                  TextButton(
                                                    child: Text('Delete'),
                                                    style: TextButton.styleFrom(
                                                      foregroundColor:
                                                          Colors.white,
                                                      backgroundColor:
                                                          Colors.redAccent,
                                                    ),
                                                    onPressed: () async {
                                                      await deleteExam(
                                                        snapshot.data![index],
                                                      );
                                                      setState(() {
                                                        exams = fetchExams();
                                                      });
                                                      Navigator.pop(context);
                                                    },
                                                  ),
                                                  TextButton(
                                                    child: Text('Close'),
                                                    style: TextButton.styleFrom(
                                                      foregroundColor:
                                                          Colors.white,
                                                      backgroundColor:
                                                          Colors.blueGrey,
                                                    ),
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                    },
                                                  ),
                                                ],
                                              ),
                                        );
                                      },
                                      icon: Icon(Icons.delete),
                                    ),
                                  ],
                                ),
                              );
                            },
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    const Divider(),
                          )
                        : const Center(
                            child: Text('No items'),
                          ), // กรณีไม่มีรายการ
                  ),
                ],
              );
            } else if (snapshot.hasError) {
              // กรณี error
              return Text('${snapshot.error}');
            }
            // กรณีสถานะเป็น waiting ยงัไม่มีขอ้ มูลแสดงตวั loading
            return const CircularProgressIndicator();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // ปุ่มทดสอบสาํ หรับดึงขอ้ มูลซÊาํ
        onPressed: _refreshData,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

// สรัางฟังกช์ นัÉ ดึงขอ้ มูล คืนค่ากลบั มาเป็นขอ้ มูล Future ประเภท List ของ Exam
Future<List<Exam>> fetchExams([String? courseCode]) async {
  var url = 'http://10.189.141.53:8080/api/exam.php';
  if (courseCode != null) {
    url += '?course_code=$courseCode'; // ✅ ให้ตรงกับ PHP
  }

  final response = await http.get(Uri.parse(url));
  if (response.statusCode == 200) {
    return compute(parseexams, response.body);
  } else {
    throw Exception('Failed to load Exam');
  }
}

List<Exam> parseexams(String responseBody) {
  final parsed = jsonDecode(responseBody).cast<Map<String, dynamic>>();
  return parsed.map<Exam>((json) => Exam.fromJson(json)).toList();
}

// ✅ โหลดข้อมูล Student
Future<List<Student>> fetchStudents() async {
  final response = await http.get(
    Uri.parse('http://10.189.141.53:8080/api/student.php'),
  );
  if (response.statusCode == 200) {
    return compute(parsestudents, response.body);
  } else {
    throw Exception('Failed to load Student');
  }
}

List<Student> parsestudents(String responseBody) {
  final parsed = jsonDecode(responseBody).cast<Map<String, dynamic>>();
  return parsed.map<Student>((json) => Student.fromJson(json)).toList();
}

Future<List<Course>> fetchCourse() async {
  final response = await http.get(
    Uri.parse('http://10.189.141.53:8080/api/Course.php'),
  );
  if (response.statusCode == 200) {
    return compute(parsecourses, response.body);
  } else {
    throw Exception('Failed to load Course');
  }
}

List<Course> parsecourses(String responseBody) {
  final parsed = jsonDecode(responseBody).cast<Map<String, dynamic>>();
  return parsed.map<Course>((json) => Course.fromJson(json)).toList();
}

Future<int> deleteExam(Exam exam) async {
  final response = await http.delete(
    Uri.parse('http://10.189.141.53:8080/api/exam.php?id=${exam.id}'),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
  );
  if (response.statusCode == 200) {
    // If the server did return a 200 OK response,
    // then parse the JSON.
    return response.statusCode;
  } else {
    // If the server did not return a 200 OK response,
    // then throw an exception.
    throw Exception('Failed to delete exam.');
  }
}
