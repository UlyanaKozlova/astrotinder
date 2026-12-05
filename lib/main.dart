import 'package:flutter/material.dart';

void main() => runApp(const AstroTinderApp());

enum ZodiacElement {
  fire('Огонь', 'Огня'),
  earth('Земля', 'Земли'),
  air('Воздух', 'Воздуха'),
  water('Вода', 'Воды');

  const ZodiacElement(this.label, this.genitive);

  final String label;
  final String genitive;
}

enum ZodiacSign {
  aries('Овен', ZodiacElement.fire),
  taurus('Телец', ZodiacElement.earth),
  gemini('Близнецы', ZodiacElement.air),
  cancer('Рак', ZodiacElement.water),
  leo('Лев', ZodiacElement.fire),
  virgo('Дева', ZodiacElement.earth),
  libra('Весы', ZodiacElement.air),
  scorpio('Скорпион', ZodiacElement.water),
  sagittarius('Стрелец', ZodiacElement.fire),
  capricorn('Козерог', ZodiacElement.earth),
  aquarius('Водолей', ZodiacElement.air),
  pisces('Рыбы', ZodiacElement.water);

  const ZodiacSign(this.label, this.element);

  final String label;
  final ZodiacElement element;
}

const userZodiacSign = ZodiacSign.libra;

class Profile {
  const Profile({
    required this.name,
    required this.zodiacSign,
    required this.bio,
    required this.likedYou,
  });

  final String name;
  final ZodiacSign zodiacSign;
  final String bio;
  final bool likedYou;
}

const profiles = [
  Profile(
    name: 'Саша',
    zodiacSign: ZodiacSign.taurus,
    bio: 'Любит кофе и утренние прогулки',
    likedYou: false,
  ),
  Profile(
    name: 'Миша',
    zodiacSign: ZodiacSign.gemini,
    bio: 'Собирает настолки и ходит на квизы',
    likedYou: true,
  ),
  Profile(
    name: 'Аня',
    zodiacSign: ZodiacSign.leo,
    bio: 'Фотографирует город и ищет новые выставки',
    likedYou: true,
  ),
];

class AstroTinderApp extends StatelessWidget {
  const AstroTinderApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Астротиндер',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
      scaffoldBackgroundColor: const Color(0xFFF9F7FF),
    ),
    home: const ProfilesPage(),
  );
}

class ProfilesPage extends StatefulWidget {
  const ProfilesPage({super.key});

  @override
  State<ProfilesPage> createState() => _ProfilesPageState();
}

class _ProfilesPageState extends State<ProfilesPage> {
  int _profileIndex = 0;
  bool _openingMatch = false;

  void _nextProfile(int displayedIndex) {
    if (displayedIndex != _profileIndex || _openingMatch) return;
    setState(() => _profileIndex++);
  }

  Future<void> _likeProfile(int displayedIndex) async {
    if (displayedIndex != _profileIndex || _openingMatch) return;
    final profile = profiles[displayedIndex];
    if (!profile.likedYou) {
      _nextProfile(displayedIndex);
      return;
    }

    _openingMatch = true;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => MatchPage(profile: profile)),
    );
    if (!mounted) return;
    _openingMatch = false;
    _nextProfile(displayedIndex);
  }

  @override
  Widget build(BuildContext context) {
    final hasProfile = _profileIndex < profiles.length;
    final displayedIndex = _profileIndex;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9E1FF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFF6750A4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Астротиндер',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ваш знак — ${userZodiacSign.label}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF625C73),
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (hasProfile) ...[
                    _ProfileCard(profile: profiles[displayedIndex]),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('skip_button'),
                            onPressed: () => _nextProfile(displayedIndex),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Пропустить'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            key: const Key('like_button'),
                            onPressed: () => _likeProfile(displayedIndex),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Лайк'),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    _EndOfProfiles(
                      onReplay: () => setState(() => _profileIndex = 0),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    margin: EdgeInsets.zero,
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 190,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF7354B8), Color(0xFFB88CDA)],
            ),
          ),
          child: Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: Colors.white.withValues(alpha: 0.9),
              child: Text(
                profile.name[0],
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: const Color(0xFF6750A4),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                key: const Key('profile_name'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1ECFC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  profile.zodiacSign.label,
                  style: const TextStyle(
                    color: Color(0xFF6750A4),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(profile.bio, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    ),
  );
}

class _EndOfProfiles extends StatelessWidget {
  const _EndOfProfiles({required this.onReplay});

  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        children: [
          const Icon(
            Icons.nights_stay_rounded,
            size: 56,
            color: Color(0xFF8A6BC2),
          ),
          const SizedBox(height: 18),
          Text(
            'Анкеты закончились',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('replay_button'),
            onPressed: onReplay,
            child: const Text('Посмотреть снова'),
          ),
        ],
      ),
    ),
  );
}

class MatchPage extends StatelessWidget {
  const MatchPage({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: Colors.transparent),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CircleAvatar(
                  radius: 52,
                  backgroundColor: Color(0xFFE9E1FF),
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 52,
                    color: Color(0xFF8757B7),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'У вас мэтч!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Вы и ${profile.name} понравились друг другу',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF625C73),
                  ),
                ),
                const SizedBox(height: 24),
                _AstroBreakdown(profile: profile),
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('continue_button'),
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Продолжить'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _AstroBreakdown extends StatelessWidget {
  const _AstroBreakdown({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final userElement = userZodiacSign.element;
    final profileSign = profile.zodiacSign;
    final explanation = userElement == profileSign.element
        ? 'Оба знака относятся к стихии ${userElement.genitive}'
        : 'Ваши знаки относятся к разным стихиям';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Астроразбор',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Text('Ваш знак', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(
            '${userZodiacSign.label} — ${userElement.label}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Text(profile.name, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(
            '${profileSign.label} — ${profileSign.element.label}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Text(
            explanation,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF625C73)),
          ),
        ],
      ),
    );
  }
}
