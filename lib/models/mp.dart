class MP {
  final String mpId;
  final String name;
  final String constituency;
  double taDAUsed;
  double heUsed;

  MP({
    required this.mpId,
    required this.name,
    required this.constituency,
    this.taDAUsed = 0,
    this.heUsed = 0,
  });

  factory MP.fromMap(Map<String, dynamic> map, String id) {
    return MP(
      mpId: id,
      name: map['name'] ?? '',
      constituency: map['constituency'] ?? '',
      taDAUsed: (map['taDAUsed'] ?? 0).toDouble(),
      heUsed: (map['heUsed'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'constituency': constituency,
      'taDAUsed': taDAUsed,
      'heUsed': heUsed,
    };
  }
}
