/// Gamified achievement/medal unlocked by student milestones.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.colorValue,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final int colorValue;

  static const String firstQuack = 'first_quack';
  static const String comboMaster = 'combo_master';
  static const String perfectTable = 'perfect_table';
  static const String speedDuck = 'speed_duck';
  static const String mixedHero = 'mixed_hero';
  static const String starCollector = 'star_collector';

  static const List<Achievement> catalog = <Achievement>[
    Achievement(
      id: firstQuack,
      title: 'Primeiro Quack!',
      description: 'Complete seu primeiro desafio de tabuada.',
      emoji: '🐣',
      colorValue: 0xFF58CC02,
    ),
    Achievement(
      id: comboMaster,
      title: 'Combo Turbinado',
      description: 'Acerte 5 perguntas seguidas sem errar.',
      emoji: '🔥',
      colorValue: 0xFFFF9600,
    ),
    Achievement(
      id: perfectTable,
      title: 'Tabuada Perfeita',
      description: 'Faça 100% de acertos em uma rodada.',
      emoji: '👑',
      colorValue: 0xFFFFD43B,
    ),
    Achievement(
      id: speedDuck,
      title: 'Pato Velocista',
      description: 'Conclua o modo Turbo com pelo menos 70% de acertos.',
      emoji: '⚡',
      colorValue: 0xFF1CB0F6,
    ),
    Achievement(
      id: mixedHero,
      title: 'Mestre do Misto',
      description: 'Ganhe 2 ou 3 estrelas no Desafio Misto (1 ao 10).',
      emoji: '🚀',
      colorValue: 0xFF7C3AED,
    ),
    Achievement(
      id: starCollector,
      title: 'Caçador de Estrelas',
      description: 'Conquiste 15 estrelas nas tabuadas.',
      emoji: '⭐',
      colorValue: 0xFFEC4899,
    ),
  ];

  static Achievement? byId(String id) {
    for (final Achievement item in catalog) {
      if (item.id == id) return item;
    }
    return null;
  }
}
