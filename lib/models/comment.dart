import 'package:json_annotation/json_annotation.dart';

part 'comment.g.dart';

@JsonSerializable()
class Comment {
  final int id;
  final String nickname;
  final String avatar;
  final String content;
  final String createDate;
  int like;
  bool isLike;
  final String address;

  Comment(
    this.id,
    this.nickname,
    this.avatar,
    this.content,
    this.createDate,
    this.like,
    this.isLike,
    this.address,
  );

  // Factory constructor for creating a Comment from JSON
  factory Comment.fromJson(Map<String, dynamic> json) => _$CommentFromJson(json);

  // Method for converting Comment to JSON
  Map<String, dynamic> toJson() => _$CommentToJson(this);

  // Copy with method for updating comment
  Comment copyWith({
    int? id,
    String? nickname,
    String? avatar,
    String? content,
    String? createDate,
    int? like,
    bool? isLike,
    String? address,
  }) {
    return Comment(
      id ?? this.id,
      nickname ?? this.nickname,
      avatar ?? this.avatar,
      content ?? this.content,
      createDate ?? this.createDate,
      like ?? this.like,
      isLike ?? this.isLike,
      address ?? this.address,
    );
  }
}