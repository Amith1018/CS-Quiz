import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class NeonAuthShell extends StatelessWidget {
  const NeonAuthShell({
    super.key,
    required this.title,
    required this.accent,
    required this.subtitle,
    required this.form,
    this.showBack = false,
    this.cinematic = false,
  });

  final String title;
  final String accent;
  final String subtitle;
  final Widget form;
  final bool showBack;
  final bool cinematic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _AnimatedAuthBackdrop(),
          if (cinematic) const _CinematicLoginLayer(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 780;
                final remainingHeight =
                    constraints.maxHeight - (wide ? 72 : 58);
                final content = wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: remainingHeight.clamp(
                                    0,
                                    double.infinity,
                                  ),
                                ),
                                child: _BrandPanel(
                                  title: title,
                                  accent: accent,
                                  subtitle: subtitle,
                                  cinematic: cinematic,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 28),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: remainingHeight.clamp(
                                    0,
                                    double.infinity,
                                  ),
                                ),
                                child: Center(child: form),
                              ),
                            ),
                          ),
                        ],
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: remainingHeight.clamp(
                              0,
                              double.infinity,
                            ),
                          ),
                          child: Center(child: form),
                        ),
                      );

                return Padding(
                  padding: EdgeInsets.all(wide ? 20 : 14),
                  child: Column(
                    children: [
                      Row(
                            children: [
                              if (showBack)
                                IconButton.filledTonal(
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(Icons.arrow_back),
                                ),
                              if (showBack) const SizedBox(width: 10),
                              const _BrandMark(),
                              const Spacer(),
                            ],
                          )
                          .animate()
                          .fadeIn()
                          .slideY(begin: -.1)
                          .blur(begin: const Offset(8, 8), end: Offset.zero),
                      SizedBox(height: wide ? 18 : 10),
                      Expanded(
                        child: content
                            .animate()
                            .fadeIn(duration: 420.ms)
                            .scale(
                              begin: const Offset(.98, .98),
                              end: const Offset(1, 1),
                            ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedAuthBackdrop extends StatelessWidget {
  const _AnimatedAuthBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF020617), Color(0xFF08122B), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _CircuitPainter())
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(
                  duration: 2200.ms,
                  color: const Color(0xFF60A5FA).withValues(alpha: .16),
                ),
          ),
          Positioned(
            left: -80,
            right: -80,
            top: 120,
            child:
                Container(
                      height: 2,
                      color: const Color(0xFF22D3EE).withValues(alpha: .30),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .slideX(begin: -1, end: 1, duration: 2600.ms),
          ),
          Positioned(
            left: -80,
            right: -80,
            bottom: 90,
            child:
                Container(
                      height: 2,
                      color: const Color(0xFFD946EF).withValues(alpha: .24),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .slideX(begin: 1, end: -1, duration: 3200.ms),
          ),
        ],
      ),
    );
  }
}

class _CircuitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .055)
      ..strokeWidth = 1;
    const gap = 38.0;
    for (var x = 0.0; x < size.width; x += gap) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height * .24, size.height),
        paint,
      );
    }
    for (var y = 0.0; y < size.height; y += gap) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y + size.width * .08),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CinematicLoginLayer extends StatelessWidget {
  const _CinematicLoginLayer();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _ScanlinePainter())
                .animate(onPlay: (controller) => controller.repeat())
                .slideY(begin: -0.08, end: 0.08, duration: 2600.ms),
          ),
          Positioned(
            left: 22,
            right: 22,
            top: 96,
            child: _CodeStream()
                .animate(onPlay: (controller) => controller.repeat())
                .slideY(begin: .18, end: -.18, duration: 5200.ms)
                .fadeIn(duration: 500.ms),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 170,
            child:
                DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF22D3EE).withValues(alpha: .22),
                            Colors.transparent,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .fade(begin: .35, end: .9, duration: 1800.ms),
          ),
          for (var i = 0; i < 5; i++)
            Positioned(
              left: 36.0 + i * 72,
              bottom: 38.0 + i * 18,
              child:
                  SizedBox(
                        width: 150,
                        height: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: [
                              const Color(0xFF22D3EE),
                              const Color(0xFF60A5FA),
                              const Color(0xFFD946EF),
                            ][i % 3].withValues(alpha: .32),
                          ),
                        ),
                      )
                      .animate(onPlay: (controller) => controller.repeat())
                      .slideX(
                        begin: -1.6,
                        end: 1.6,
                        duration: (2200 + i * 260).ms,
                      ),
            ),
        ],
      ),
    );
  }
}

