import 'package:flutter/material.dart';
import 'package:untitled1/Homepage/booking.dart';
import 'main scaffold.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ── Mock data ──────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _services = [
    {'icon': Icons.content_cut,        'name': 'Classic Cut',    'price': '₵35',  'duration': '30 min'},
    {'icon': Icons.face_retouching_natural, 'name': 'Beard Trim', 'price': '₵20', 'duration': '20 min'},
    {'icon': Icons.spa_outlined,        'name': 'Hot Towel Shave','price': '₵45', 'duration': '45 min'},
    {'icon': Icons.auto_fix_high,       'name': 'Hair & Beard',  'price': '₵55',  'duration': '60 min'},
  ];

  final List<Map<String, String>> _barbers = [
    {'name': 'Kwame A.',  'role': 'Senior Barber',  'rating': '4.9', 'cuts': '1.2k'},
    {'name': 'Kofi M.',   'role': 'Style Specialist','rating': '4.8', 'cuts': '980'},
    {'name': 'Ama S.',    'role': 'Beard Expert',    'rating': '4.7', 'cuts': '750'},
  ];

  final List<Map<String, String>> _upcoming = [
    {'service': 'Classic Cut',     'barber': 'Kwame A.', 'date': 'Mon, 16 Jun', 'time': '10:00 AM', 'status': 'Confirmed'},
    {'service': 'Hot Towel Shave', 'barber': 'Kofi M.',  'date': 'Sat, 21 Jun', 'time': '02:30 PM', 'status': 'Pending'},
  ];

  int _activeServiceIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── App bar ────────────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildHeader()),

            // ── Hero banner ────────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildHero()),

            // ── Services ───────────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildSectionTitle('Our Services', onSeeAll: () {})),
            SliverToBoxAdapter(child: _buildServices()),

            // ── Top barbers ────────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildSectionTitle('Top Barbers', onSeeAll: () {})),
            SliverToBoxAdapter(child: _buildBarbers()),

            // ── Upcoming bookings ──────────────────────────────────────────
            SliverToBoxAdapter(child: _buildSectionTitle('Upcoming Bookings', onSeeAll: () {})),
            SliverToBoxAdapter(child: _buildUpcoming()),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good morning 👋', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 2),
              const Text('Kweku Asante',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
            ],
          ),
          const Spacer(),
          // Notification bell
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.notifications_outlined, color: AppColors.textPrimary, size: 22),
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(color: AppColors.red, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Avatar
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppColors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Text('KA',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  // ── Hero ───────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF7B0000), AppColors.red],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.red.withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(right: -20, top: -20,
                child: Container(width: 120, height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.06),
                    ))),
            Positioned(right: 40, bottom: -30,
                child: Container(width: 80, height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.06),
                    ))),
            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('✂️  Limited Offer',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 10),
                  const Text('20% OFF\nFirst Booking',
                      style: TextStyle(color: Colors.white, fontSize: 24,
                          fontWeight: FontWeight.w900, height: 1.2)),
                  const Spacer(),
                  SizedBox(
                    height: 19,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.red,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context){
                          return BookingPage();
                        }));
                      },
                      child: const Text('Book Now',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section title ──────────────────────────────────────────────────────────
  Widget _buildSectionTitle(String title, {required VoidCallback onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(color: AppColors.textPrimary,
                  fontSize: 17, fontWeight: FontWeight.w800)),
          GestureDetector(
            onTap: onSeeAll,
            child: const Text('See all',
                style: TextStyle(color: AppColors.red, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ── Services row ───────────────────────────────────────────────────────────
  Widget _buildServices() {
    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _services.length,
        itemBuilder: (context, i) {
          final s      = _services[i];
          final active = i == _activeServiceIndex;
          return GestureDetector(
            onTap: () => setState(() => _activeServiceIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 120,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: active ? AppColors.red : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: active ? AppColors.red : AppColors.border,
                ),
                boxShadow: active ? [
                  BoxShadow(color: AppColors.red.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4)),
                ] : [],
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(s['icon'] as IconData,
                      color: active ? Colors.white : AppColors.textSecondary, size: 24),
                  const Spacer(),
                  Text(s['name'] as String,
                      style: TextStyle(
                        color: active ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w700, fontSize: 13,
                      )),
                  const SizedBox(height: 2),
                  Text(s['price'] as String,
                      style: TextStyle(
                        color: active ? Colors.white70 : AppColors.gold,
                        fontSize: 12, fontWeight: FontWeight.w600,
                      )),
                  Text(s['duration'] as String,
                      style: TextStyle(
                        color: active ? Colors.white54 : AppColors.textSecondary,
                        fontSize: 11,
                      )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Barbers row ────────────────────────────────────────────────────────────
  Widget _buildBarbers() {
    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _barbers.length,
        itemBuilder: (context, i) {
          final b = _barbers[i];
          final initials = b['name']!.split(' ').map((w) => w[0]).take(2).join();
          return Container(
            width: 140,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.red.withOpacity(0.4)),
                      ),
                      alignment: Alignment.center,
                      child: Text(initials,
                          style: const TextStyle(color: AppColors.red,
                              fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: AppColors.gold, size: 11),
                          const SizedBox(width: 2),
                          Text(b['rating']!,
                              style: const TextStyle(color: AppColors.gold,
                                  fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(b['name']!,
                    style: const TextStyle(color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 2),
                Text(b['role']!,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                const SizedBox(height: 2),
                Text('${b['cuts']} cuts',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Upcoming bookings ──────────────────────────────────────────────────────
  Widget _buildUpcoming() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: _upcoming.map((b) {
          final isConfirmed = b['status'] == 'Confirmed';
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.red.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.content_cut, color: AppColors.red, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b['service']!,
                          style: const TextStyle(color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 3),
                      Text('${b['barber']} · ${b['date']} · ${b['time']}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isConfirmed
                        ? Colors.green.withOpacity(0.12)
                        : AppColors.gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    b['status']!,
                    style: TextStyle(
                      color: isConfirmed ? Colors.green : AppColors.gold,
                      fontSize: 11, fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}