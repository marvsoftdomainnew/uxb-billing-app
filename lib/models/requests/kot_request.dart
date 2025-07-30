class KotRequest {
  final bool isKot;

  KotRequest({required this.isKot});

  Map<String, dynamic> toJson() {
    return {
      'isKot': isKot,
    };
  }
}