class _CodeStream extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const lines = [
      'auth.verify(user)',
      'firebase.session.start()',
      'prep.loadDashboard()',
      'rank.syncScore()',
      'quiz.engine.ready',
      'interview.voice.online',
      'coding.lab.secure',
      'reminder.alarm.armed',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              lines[i],
              style: TextStyle(
                color: [
                  const Color(0xFF22D3EE),
                  const Color(0xFF60A5FA),
                  const Color(0xFFD946EF),
                ][i % 3].withValues(alpha: .18),
                fontFamily: 'monospace',
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .035)
      ..strokeWidth = 1;
    for (var y = 0.0; y < size.height; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final beam = Paint()
      ..shader = const LinearGradient(
        colors: [Colors.transparent, Color(0x6638BDF8), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, size.height * .42, size.width, 52), beam);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NeonFormCard extends StatelessWidget {
  const NeonFormCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 760;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xFF070E26).withValues(alpha: .86),
          border: Border.all(
            color: const Color(0xFF6D5DF6).withValues(alpha: .48),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withValues(alpha: .30),
              blurRadius: 34,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(compact ? 16 : 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!compact) ...[
                _ShieldIcon(icon: icon)
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.06, 1.06),
                      duration: 1500.ms,
                    ),
                const SizedBox(height: 14),
              ],
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
              SizedBox(height: compact ? 14 : 22),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class NeonTextField extends StatelessWidget {
  const NeonTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.obscureText = false,
    this.suffixIcon,
    this.autofillHints,
    this.enableSuggestions = false,
    this.autocorrect = false,
    this.enableInteractiveSelection = true,
    this.showContextMenu = true,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final bool obscureText;
  final Widget? suffixIcon;
  final Iterable<String>? autofillHints;
  final bool enableSuggestions;
  final bool autocorrect;
  final bool enableInteractiveSelection;
  final bool showContextMenu;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      obscureText: obscureText,
      autofillHints: autofillHints,
      enableSuggestions: enableSuggestions,
      autocorrect: autocorrect,
      enableInteractiveSelection: enableInteractiveSelection,
      contextMenuBuilder: showContextMenu
          ? null
          : (context, editableTextState) => const SizedBox.shrink(),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white),
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white70),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withValues(alpha: .06),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: .18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFB65CFF), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }
}

class NeonPrimaryButton extends StatelessWidget {
  const NeonPrimaryButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.loading = false,
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: [Color(0xFF22D3EE), Color(0xFF2563EB), Color(0xFFD946EF)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF22D3EE).withValues(alpha: .30),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: loading ? null : onPressed,
        icon: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon),
        label: Text(label),
      ),
    );
  }
}

class NeonOutlineButton extends StatelessWidget {
  const NeonOutlineButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFF8B5CF6)),
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

