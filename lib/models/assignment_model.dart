class AssignmentModel {
  final String id;
  final String title;
  final String course;
  final String dueDate;
  final String status;
  final String priority;

  AssignmentModel({
    required this.id,

    required this.title,

    required this.course,

    required this.dueDate,

    required this.status,

    required this.priority,
  });

  factory AssignmentModel.fromMap(Map<String, dynamic> data, String id) {
    return AssignmentModel(
      id: id,

      title: data["title"] ?? "",

      course: data["course"] ?? "",

      dueDate: data["dueDate"] ?? "",

      status: data["status"] ?? "Pending",

      priority: data["priority"] ?? "Medium",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "title": title,

      "course": course,

      "dueDate": dueDate,

      "status": status,

      "priority": priority,
    };
  }
}
