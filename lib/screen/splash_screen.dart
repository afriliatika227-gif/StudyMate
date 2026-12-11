
import 'dart:async';
import 'package:flutter/material.dart';

import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _contentController;
  late final AnimationController _loadingController;

  late final Animation<double> _logoScale;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  late final Animation<double> _loadingFade;

  Timer? _navigationTimer;

  static const Color plum = Color(0xFF7552A6);
  static const Color darkPlum = Color(0xFF35264F);
  static const Color muted = Color(0xFF898397);

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _logoScale = Tween<double>(
      begin: 0.75,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.easeOutBack,
      ),
    );

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _contentFade = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeIn,
    );

    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: Curves.easeOutCubic,
      ),
    );

    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _loadingFade = CurvedAnimation(
      parent: _loadingController,
      curve: Curves.easeIn,
    );

    _logoController.forward();

    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      _contentController.forward();
    });

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      _loadingController.forward();
    });

    // Durasi splash screen tetap 3 detik.
    _navigationTimer = Timer(
      const Duration(seconds: 3),
      () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _logoController.dispose();
    _contentController.dispose();
    _loadingController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFF),
      body: Stack(
        children: [
          // Background gradasi.
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFCFAFF),
                    Color(0xFFF5F0FF),
                    Color(0xFFFFF8FC),
                  ],
                ),
              ),
            ),
          ),

          // Ornamen lingkaran atas.
          Positioned(
            top: -120,
            right: -100,
            child: _decoration(
              290,
              const Color(0xFFE8DDFB),
            ),
          ),

          // Ornamen bawah.
          Positioned(
            bottom: -130,
            left: -100,
            child: _decoration(
              290,
              const Color(0xFFF8E5F0),
            ),
          ),

          // Ornamen kecil kiri.
          Positioned(
            top: 210,
            left: -45,
            child: _decoration(
              100,
              const Color(0xFFEDE5FA),
            ),
          ),

          // Ornamen kecil kanan.
          Positioned(
            bottom: 180,
            right: -35,
            child: _decoration(
              95,
              const Color(0xFFF5EAF8),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 25,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),

                    // Label bagian atas.
                    FadeTransition(
                      opacity: _contentFade,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(0xFFE7DDF3),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: plum.withValues(alpha: 0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              color: plum,
                              size: 15,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'YOUR ACADEMIC COMPANION',
                              style: TextStyle(
                                color: plum,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Ilustrasi utama.
                    ScaleTransition(
                      scale: _logoScale,
                      child: SizedBox(
                        width: 230,
                        height: 215,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Lingkaran belakang.
                            Container(
                              width: 190,
                              height: 190,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFECE3FB)
                                    .withValues(alpha: 0.75),
                              ),
                            ),

                            Container(
                              width: 155,
                              height: 155,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFF5EFFC),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 5,
                                ),
                              ),
                            ),

                            // Kartu logo.
                            Container(
                              width: 170,
                              height: 155,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFE7DDFB),
                                    Color(0xFFF7EAF6),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(35),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: plum.withValues(alpha: 0.16),
                                    blurRadius: 30,
                                    offset: const Offset(0, 13),
                                  ),
                                ],
                              ),
                              child: _buildBookLogo(),
                            ),

                            // Ikon kalender kecil.
                            Positioned(
                              top: 15,
                              right: 5,
                              child: _floatingIcon(
                                Icons.calendar_month_rounded,
                                const Color(0xFFE8A0BE),
                              ),
                            ),

                            // Ikon bintang.
                            Positioned(
                              top: 35,
                              left: 7,
                              child: const Icon(
                                Icons.auto_awesome_rounded,
                                color: Color(0xFFE0B65E),
                                size: 25,
                              ),
                            ),

                            // Ikon pensil.
                            Positioned(
                              bottom: 13,
                              right: 12,
                              child: _floatingIcon(
                                Icons.edit_rounded,
                                const Color(0xFF8D77B9),
                              ),
                            ),

                            Positioned(
                              bottom: 23,
                              left: 9,
                              child: const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFE6B66A),
                                size: 21,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Nama aplikasi dan slogan.
                    FadeTransition(
                      opacity: _contentFade,
                      child: SlideTransition(
                        position: _contentSlide,
                        child: Column(
                          children: [
                            const Text(
                              'Welcome to',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: muted,
                                letterSpacing: 1.0,
                              ),
                            ),

                            const SizedBox(height: 7),

                            const Text(
                              'StudyMate',
                              style: TextStyle(
                                fontSize: 39,
                                fontWeight: FontWeight.w800,
                                color: darkPlum,
                                letterSpacing: -1.2,
                              ),
                            ),

                            const SizedBox(height: 12),

                            Container(
                              width: 48,
                              height: 4,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF7552A6),
                                    Color(0xFFD69ABB),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            const SizedBox(height: 17),

                            const Text(
                              'Kelola aktivitas akademikmu\n'
                              'dengan lebih mudah dan teratur.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.8,
                                color: muted,
                                fontWeight: FontWeight.w400,
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Tiga keunggulan aplikasi.
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _featureItem(
                                  Icons.menu_book_rounded,
                                  'Belajar',
                                ),
                                _featureDivider(),
                                _featureItem(
                                  Icons.calendar_month_rounded,
                                  'Jadwal',
                                ),
                                _featureDivider(),
                                _featureItem(
                                  Icons.task_alt_rounded,
                                  'Tugas',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 38),

                    // Loading indicator.
                    FadeTransition(
                      opacity: _loadingFade,
                      child: Column(
                        children: [
                          const SizedBox(
                            width: 25,
                            height: 25,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: plum,
                            ),
                          ),

                          const SizedBox(height: 14),

                          const Text(
                            'Menyiapkan StudyMate...',
                            style: TextStyle(
                              fontSize: 11,
                              color: muted,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'VERSION 1.0',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFFAAA3B4),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Ikon dekorasi melayang.
  Widget _floatingIcon(IconData icon, Color color) {
    return Container(
      width: 43,
      height: 43,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: plum.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: color,
        size: 23,
      ),
    );
  }

  // Fitur kecil di bagian bawah.
  Widget _featureItem(IconData icon, String label) {
    return Column(
      children: [
        Icon(
          icon,
          color: plum,
          size: 19,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: darkPlum,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _featureDivider() {
    return Container(
      width: 1,
      height: 30,
      margin: const EdgeInsets.symmetric(horizontal: 22),
      color: const Color(0xFFDED4EA),
    );
  }

  // Ilustrasi buku terbuka.
  Widget _buildBookLogo() {
    return SizedBox(
      width: 150,
      height: 124,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Sampul belakang buku.
          Positioned(
            bottom: 17,
            child: Container(
              width: 116,
              height: 75,
              decoration: BoxDecoration(
                color: plum,
                borderRadius: BorderRadius.circular(9),
                boxShadow: [
                  BoxShadow(
                    color: plum.withValues(alpha: 0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),
          ),

          // Halaman kiri.
          Positioned(
            left: 15,
            bottom: 23,
            child: Transform.rotate(
              angle: -0.07,
              child: _bookPage(isLeft: true),
            ),
          ),

          // Halaman kanan.
          Positioned(
            right: 15,
            bottom: 23,
            child: Transform.rotate(
              angle: 0.07,
              child: _bookPage(isLeft: false),
            ),
          ),

          // Garis tengah buku.
          Positioned(
            bottom: 22,
            child: Container(
              width: 3,
              height: 65,
              decoration: BoxDecoration(
                color: const Color(0xFF665080),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),

          // Pita buku.
          Positioned(
            top: 18,
            right: 35,
            child: Container(
              width: 10,
              height: 25,
              decoration: const BoxDecoration(
                color: Color(0xFFE7A0BE),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(3),
                  bottomRight: Radius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Membuat halaman buku.
  Widget _bookPage({required bool isLeft}) {
    return Container(
      width: 60,
      height: 65,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isLeft ? 9 : 3),
          topRight: Radius.circular(isLeft ? 3 : 9),
          bottomLeft: Radius.circular(isLeft ? 5 : 3),
          bottomRight: Radius.circular(isLeft ? 3 : 5),
        ),
        border: Border.all(
          color: const Color(0xFFE8E0EF),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          4,
          (index) => Container(
            margin: const EdgeInsets.only(bottom: 7),
            height: 2,
            width: index == 3 ? 25 : 37,
            decoration: BoxDecoration(
              color: const Color(0xFFDCD4E8),
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
      ),
    );
  }

  // Dekorasi lingkaran pastel.
  Widget _decoration(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