class NeonDividerLabel extends StatelessWidget {
  const NeonDividerLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: Colors.white24)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: const TextStyle(color: Colors.white70)),
        ),
        const Expanded(child: Divider(color: Colors.white24)),
      ],
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({
    required this.title,
    required this.accent,
    required this.subtitle,
    required this.cinematic,
  });

  final String title;
  final String accent;
  final String subtitle;
  final bool cinematic;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final compact = height < 820;
    final tight = height < 700;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Container(
          width: 92,
          height: 4,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              colors: [Color(0xFF22D3EE), Color(0xFF7C3AED)],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        Text(
          accent,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: const Color(0xFF60A5FA),
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 17,
            height: 1.35,
          ),
        ),
        if (!tight) ...[
          SizedBox(height: compact ? 18 : 26),
          _LogoStage(cinematic: cinematic),
        ],
        if (!compact) ...[
          const SizedBox(height: 22),
          const _FeatureGrid(),
          const SizedBox(height: 22),
          const _QuoteCard(),
          const SizedBox(height: 18),
          const _BottomTrustCards(),
        ],
      ],
    ).animate().fadeIn(delay: 80.ms).slideX(begin: -.04);
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF5B7CFA)),
            color: const Color(0xFF101B4B),
          ),
          child: const Padding(
            padding: EdgeInsets.all(7),
            child: Icon(Icons.code, color: Colors.white, size: 22),
          ),
        ),
        const SizedBox(width: 10),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'CS '),
              TextSpan(
                text: 'Quiz',
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _LogoStage extends StatelessWidget {
  const _LogoStage({required this.cinematic});

  final bool cinematic;

  @override
  Widget build(BuildContext context) {
    final tight = MediaQuery.sizeOf(context).height < 760;
    return Center(
      child:
          Stack(
                alignment: Alignment.center,
                children: [
                  if (cinematic && !tight)
                    for (var i = 0; i < 3; i++)
                      SizedBox(
                            width: 168 + i * 30,
                            height: 168 + i * 30,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(
                                    0xFF22D3EE,
                                  ).withValues(alpha: .16 - i * .03),
                                ),
                              ),
                            ),
                          )
                          .animate(
                            onPlay: (controller) =>
                                controller.repeat(reverse: true),
                          )
                          .scale(
                            begin: const Offset(.92, .92),
                            end: const Offset(1.06, 1.06),
                            duration: (1500 + i * 320).ms,
                          )
                          .rotate(
                            begin: 0,
                            end: i.isEven ? .015 : -.015,
                            duration: (1800 + i * 260).ms,
                          ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF123BFF),
                          Color(0xFF8B5CF6),
                          Color(0xFF22D3EE),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF22D3EE).withValues(alpha: .34),
                          blurRadius: 36,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Image.asset(
                        'assets/images/cs_quiz_logo.png',
                        width: 128,
                        height: 128,
                      ),
                    ),
                  ),
                ],
              )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.05, 1.05),
                duration: 1600.ms,
              ),
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid();

  @override
  Widget build(BuildContext context) {
    const items = [
      _FeatureData(Icons.quiz, 'Quiz', 'Test Skills', Color(0xFFD946EF)),
      _FeatureData(Icons.mic, 'Interview', 'Mock Prep', Color(0xFF22C55E)),
      _FeatureData(Icons.code, 'Coding', 'Practice Code', Color(0xFF22D3EE)),
      _FeatureData(
        Icons.leaderboard,
        'Ranks',
        'See Rankings',
        Color(0xFFF59E0B),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _FeatureCard(
          item: item,
        ).animate().fadeIn(delay: (120 + index * 60).ms).slideY(begin: .08);
      },
    );
  }
}

class _FeatureData {
  const _FeatureData(this.icon, this.title, this.subtitle, this.color);

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.item});

  final _FeatureData item;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF08112D).withValues(alpha: .86),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: item.color.withValues(alpha: .35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(item.icon, color: item.color, size: 34),
            const Spacer(),
            Text(
              item.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(item.subtitle, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.format_quote, color: Color(0xFF8B5CF6)),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Small progress everyday leads to big results.',
                style: TextStyle(color: Colors.white, height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomTrustCards extends StatelessWidget {
  const _BottomTrustCards();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _TrustMini(icon: Icons.security, title: 'Firebase Secure'),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _TrustMini(icon: Icons.auto_awesome, title: 'AI Practice'),
        ),
      ],
    );
  }
}

class _TrustMini extends StatelessWidget {
  const _TrustMini({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF07112D).withValues(alpha: .86),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF22D3EE).withValues(alpha: .22),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF22C55E)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  const _ShieldIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF1E1B4B),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF60A5FA).withValues(alpha: .35),
              blurRadius: 28,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Icon(icon, color: Colors.white, size: 38),
        ),
      ),
    );
  }
}
