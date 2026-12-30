import 'course_model.dart';

class CartItemModel {
  final CourseModel course;
  bool isSelected;

  CartItemModel({
    required this.course,
    this.isSelected = false,
  });
}
