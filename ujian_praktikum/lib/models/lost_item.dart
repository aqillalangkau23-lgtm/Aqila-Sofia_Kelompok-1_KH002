class LostItem {
  final int id;
  final String itemName;
  final String description;
  final String type; // 'Lost' atau 'Found'
  bool isClaimed;    // false = Belum diambil, true = Sudah diambil
  final double latitude;
  final double longitude;

  LostItem({
    required this.id,
    required this.itemName,
    required this.description,
    this.type = 'Lost',
    this.isClaimed = false,
    this.latitude = 0.0,
    this.longitude = 0.0,
  });

  factory LostItem.fromJson(Map<String, dynamic> json) {
    return LostItem(
      id: json['id'] ?? 0,
      // Mapping dari API jsonplaceholder (/posts) menggunakan title & body
      itemName: json['itemName'] ?? json['title'] ?? '',
      description: json['description'] ?? json['body'] ?? '',
      type: json['type'] ?? ((json['id'] ?? 0) % 2 == 0 ? 'Found' : 'Lost'),
      isClaimed: json['isClaimed'] ?? false,
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemName': itemName,
      'description': description,
      'type': type,
      'isClaimed': isClaimed,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}