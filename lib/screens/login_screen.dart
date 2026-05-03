import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../constants/colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  bool _isSignUp = false;

  final _loginEmailCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();
  final _signupNameCtrl = TextEditingController();
  final _signupEmpCtrl = TextEditingController();
  final _signupEmailCtrl = TextEditingController();
  final _signupPassCtrl = TextEditingController();
  final _signupConfirmCtrl = TextEditingController();

  bool _obscureLogin = true;
  bool _obscureSignup = true;
  bool _obscureConfirm = true;
  String? _errorMessage;
  bool _loginSuccess = false;

  // Hover / focus state
  Offset _hoverOffset = Offset.zero;
  bool _isHovering = false;
  String? _focusedField;

  // Particle system
  late List<_Particle> _particles;
  final _rng = math.Random(7);

  // Controllers
  late AnimationController _bgCtrl; // slow bg pulse
  late AnimationController _orbitCtrl; // orbiting rings
  late AnimationController _particleCtrl; // particle drift
  late AnimationController _entryCtrl; // staggered entry
  late AnimationController _formCtrl; // form switch
  late AnimationController _typeCtrl; // typewriter
  late AnimationController _scanCtrl; // scan line effect
  late AnimationController _successCtrl; // login success burst
  late AnimationController _logoRotCtrl; // logo slow rotation glow

  // Animations
  late Animation<double> _bgAnim;
  late Animation<double> _orbitAnim;
  late Animation<double> _particleAnim;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<Offset> _leftSlide;
  late Animation<double> _leftFade;
  late Animation<Offset> _rightSlide;
  late Animation<double> _rightFade;
  late Animation<double> _formFade;
  late Animation<Offset> _formSlide;
  late Animation<double> _typeAnim;
  late Animation<double> _scanAnim;
  late Animation<double> _successAnim;
  late Animation<double> _logoRotAnim;

  static const _titleFull = 'Parliament of Bhutan';
  int get _typeLen =>
      (_typeAnim.value * _titleFull.length).round().clamp(0, _titleFull.length);

  @override
  void initState() {
    super.initState();
    _particles = List.generate(80, (_) => _Particle(_rng));

    // Background slow pulse
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
    _bgAnim = CurvedAnimation(parent: _bgCtrl, curve: Curves.easeInOut);

    // Orbiting rings
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _orbitAnim = Tween<double>(begin: 0, end: 2 * math.pi).animate(_orbitCtrl);

    // Particle drift
    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _particleAnim = Tween<double>(begin: 0, end: 1).animate(_particleCtrl);

    // Logo rotation glow
    _logoRotCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _logoRotAnim = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(_logoRotCtrl);

    // Scan line
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _scanAnim = Tween<double>(
      begin: -0.1,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _scanCtrl, curve: Curves.easeInOut));

    // Success burst
    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(parent: _successCtrl, curve: Curves.easeOut);

    // Typewriter
    _typeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _typeAnim = CurvedAnimation(parent: _typeCtrl, curve: Curves.easeOut);

    // Staggered entry
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );
    _leftSlide = Tween<Offset>(begin: const Offset(-0.08, 0), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entryCtrl,
            curve: const Interval(0.1, 0.6, curve: Curves.easeOutCubic),
          ),
        );
    _leftFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.1, 0.5, curve: Curves.easeOut),
      ),
    );
    _rightSlide = Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entryCtrl,
            curve: const Interval(0.3, 0.9, curve: Curves.easeOutCubic),
          ),
        );
    _rightFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
      ),
    );

    // Form switch
    _formCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
    _formFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _formCtrl, curve: Curves.easeOut));
    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _formCtrl, curve: Curves.easeOutCubic));

    _entryCtrl.forward().then((_) => _typeCtrl.forward());
  }

  @override
  void dispose() {
    for (final c in [
      _bgCtrl,
      _orbitCtrl,
      _particleCtrl,
      _entryCtrl,
      _formCtrl,
      _typeCtrl,
      _scanCtrl,
      _successCtrl,
      _logoRotCtrl,
    ]) {
      c.dispose();
    }
    for (final c in [
      _loginEmailCtrl,
      _loginPassCtrl,
      _signupNameCtrl,
      _signupEmpCtrl,
      _signupEmailCtrl,
      _signupPassCtrl,
      _signupConfirmCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _switchMode(bool toSignUp) {
    _formCtrl.reset();
    setState(() {
      _isSignUp = toSignUp;
      _errorMessage = null;
    });
    _formCtrl.forward();
  }

  Future<void> _handleLogin() async {
    setState(() => _errorMessage = null);
    if (_loginEmailCtrl.text.trim().isEmpty ||
        _loginPassCtrl.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please enter email and password.');
      return;
    }
    final r = await context.read<AuthProvider>().login(
      _loginEmailCtrl.text.trim(),
      _loginPassCtrl.text.trim(),
    );
    if (r['success'] == true && mounted) {
      setState(() => _loginSuccess = true);
      _successCtrl.forward();
    } else if (!r['success'] && mounted) {
      setState(() => _errorMessage = r['error']);
    }
  }

  Future<void> _handleSignUp() async {
    setState(() => _errorMessage = null);
    if (_signupNameCtrl.text.trim().isEmpty ||
        _signupEmpCtrl.text.trim().isEmpty ||
        _signupEmailCtrl.text.trim().isEmpty ||
        _signupPassCtrl.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields.');
      return;
    }
    if (_signupPassCtrl.text != _signupConfirmCtrl.text) {
      setState(() => _errorMessage = 'Passwords do not match.');
      return;
    }
    if (_signupPassCtrl.text.length < 6) {
      setState(() => _errorMessage = 'Password must be at least 6 characters.');
      return;
    }
    final r = await context.read<AuthProvider>().signUp(
      fullName: _signupNameCtrl.text.trim(),
      employeeId: _signupEmpCtrl.text.trim(),
      email: _signupEmailCtrl.text.trim(),
      password: _signupPassCtrl.text.trim(),
    );
    if (!r['success'] && mounted) setState(() => _errorMessage = r['error']);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 820;
    return Scaffold(
      backgroundColor: const Color(0xFF020810),
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _bgAnim,
            builder: (_, _) => CustomPaint(
              painter: _BackgroundPainter(_bgAnim.value, _orbitAnim.value),
              size: size,
            ),
          ),
          // Floating particles
          AnimatedBuilder(
            animation: _particleAnim,
            builder: (_, _) => CustomPaint(
              painter: _ParticlePainter(_particles, _particleAnim.value),
              size: size,
            ),
          ),
          // Main content
          isWide ? _wide(auth) : _narrow(auth),
          // Success overlay
          if (_loginSuccess)
            AnimatedBuilder(
              animation: _successAnim,
              builder: (_, _) => _SuccessOverlay(_successAnim.value),
            ),
        ],
      ),
    );
  }

  Widget _wide(AuthProvider auth) => Row(
    children: [
      Expanded(flex: 11, child: _leftPanel()),
      Expanded(flex: 9, child: _rightPanel(auth)),
    ],
  );

  Widget _narrow(AuthProvider auth) => SafeArea(
    child: SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _narrowHeader(),
          const SizedBox(height: 18),
          _rightPanel(auth),
        ],
      ),
    ),
  );

  // ── LEFT PANEL ─────────────────────────────────────────────────────────────
  Widget _leftPanel() => Stack(
    fit: StackFit.expand,
    children: [
      // Vertical gold accent line
      Positioned(
        right: 0,
        top: 60,
        bottom: 60,
        child: Container(
          width: 1,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Color(0xFFC9A84C),
                Color(0xFFFFE5A0),
                Color(0xFFC9A84C),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),

      Center(
        child: FadeTransition(
          opacity: _leftFade,
          child: SlideTransition(
            position: _leftSlide,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo with orbiting ring
                SizedBox(
                  width: 200,
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer rotating dashed ring
                      AnimatedBuilder(
                        animation: _orbitAnim,
                        builder: (_, _) => Transform.rotate(
                          angle: _orbitAnim.value,
                          child: CustomPaint(
                            size: const Size(190, 190),
                            painter: _DashedRingPainter(
                              radius: 92,
                              color: const Color(
                                0xFFC9A84C,
                              ).withValues(alpha: 0.25),
                              dashCount: 36,
                            ),
                          ),
                        ),
                      ),
                      // Inner counter-rotating ring
                      AnimatedBuilder(
                        animation: _orbitAnim,
                        builder: (_, _) => Transform.rotate(
                          angle: -_orbitAnim.value * 0.6,
                          child: CustomPaint(
                            size: const Size(160, 160),
                            painter: _DashedRingPainter(
                              radius: 76,
                              color: const Color(
                                0xFF1A3A6B,
                              ).withValues(alpha: 0.4),
                              dashCount: 24,
                            ),
                          ),
                        ),
                      ),
                      // Rotating glow sweep
                      AnimatedBuilder(
                        animation: _logoRotAnim,
                        builder: (_, _) => CustomPaint(
                          size: const Size(130, 130),
                          painter: _GlowSweepPainter(_logoRotAnim.value),
                        ),
                      ),
                      // Logo circle
                      ScaleTransition(
                        scale: _logoScale,
                        child: FadeTransition(
                          opacity: _logoFade,
                          child: Container(
                            width: 104,
                            height: 104,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFC9A84C),
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFC9A84C,
                                  ).withValues(alpha: 0.5),
                                  blurRadius: 32,
                                  spreadRadius: 2,
                                ),
                                BoxShadow(
                                  color: const Color(
                                    0xFF1A3A6B,
                                  ).withValues(alpha: 0.4),
                                  blurRadius: 48,
                                  spreadRadius: -4,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(4),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/na_logo.png',
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: AppColors.secondary,
                                  child: const Icon(
                                    Icons.account_balance,
                                    size: 48,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Orbiting dot
                      AnimatedBuilder(
                        animation: _orbitAnim,
                        builder: (_, _) {
                          const r = 92.0;
                          final x = r * math.cos(_orbitAnim.value);
                          final y = r * math.sin(_orbitAnim.value);
                          return Transform.translate(
                            offset: Offset(x, y),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFFFE5A0),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFC9A84C,
                                    ).withValues(alpha: 0.8),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Typewriter title
                AnimatedBuilder(
                  animation: _typeAnim,
                  builder: (_, _) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _titleFull.substring(0, _typeLen),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          height: 1.1,
                        ),
                      ),
                      if (_typeLen < _titleFull.length)
                        AnimatedBuilder(
                          animation: _bgCtrl,
                          builder: (_, _) => Opacity(
                            opacity: (_bgCtrl.value * 4).remainder(1) > 0.5
                                ? 1.0
                                : 0.0,
                            child: Container(
                              width: 2,
                              height: 28,
                              color: const Color(0xFFC9A84C),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Animated expanding underline
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => Container(
                    width: 240 * v,
                    height: 1.5,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Color(0xFFC9A84C),
                          Color(0xFFFFE5A0),
                          Color(0xFFC9A84C),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                FadeTransition(
                  opacity: _leftFade,
                  child: const Text(
                    'TA/DA & H&E Management System',
                    style: TextStyle(
                      color: Color(0xFFC9A84C),
                      fontSize: 11,
                      letterSpacing: 2.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Feature badges
                FadeTransition(
                  opacity: _leftFade,
                  child: Column(
                    children: [
                      for (final item in [
                        (
                          Icons.verified_user_outlined,
                          'Secure Role-Based Access',
                        ),
                        (Icons.bar_chart_rounded, 'Real-Time Budget Tracking'),
                        (
                          Icons.description_outlined,
                          'Digital Claims & Reports',
                        ),
                      ])
                        _featureBadge(item.$1, item.$2),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // Bottom label
      Positioned(
        bottom: 16,
        left: 0,
        right: 0,
        child: FadeTransition(
          opacity: _leftFade,
          child: const Center(
            child: Text(
              'National Assembly of Bhutan  ·  Internal Use Only',
              style: TextStyle(
                color: Colors.white24,
                fontSize: 10,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _featureBadge(IconData icon, String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFC9A84C).withValues(alpha: 0.4),
            ),
            color: const Color(0xFFC9A84C).withValues(alpha: 0.08),
          ),
          child: Icon(icon, size: 13, color: const Color(0xFFC9A84C)),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 12,
            letterSpacing: 0.3,
          ),
        ),
      ],
    ),
  );

  // ── NARROW HEADER ──────────────────────────────────────────────────────────
  Widget _narrowHeader() => Container(
    height: 120,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF0D1B2A), Color(0xFF020810)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Color(0xFFC9A84C),
                  Color(0xFFFFE5A0),
                  Color(0xFFC9A84C),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Center(
          child: FadeTransition(
            opacity: _logoFade,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: _logoScale,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFC9A84C),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFC9A84C).withValues(alpha: 0.4),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(3),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/na_logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.account_balance,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Parliament of Bhutan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'TA/DA & H&E Management System',
                      style: TextStyle(
                        color: Color(0xFFC9A84C),
                        fontSize: 11,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  // ── RIGHT PANEL ────────────────────────────────────────────────────────────
  Widget _rightPanel(AuthProvider auth) {
    final size = MediaQuery.of(context).size;
    final cardW = math.min(size.width - 32, 420.0);
    final cardH = math.min(size.height * 0.78, 560.0);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF0C1420).withValues(alpha: 0.95),
            const Color(0xFF060E18).withValues(alpha: 0.98),
          ],
        ),
      ),
      child: Center(
        child: FadeTransition(
          opacity: _rightFade,
          child: SlideTransition(
            position: _rightSlide,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: size.width < 500 ? 20 : 28,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: cardW),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MouseRegion(
                      onHover: (e) => setState(() {
                        _hoverOffset = e.localPosition;
                        _isHovering = true;
                      }),
                      onExit: (_) => setState(() => _isHovering = false),
                      child: _tiltCard(cardW, cardH, auth),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Developed by Phub Tshering',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── 3D TILT GLASS CARD ─────────────────────────────────────────────────────
  Widget _tiltCard(double cardW, double cardH, AuthProvider auth) {
    final dx = _isHovering ? (_hoverOffset.dx / cardW - 0.5) * 0.05 : 0.0;
    final dy = _isHovering ? (_hoverOffset.dy / cardH - 0.5) * 0.05 : 0.0;

    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(
        begin: Offset.zero,
        end: _isHovering ? Offset(dx, dy) : Offset.zero,
      ),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      builder: (_, tilt, child) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(-tilt.dy)
          ..rotateY(tilt.dx),
        child: child,
      ),
      child: Container(
        width: cardW,
        height: cardH,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFC9A84C).withValues(alpha: 0.25),
            width: 1,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.07),
              Colors.white.withValues(alpha: 0.03),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC9A84C).withValues(alpha: 0.12),
              blurRadius: 50,
              spreadRadius: -5,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 40,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Scan line effect
              AnimatedBuilder(
                animation: _scanAnim,
                builder: (_, _) => Positioned(
                  top: _scanAnim.value * cardH,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          const Color(0xFFC9A84C).withValues(alpha: 0.15),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Shimmer top bar
                  AnimatedBuilder(
                    animation: _orbitAnim,
                    builder: (_, _) => Container(
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: const [
                            Color(0xFF5C4208),
                            Color(0xFFC9A84C),
                            Color(0xFFFFE5A0),
                            Color(0xFFC9A84C),
                            Color(0xFF5C4208),
                          ],
                          stops: [
                            0.0,
                            ((_orbitAnim.value / (2 * math.pi)) + 0.1) % 1.0,
                            ((_orbitAnim.value / (2 * math.pi)) + 0.3) % 1.0,
                            ((_orbitAnim.value / (2 * math.pi)) + 0.5) % 1.0,
                            1.0,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
                    child: FadeTransition(
                      opacity: _formFade,
                      child: SlideTransition(
                        position: _formSlide,
                        child: _isSignUp
                            ? _buildSignUpForm(auth)
                            : _buildLoginForm(auth),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── LOGIN FORM ─────────────────────────────────────────────────────────────
  Widget _buildLoginForm(AuthProvider auth) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      // Header row with icon
      Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF8B6914), Color(0xFFC9A84C)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC9A84C).withValues(alpha: 0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Icon(
              Icons.lock_open_rounded,
              color: Color(0xFF020810),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome Back',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                'Sign in to your account',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 24),

      if (_errorMessage != null) ...[
        _errorBox(_errorMessage!),
        const SizedBox(height: 14),
      ],

      _lbl('Email Address'),
      const SizedBox(height: 5),
      _fld(
        controller: _loginEmailCtrl,
        hint: 'your@email.com',
        icon: Icons.alternate_email_rounded,
        fieldKey: 'login_email',
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 14),

      _lbl('Password'),
      const SizedBox(height: 5),
      _fld(
        controller: _loginPassCtrl,
        hint: 'Enter your password',
        icon: Icons.lock_outline_rounded,
        fieldKey: 'login_pass',
        obscure: _obscureLogin,
        onToggle: () => setState(() => _obscureLogin = !_obscureLogin),
        onSubmitted: (_) => _handleLogin(),
      ),
      const SizedBox(height: 24),

      _submitBtn('Sign In', auth.isLoading, _handleLogin),
      const SizedBox(height: 16),

      Center(
        child: TextButton(
          onPressed: () => _switchMode(true),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
          child: RichText(
            text: TextSpan(
              text: "Don't have an account? ",
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 12,
              ),
              children: const [
                TextSpan(
                  text: 'Sign Up',
                  style: TextStyle(
                    color: Color(0xFFC9A84C),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  // ── SIGN UP FORM ───────────────────────────────────────────────────────────
  Widget _buildSignUpForm(AuthProvider auth) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF8B6914), Color(0xFFC9A84C)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC9A84C).withValues(alpha: 0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Icon(
              Icons.person_add_rounded,
              color: Color(0xFF020810),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                'Research Assistant Registration',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 16),

      if (_errorMessage != null) ...[
        _errorBox(_errorMessage!),
        const SizedBox(height: 10),
      ],

      // Info notice
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFC9A84C).withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFC9A84C).withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFFC9A84C),
              size: 14,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Only approved Research Assistants of the National Assembly may register.',
                style: TextStyle(
                  fontSize: 11,
                  color: const Color(0xFFC9A84C).withValues(alpha: 0.85),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),

      Row(
        children: [
          Expanded(
            flex: 3,
            child: _lf(
              'Full Name',
              _signupNameCtrl,
              'Full name',
              Icons.person_outline_rounded,
              fieldKey: 'name',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: _lf(
              'Employee ID',
              _signupEmpCtrl,
              'EMP-XXX',
              Icons.badge_outlined,
              fieldKey: 'emp',
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),

      _lf(
        'Email Address',
        _signupEmailCtrl,
        'your@email.com',
        Icons.alternate_email_rounded,
        fieldKey: 'email',
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 10),

      Row(
        children: [
          Expanded(
            child: _lf(
              'Password',
              _signupPassCtrl,
              'Min. 6 chars',
              Icons.lock_outline_rounded,
              fieldKey: 'pass',
              obscure: _obscureSignup,
              onToggle: () => setState(() => _obscureSignup = !_obscureSignup),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _lf(
              'Confirm',
              _signupConfirmCtrl,
              'Re-enter',
              Icons.lock_outline_rounded,
              fieldKey: 'confirm',
              obscure: _obscureConfirm,
              onToggle: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
              onSubmitted: (_) => _handleSignUp(),
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),

      _submitBtn('Create Account', auth.isLoading, _handleSignUp),
      const SizedBox(height: 14),

      Center(
        child: TextButton(
          onPressed: () => _switchMode(false),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
          child: RichText(
            text: TextSpan(
              text: 'Already have an account? ',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 12,
              ),
              children: const [
                TextSpan(
                  text: 'Sign In',
                  style: TextStyle(
                    color: Color(0xFFC9A84C),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  // ── SUBMIT BUTTON ──────────────────────────────────────────────────────────
  Widget _submitBtn(String label, bool loading, VoidCallback onTap) =>
      _HoverButton(
        onTap: loading ? null : onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF6B4F0A),
                Color(0xFFC9A84C),
                Color(0xFFFFE5A0),
                Color(0xFFC9A84C),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFC9A84C).withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Color(0xFF020810),
                    strokeWidth: 2.5,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF020810),
                    letterSpacing: 1.2,
                  ),
                ),
        ),
      );

  // ── HELPERS ────────────────────────────────────────────────────────────────
  Widget _lf(
    String label,
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    bool obscure = false,
    VoidCallback? onToggle,
    TextInputType? keyboardType,
    ValueChanged<String>? onSubmitted,
    required String fieldKey,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _lbl(label),
      const SizedBox(height: 5),
      _fld(
        controller: ctrl,
        hint: hint,
        icon: icon,
        obscure: obscure,
        onToggle: onToggle,
        keyboardType: keyboardType,
        onSubmitted: onSubmitted,
        fieldKey: fieldKey,
      ),
    ],
  );

  Widget _fld({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String fieldKey,
    bool obscure = false,
    VoidCallback? onToggle,
    TextInputType? keyboardType,
    ValueChanged<String>? onSubmitted,
  }) {
    final isFocused = _focusedField == fieldKey;
    return Focus(
      onFocusChange: (f) => setState(() => _focusedField = f ? fieldKey : null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: isFocused
              ? [
                  BoxShadow(
                    color: const Color(0xFFC9A84C).withValues(alpha: 0.2),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
              : [],
        ),
        child: TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          onSubmitted: onSubmitted,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white,
            letterSpacing: 0.3,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.white.withValues(alpha: 0.25),
              fontSize: 12,
            ),
            prefixIcon: Icon(
              icon,
              color: isFocused
                  ? const Color(0xFFC9A84C)
                  : Colors.white.withValues(alpha: 0.3),
              size: 16,
            ),
            suffixIcon: onToggle != null
                ? IconButton(
                    icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 16,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    onPressed: onToggle,
                    padding: EdgeInsets.zero,
                  )
                : null,
            filled: true,
            fillColor: isFocused
                ? const Color(0xFFC9A84C).withValues(alpha: 0.06)
                : Colors.white.withValues(alpha: 0.05),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFFC9A84C),
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _lbl(String t) => Text(
    t,
    style: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: Colors.white.withValues(alpha: 0.5),
      letterSpacing: 0.5,
    ),
  );

  Widget _errorBox(String msg) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: const Duration(milliseconds: 300),
    builder: (_, v, child) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: child),
    ),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 15),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              msg,
              style: TextStyle(color: AppColors.danger, fontSize: 12),
            ),
          ),
        ],
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Hover button with scale effect
// ─────────────────────────────────────────────────────────────────────────────
class _HoverButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _HoverButton({required this.child, this.onTap});
  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.97,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => _ctrl.forward(),
    onExit: (_) => _ctrl.reverse(),
    child: GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(scale: _scale, child: widget.child),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Success Overlay
// ─────────────────────────────────────────────────────────────────────────────
class _SuccessOverlay extends StatelessWidget {
  final double t;
  const _SuccessOverlay(this.t);
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: t.clamp(0.0, 1.0),
    child: Container(
      color: const Color(0xFF020810).withValues(alpha: 0.85 * t),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: 0.5 + 0.5 * t,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B6914), Color(0xFFC9A84C)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFC9A84C).withValues(alpha: 0.5 * t),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Color(0xFF020810),
                  size: 40,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Opacity(
              opacity: (t * 2 - 1).clamp(0.0, 1.0),
              child: const Text(
                'Access Granted',
                style: TextStyle(
                  color: Color(0xFFC9A84C),
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom Painters
// ─────────────────────────────────────────────────────────────────────────────

class _Particle {
  double x, y, size, speed, angle, opacity;
  _Particle(math.Random rng)
    : x = rng.nextDouble(),
      y = rng.nextDouble(),
      size = 0.5 + rng.nextDouble() * 1.5,
      speed = 0.02 + rng.nextDouble() * 0.06,
      angle = rng.nextDouble() * 2 * math.pi,
      opacity = 0.2 + rng.nextDouble() * 0.5;
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;
  _ParticlePainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      final x = (p.x + math.cos(p.angle) * p.speed * t) % 1.0;
      final y = (p.y + math.sin(p.angle) * p.speed * t) % 1.0;
      final twinkle = 0.5 + 0.5 * math.sin(t * math.pi * 4 + p.angle);
      paint.color = Colors.white.withValues(alpha: p.opacity * twinkle * 0.6);
      canvas.drawCircle(Offset(x * size.width, y * size.height), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter o) => o.t != t;
}

class _BackgroundPainter extends CustomPainter {
  final double t;
  final double orbit;
  _BackgroundPainter(this.t, this.orbit);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF020810),
    );

    // Deep blue aurora bands
    for (int i = 0; i < 3; i++) {
      final yOff =
          size.height *
          (0.15 + i * 0.28 + math.sin(t * math.pi + i * 1.2) * 0.06);
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Color.lerp(
              const Color(0xFF0D2040),
              const Color(0xFF1A3A6B),
              t,
            )!.withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, yOff - 100, size.width, 200));
      canvas.drawRect(Rect.fromLTWH(0, yOff - 100, size.width, 200), paint);
    }

    // Gold nebula at center-left
    final nebula = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFC9A84C).withValues(alpha: 0.04 + t * 0.03),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.28, size.height * 0.5),
              radius: size.width * 0.35,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.28, size.height * 0.5),
      size.width * 0.35,
      nebula,
    );

    // Right panel darker overlay
    final right = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.transparent,
              const Color(0xFF04080F).withValues(alpha: 0.6),
            ],
          ).createShader(
            Rect.fromLTWH(size.width * 0.5, 0, size.width * 0.5, size.height),
          );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.5, 0, size.width * 0.5, size.height),
      right,
    );
  }

  @override
  bool shouldRepaint(_BackgroundPainter o) => o.t != t;
}

class _DashedRingPainter extends CustomPainter {
  final double radius;
  final Color color;
  final int dashCount;
  _DashedRingPainter({
    required this.radius,
    required this.color,
    required this.dashCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final step = 2 * math.pi / dashCount;
    for (int i = 0; i < dashCount; i += 2) {
      final start = i * step;
      final end = start + step * 0.6;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        start,
        end - start,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter o) => false;
}

class _GlowSweepPainter extends CustomPainter {
  final double angle;
  _GlowSweepPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()
      ..shader = SweepGradient(
        startAngle: angle,
        endAngle: angle + math.pi * 0.4,
        colors: [
          Colors.transparent,
          const Color(0xFFC9A84C).withValues(alpha: 0.3),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 65));
    canvas.drawCircle(Offset(cx, cy), 65, paint);
  }

  @override
  bool shouldRepaint(_GlowSweepPainter o) => o.angle != angle;
}
