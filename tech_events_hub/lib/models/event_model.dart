class Event {
  final int id;
  final String name;
  final String description;
  final String? date;
  final String? imageUrl;

  Event({
    required this.id,
    required this.name,
    required this.description,
    this.date,
    this.imageUrl,
  });

  factory Event.fromJson(Map<String, dynamic> json, String baseUrl) {
    var attr = json['attributes'];
    String? imgPath;

    // Xử lý lấy link ảnh từ Strapi (nếu có)
    if (attr['image']['data'] != null) {
      imgPath = attr['image']['data']['attributes']['url'];
    }

    return Event(
      id: json['id'],
      name: attr['name'] ?? 'Không tên',
      description: attr['description'] ?? '',
      date: attr['date'],
      // Nếu là đường dẫn tương đối thì nối thêm baseUrl
      imageUrl: imgPath != null ? "$baseUrl$imgPath" : null,
    );
  }
}
