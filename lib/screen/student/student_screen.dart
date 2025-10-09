import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '/model/student.dart';
import '/model/course.dart';
import '../Exam_results/exam_screen.dart';
import 'add_student_screen.dart';
import 'edit_student_screen.dart';

class StudentScreen extends StatefulWidget {
  static const routeName = '/';
  const StudentScreen({Key? key}) : super(key: key);
  @override
  State<StatefulWidget> createState() {
    return _StudentScreenState();
  }
}

class _StudentScreenState extends State<StudentScreen> {
  // กาํนหดตวัแปรขอ้ มูล students
  late Future<List<Student>> students;
  late Future<List<Course>> courses;
  @override
  void initState() {
    print("initState"); // สาํ หรบั ทดสอบ
    super.initState();
    students = fetchStudents();
    courses = fetchCourses();
  }

  void _refreshData() {
    setState(() {
      print("setState"); // สาํ หรบั ทดสอบ
      students = fetchStudents();
      courses = fetchCourses();
    });
  }

  @override
  Widget build(BuildContext context) {
    print("build"); // สาํ หรบั ทดสอบ
    return Scaffold(
      appBar: AppBar(
        title: Text('Student'),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AddStudentScreen()),
              );
              if (result == true) {
                setState(() {
                  students = fetchStudents();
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
            ),const Divider(),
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
                            builder: (context) => ExamScreen(courseCode: s.courseCode),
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
        child: FutureBuilder<List<Student>>(
          // ชนิดของขอ้ มูล
          future: students, // ขอ้ มูล Future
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
                                title: Text(snapshot.data![index].studentName),
                                subtitle: Text(
                                  snapshot.data![index].studentCode,
                                ),
                                trailing: Wrap(
                                  children: [
                                    IconButton(
                                      onPressed: () async {
                                        // รอผลจากหน้าที่แก้ไข
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                EditStudentScreen(
                                                  student:
                                                      snapshot.data![index],
                                                ),
                                          ),
                                        );
                                        // ถ้ามีการแก้ไข ให้รีเฟรช list
                                        if (result == true) {
                                          setState(() {
                                            students = fetchStudents();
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
                                                      await deleteStudent(
                                                        snapshot.data![index],
                                                      );
                                                      setState(() {
                                                        students =
                                                            fetchStudents();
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

// สรัางฟังกช์ นัÉ ดึงขอ้ มูล คืนค่ากลบั มาเป็นขอ้ มูล Future ประเภท List ของ Student
Future<List<Student>> fetchStudents() async {
  // ทาํการดึงขอ้ มูลจาก server ตาม url ทีÉกาํหนด
  final response = await http.get(
    Uri.parse('http://10.189.141.53:8080/api/student.php'),
  );
  // เมืÉอมีขอ้ มูลกลบั มา
  if (response.statusCode == 200) {
    // ส่งขอ้ มูลทÉเป็ น ี JSON String data ไปทาํการแปลง เป็นขอ้ มูล List<Student
    // โดยใชค้าํสัÉง compute ทาํงานเบÊืองหลงั เรียกใชฟ้ ังกช์ นชื ัÉ Éอ parsestudents
    // ส่งขอ้ มูล JSON String data ผา่ นตวัแปร response.body
    return compute(parsestudents, response.body);
  } else {
    // กรณี error
    throw Exception('Failed to load Student');
  }
}

// ฟังกช์ นÉัแปลงขอ้ มูล JSON String data เป็ น เป็นขอ้ มูล List<Student>
List<Student> parsestudents(String responseBody) {
  final parsed = jsonDecode(responseBody).cast<Map<String, dynamic>>();
  return parsed.map<Student>((json) => Student.fromJson(json)).toList();
}

Future<List<Course>> fetchCourses() async {
  final response = await http.get(
    Uri.parse('http://10.189.141.53:8080/api/course.php'),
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

Future<int> deleteStudent(Student student) async {
  final response = await http.delete(
    Uri.parse(
      'http://10.189.141.53:8080/api/student.php?student_code=${student.studentCode}',
    ),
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
    throw Exception('Failed to delete student.');
  }
}
