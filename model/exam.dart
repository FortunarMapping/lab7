class Exam {
  final String id;
  final String courseCode;
  final String studentCode;
  final String point;
  Exam({
    required this.id,
    required this.courseCode,
    required this.studentCode,
    required this.point,
  });
  // ส่วนของ name constructor ทีÉจะแปลง json string มาเป็น Course object
  factory Exam.fromJson(Map<String, dynamic> json) {
    return Exam(
      id: json['id'],
      courseCode: json['course_code'],
      studentCode: json['student_code'],
      point: json['point'],
    );
  }
}
