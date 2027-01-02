class CartesiaVoiceProfile {
  const CartesiaVoiceProfile({
    required this.id,
    required this.name,
    required this.voiceId,
  });

  final String id;
  final String name;
  final String voiceId;

  Map<String, String> toJson() => {
    'id': id,
    'name': name,
    'voiceId': voiceId,
  };

  factory CartesiaVoiceProfile.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final voiceId = json['voiceId'];
    if (id is! String || name is! String || voiceId is! String) {
      throw const FormatException('Invalid saved Cartesia voice profile.');
    }
    return CartesiaVoiceProfile(
      id: id,
      name: name,
      voiceId: voiceId,
    );
  }
}
