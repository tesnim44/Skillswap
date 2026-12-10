import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skillswap_mobile/core/theme/app_colors.dart';
import 'package:skillswap_mobile/widgets/common/app_logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppLogo(),
                    const SizedBox(height: 56),
                    _Hero(
                        onSignup: () => context.go('/signup'),
                        onLogin: () => context.go('/login')),
                    const SizedBox(height: 72),
                    const _SectionTitle(
                        kicker: 'SIMPLE ET HUMAIN', title: 'Comment ça marche'),
                    const SizedBox(height: 24),
                    const _Steps(),
                    const SizedBox(height: 72),
                    const _SectionTitle(
                        kicker: 'À EXPLORER', title: 'Explorer les catégories'),
                    const SizedBox(height: 24),
                    const _Categories(),
                    const SizedBox(height: 72),
                    _CallToAction(onTap: () => context.go('/signup')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onSignup, required this.onLogin});

  final VoidCallback onSignup;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
          height: 1.1,
        );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(999)),
              child: const Text('Une communauté qui avance ensemble',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ),
            const SizedBox(height: 24),
            Text.rich(TextSpan(style: title, children: const [
              TextSpan(text: 'Échangez vos compétences,\n'),
              TextSpan(text: 'grandissez ensemble'),
            ])),
            const SizedBox(height: 20),
            const Text(
                'LinkUp relie les étudiants qui souhaitent apprendre, transmettre et progresser grâce à l’entraide.',
                style: TextStyle(
                    color: AppColors.inkSoft, fontSize: 17, height: 1.5)),
            const SizedBox(height: 28),
            Wrap(spacing: 12, runSpacing: 12, children: [
              FilledButton(onPressed: onSignup, child: const Text('Commencer')),
              OutlinedButton(
                  onPressed: onLogin, child: const Text('Se connecter')),
            ]),
          ],
        );
        final panel = Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: AppColors.brandTint,
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(12)),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 12,
                      offset: Offset(0, 4))
                ]),
            child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _IconTile(icon: Icons.handshake_rounded),
                  SizedBox(height: 20),
                  Text('Votre savoir a de la valeur',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                  SizedBox(height: 10),
                  Text(
                      'Proposez ce que vous maîtrisez et découvrez les compétences qui vous inspirent.',
                      style: TextStyle(color: AppColors.inkSoft, height: 1.5)),
                ]),
          ),
        );
        return compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [copy, const SizedBox(height: 32), panel])
            : Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(flex: 6, child: copy),
                const SizedBox(width: 48),
                Expanded(flex: 4, child: panel)
              ]);
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.kicker, required this.title});
  final String kicker;
  final String title;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(kicker,
            style: const TextStyle(
                color: AppColors.inkMuted,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2)),
        const SizedBox(height: 6),
        Text(title,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800, color: AppColors.ink))
      ]);
}

class _Steps extends StatelessWidget {
  const _Steps();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          const cards = [
            _InfoCard(
                number: '01',
                title: 'Partagez vos compétences',
                description:
                    'Présentez ce que vous aimez transmettre et ce que vous souhaitez apprendre.'),
            _InfoCard(
                number: '02',
                title: 'Trouvez votre match',
                description:
                    'Repérez les étudiants dont les savoir-faire complètent les vôtres.'),
            _InfoCard(
                number: '03',
                title: 'Échangez et progressez',
                description:
                    'Organisez un échange enrichissant, à votre rythme et sans frais.'),
          ];

          // A one-column GridView gives cards a fixed, too-small height.
          // Keep their natural height on phones instead.
          if (constraints.maxWidth < 620) {
            return Column(
              children: [
                cards[0],
                SizedBox(height: 16),
                cards[1],
                SizedBox(height: 16),
                cards[2],
              ],
            );
          }

          return GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            mainAxisExtent: 270,
            children: cards,
          );
        },
      );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(
      {required this.number, required this.title, required this.description});
  final String number, title, description;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(24),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _NumberTile(number: number),
            const SizedBox(height: 20),
            Text(title,
                style: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 19)),
            const SizedBox(height: 8),
            Text(description,
                style: const TextStyle(color: AppColors.inkSoft, height: 1.5))
          ])));
}

class _Categories extends StatelessWidget {
  const _Categories();
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final count = constraints.maxWidth < 520
            ? 2
            : constraints.maxWidth < 850
                ? 3
                : 6;
        return GridView.count(
            crossAxisCount: count,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 154,
            children: const [
              _Category(
                  label: 'Technologie',
                  icon: Icons.code_rounded,
                  background: Color(0xFFDBEAFE),
                  foreground: Color(0xFF3B82F6)),
              _Category(
                  label: 'Musique',
                  icon: Icons.music_note_rounded,
                  background: Color(0xFFF3E8FF),
                  foreground: Color(0xFFA855F7)),
              _Category(
                  label: 'Langues',
                  icon: Icons.translate_rounded,
                  background: Color(0xFFD1FAE5),
                  foreground: Color(0xFF10B981)),
              _Category(
                  label: 'Art & Design',
                  icon: Icons.palette_outlined,
                  background: Color(0xFFFCE7F3),
                  foreground: Color(0xFFEC4899)),
              _Category(
                  label: 'Académique',
                  icon: Icons.school_rounded,
                  background: Color(0xFFFEF3C7),
                  foreground: Color(0xFFF59E0B)),
              _Category(
                  label: 'Autres',
                  icon: Icons.category_outlined,
                  background: Color(0xFFCFFAFE),
                  foreground: Color(0xFF06B6D4))
            ]);
      });
}

class _Category extends StatelessWidget {
  const _Category(
      {required this.label,
      required this.icon,
      required this.background,
      required this.foreground});
  final String label;
  final IconData icon;
  final Color background, foreground;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: background, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: foreground)),
            const SizedBox(height: 14),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 12))
          ])));
}

class _CallToAction extends StatelessWidget {
  const _CallToAction({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      decoration: BoxDecoration(
          color: AppColors.ink, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        const Text('Prêt à apprendre autrement ?',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        const Text(
            'Rejoignez une communauté d’étudiants qui s’entraident pour aller plus loin.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFD6D3D1))),
        const SizedBox(height: 24),
        FilledButton(onPressed: onTap, child: const Text('Créer mon compte'))
      ]));
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
          color: AppColors.brand, borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, color: AppColors.ink));
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({required this.number});
  final String number;
  @override
  Widget build(BuildContext context) => Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: AppColors.brand, borderRadius: BorderRadius.circular(8)),
      child: Text(number,
          style: const TextStyle(
              color: AppColors.ink, fontWeight: FontWeight.w800)));
}
