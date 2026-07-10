class CourseModel {
  final String id;
  final String name;
  final String code;
  final String credits;
  final String semester;

  CourseModel({
    required this.id,

    required this.name,

    required this.code,

    required this.credits,

    required this.semester,
  });

  // Convert Firestore data into Course object
  factory CourseModel.fromMap(Map<String, dynamic> data, String id) {
    return CourseModel(
      id: id,

      name: data["name"] ?? "",

      code: data["code"] ?? "",

      credits: data["credits"] ?? "",

      semester: data["semester"] ?? "",
    );
  }

  // Convert Course object into Firestore data
  Map<String, dynamic> toMap() {
    return {
      "name": name,

      "code": code,

      "credits": credits,

      "semester": semester,
    };
  }
}
