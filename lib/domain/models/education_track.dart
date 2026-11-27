/// Stages of the Brazilian school curriculum supported by Tabulando.
enum EducationStage {
  fundamental1,
  fundamental2,
  ensinoMedio,
}

/// Represents a learning world/track so the app scales cleanly from
/// Ensino Fundamental to Ensino Médio.
class EducationTrack {
  const EducationTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.stage,
    required this.isUnlocked,
    required this.badgeText,
    required this.upcomingTopics,
  });

  final String id;
  final String title;
  final String subtitle;
  final EducationStage stage;
  final bool isUnlocked;
  final String badgeText;
  final List<String> upcomingTopics;

  static const List<EducationTrack> catalog = <EducationTrack>[
    EducationTrack(
      id: 'fundamental_1',
      title: 'Fundamental I',
      subtitle: 'Tabuada do 1 ao 10 e desafios rápidos',
      stage: EducationStage.fundamental1,
      isUnlocked: true,
      badgeText: 'Ativo',
      upcomingTopics: <String>[
        'Tabuada 1 ao 10',
        'Desafio Misto',
      ],
    ),
    EducationTrack(
      id: 'fundamental_2',
      title: 'Fundamental II',
      subtitle: 'Frações, potências e equações de 1º grau',
      stage: EducationStage.fundamental2,
      isUnlocked: false,
      badgeText: 'Em breve',
      upcomingTopics: <String>[
        'Divisão e Resto',
        'Frações Visuais',
        'Expressões Numéricas',
        'Equações de 1º Grau',
      ],
    ),
    EducationTrack(
      id: 'ensino_medio',
      title: 'Ensino Médio',
      subtitle: 'Funções, Bhaskara, trigonometria e logaritmos',
      stage: EducationStage.ensinoMedio,
      isUnlocked: false,
      badgeText: 'Em breve',
      upcomingTopics: <String>[
        'Equação do 2º Grau (Bhaskara)',
        'Funções Afim e Quadrática',
        'Trigonometria no Triângulo',
        'Logaritmos e Exponenciais',
      ],
    ),
  ];
}
