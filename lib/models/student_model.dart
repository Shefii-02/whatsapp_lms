class StudentModel {
  final int    id;
  final String name;
  final String email;
  final String mobile;
  final String? avatar;

  const StudentModel({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    this.avatar,
  });

  factory StudentModel.fromJson(Map<String, dynamic> j) => StudentModel(
    id:     j['id']    as int,
    name:   j['name']  as String,
    email:  j['email'] as String,
    mobile: j['mobile'] as String,
    avatar: j['avatar'] as String?,
  );
}