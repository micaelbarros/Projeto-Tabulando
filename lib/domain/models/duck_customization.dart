/// Hat options worn on top of the Duck mascot.
enum DuckHat {
  none(label: 'Sem chapéu', emoji: '✨'),
  cap(label: 'Boné', emoji: '🧢'),
  wizard(label: 'Mago', emoji: '🧙'),
  crown(label: 'Coroa', emoji: '👑'),
  gradCap(label: 'Formatura', emoji: '🎓'),
  partyHat(label: 'Festa', emoji: '🥳');

  const DuckHat({required this.label, required this.emoji});

  final String label;
  final String emoji;

  static DuckHat fromName(String? value) {
    for (final DuckHat item in DuckHat.values) {
      if (item.name == value) return item;
    }
    return DuckHat.none;
  }
}

/// Outfit / neck / chest clothing options for the Duck mascot.
enum DuckOutfit {
  classic(label: 'Lenço Verde', emoji: '🧣'),
  superhero(label: 'Super-Pato', emoji: '🦸'),
  bowtie(label: 'Gravata', emoji: '🎀'),
  astronaut(label: 'Astronauta', emoji: '🚀'),
  jersey(label: 'Camisa 10', emoji: '⚽');

  const DuckOutfit({required this.label, required this.emoji});

  final String label;
  final String emoji;

  static DuckOutfit fromName(String? value) {
    for (final DuckOutfit item in DuckOutfit.values) {
      if (item.name == value) return item;
    }
    return DuckOutfit.classic;
  }
}

/// Face & aura accessory options for the Duck mascot.
enum DuckAccessory {
  none(label: 'Nenhum', emoji: '😊'),
  glasses(label: 'Óculos Gênio', emoji: '🤓'),
  sunglasses(label: 'Óculos Sol', emoji: '🕶️'),
  headphones(label: 'Fone Gamer', emoji: '🎧'),
  starAura(label: 'Brilho Estelar', emoji: '🌟');

  const DuckAccessory({required this.label, required this.emoji});

  final String label;
  final String emoji;

  static DuckAccessory fromName(String? value) {
    for (final DuckAccessory item in DuckAccessory.values) {
      if (item.name == value) return item;
    }
    return DuckAccessory.none;
  }
}

/// Frame/ring color themes around the Duck mascot badge.
enum DuckBackdrop {
  sunny(label: 'Amarelo', colorValue: 0xFFFFD43B, tintValue: 0xFFFFF9E0),
  meadow(label: 'Verde', colorValue: 0xFF58CC02, tintValue: 0xFFF2FCE8),
  sky(label: 'Azul Céu', colorValue: 0xFF1CB0F6, tintValue: 0xFFE8F7FE),
  violet(label: 'Roxo', colorValue: 0xFF7C3AED, tintValue: 0xFFF3E8FF),
  tangerine(label: 'Laranja', colorValue: 0xFFFF9600, tintValue: 0xFFFFF4E5),
  pink(label: 'Rosa', colorValue: 0xFFEC4899, tintValue: 0xFFFCE7F3);

  const DuckBackdrop({
    required this.label,
    required this.colorValue,
    required this.tintValue,
  });

  final String label;
  final int colorValue;
  final int tintValue;

  static DuckBackdrop fromName(String? value) {
    for (final DuckBackdrop item in DuckBackdrop.values) {
      if (item.name == value) return item;
    }
    return DuckBackdrop.sunny;
  }
}

/// Persisted customization state for the student's Duck mascot.
class DuckCustomization {
  const DuckCustomization({
    this.hat = DuckHat.none,
    this.outfit = DuckOutfit.classic,
    this.accessory = DuckAccessory.none,
    this.backdrop = DuckBackdrop.sunny,
  });

  final DuckHat hat;
  final DuckOutfit outfit;
  final DuckAccessory accessory;
  final DuckBackdrop backdrop;

  DuckCustomization copyWith({
    DuckHat? hat,
    DuckOutfit? outfit,
    DuckAccessory? accessory,
    DuckBackdrop? backdrop,
  }) {
    return DuckCustomization(
      hat: hat ?? this.hat,
      outfit: outfit ?? this.outfit,
      accessory: accessory ?? this.accessory,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'hat': hat.name,
      'outfit': outfit.name,
      'accessory': accessory.name,
      'backdrop': backdrop.name,
    };
  }

  factory DuckCustomization.fromJson(Map<String, Object?> json) {
    return DuckCustomization(
      hat: DuckHat.fromName(json['hat'] as String?),
      outfit: DuckOutfit.fromName(json['outfit'] as String?),
      accessory: DuckAccessory.fromName(json['accessory'] as String?),
      backdrop: DuckBackdrop.fromName(json['backdrop'] as String?),
    );
  }
}
