class UpdateCategoryResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final UpdatedData? data;

  UpdateCategoryResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory UpdateCategoryResponse.fromJson(Map<String, dynamic> json) {
    return UpdateCategoryResponse(
      status: json['status'] as bool?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null ? UpdatedData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'statusCode': statusCode,
    'message': message,
    'data': data?.toJson(),
  };
}

class UpdatedData {
  final String? id;
  final String? userId;
  final String? name;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  UpdatedData({
    this.id,
    this.userId,
    this.name,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory UpdatedData.fromJson(Map<String, dynamic> json) {
    return UpdatedData(
      id: json['id'] as String?,
      userId: json['userId'] as String?,
      name: json['name'] as String?,
      status: json['status'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'name': name,
    'status': status,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}
