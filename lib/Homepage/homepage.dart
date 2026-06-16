import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:untitled1/Homepage/booking.dart';
import 'package:untitled1/admin/AdminHome.dart';
import 'package:untitled1/admin/add%20barbers.dart';
import 'main scaffold.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ── Icon map: matches the string keys saved by Admin page ─────────────────
  static const Map<String, IconData> _iconMap = {
    'content_cut':             Icons.content_cut,
    'face_retouching_natural': Icons.face_retouching_natural,
    'spa':                     Icons.spa_outlined,
    'auto_fix_high':           Icons.auto_fix_high,
    'wash':                    Icons.wash_outlined,
    'bathroom':                Icons.bathroom_outlined,
  };

  IconData _resolveIcon(String? key) =>
      _iconMap[key ?? ''] ?? Icons.content_cut;

  // ── Still-hardcoded data (unchanged) ──────────────────────────────────────
  final List<Map<String, String>> _upcoming = [
    {'service': 'Classic Cut',     'barber': 'Kwame A.', 'date': 'Mon, 16 Jun', 'time': '10:00 AM', 'status': 'Confirmed'},
    {'service': 'Hot Towel Shave', 'barber': 'Kofi M.',  'date': 'Sat, 21 Jun', 'time': '02:30 PM', 'status': 'Pending'},
  ];

  int    _activeServiceIndex = 0;
  String _firstName          = '';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists && doc.data() != null) {
        setState(() {
          _firstName = doc.data()!['fullName'] ?? '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildHero()),
            SliverToBoxAdapter(child: _buildSectionTitle('Our Services', onSeeAll: () {})),
            SliverToBoxAdapter(child: _buildServices()),
            SliverToBoxAdapter(child: _buildSectionTitle('Top Barbers', onSeeAll: () {})),
            SliverToBoxAdapter(child: _buildBarbers()),
            SliverToBoxAdapter(child: _buildSectionTitle('Upcoming Bookings', onSeeAll: () {})),
            SliverToBoxAdapter(child: _buildUpcoming()),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  // ── Header (unchanged) ─────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good morning 👋',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 2),
              Text('$_firstName',
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
            ],
          ),
          const Spacer(),
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                GestureDetector(
                  onTap: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context){
                      return Adminhome();
                    }));
                  },
                  child: Container(
                    child: Icon(Icons.security,
                        color: AppColors.textPrimary, size: 22),
                  ),
                ),
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(
                        color: AppColors.red, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppColors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Text('KA',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14)),
          ),
        ],
      ),
    );
  }

  // ── Hero (unchanged) ───────────────────────────────────────────────────────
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
            Positioned(
              right: -20, top: -20,
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Positioned(
              right: 40, bottom: -30,
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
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
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 10),
                  const Text('20% OFF\nFirst Booking',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          height: 1.2)),
                  const Spacer(),
                  SizedBox(
                    height: 19,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.red,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) {
                              return BookingPage();
                            }));
                      },
                      child: const Text('Book Now',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13)),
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

  // ── Section title (unchanged) ──────────────────────────────────────────────
  Widget _buildSectionTitle(String title, {required VoidCallback onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800)),
          GestureDetector(
            onTap: onSeeAll,
            child: const Text('See all',
                style: TextStyle(
                    color: AppColors.red,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ── Services — Firestore (unchanged) ───────────────────────────────────────
  Widget _buildServices() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Services')
          .orderBy('createdAt')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 130,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.red,
                strokeWidth: 2.5,
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox(
            height: 130,
            child: Center(
              child: Text('No services available',
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
            ),
          );
        }

        final docs = snapshot.data!.docs;

        if (_activeServiceIndex >= docs.length) {
          _activeServiceIndex = 0;
        }

        return SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data   = docs[i].data() as Map<String, dynamic>;
              final active = i == _activeServiceIndex;

              final iconData = _resolveIcon(data['icon'] as String?);
              final name     = data['name']     as String? ?? '';
              final price    = data['price']    as String? ?? '';
              final duration = data['duration'] as String? ?? '';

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
                    boxShadow: active
                        ? [
                      BoxShadow(
                        color: AppColors.red.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ]
                        : [],
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(iconData,
                          color: active
                              ? Colors.white
                              : AppColors.textSecondary,
                          size: 24),
                      const Spacer(),
                      Text(name,
                          style: TextStyle(
                            color: active
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          )),
                      const SizedBox(height: 2),
                      Text('₵$price',
                          style: TextStyle(
                            color: active
                                ? Colors.white70
                                : AppColors.gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          )),
                      Text(duration,
                          style: TextStyle(
                            color: active
                                ? Colors.white54
                                : AppColors.textSecondary,
                            fontSize: 11,
                          )),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ── Barbers — now pulled from Firestore ────────────────────────────────────
  Widget _buildBarbers() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Barbers')
          .orderBy('createdAt')
          .snapshots(),
      builder: (context, snapshot) {
        // ── Loading ──────────────────────────────────────────────────────
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 130,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.red,
                strokeWidth: 2.5,
              ),
            ),
          );
        }

        // ── Empty ────────────────────────────────────────────────────────
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox(
            height: 130,
            child: Center(
              child: Text('No barbers available',
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
            ),
          );
        }

        final docs = snapshot.data!.docs;

        // ── Exact same card design as before ─────────────────────────────
        return SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final b        = docs[i].data() as Map<String, dynamic>;
              final name     = b['fullname'] as String? ?? '';
              final role     = b['worktype'] as String? ?? '';
              final rating   = b['ratings']  as String? ?? '';
              final cuts     = b['totalcut'] as String? ?? '';
              final initials = name.trim().isNotEmpty
                  ? name.trim().split(' ').map((w) => w[0]).take(2).join()
                  : '?';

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
                            border: Border.all(
                                color: AppColors.red.withOpacity(0.4)),
                          ),
                          alignment: Alignment.center,
                          child: Text(initials,
                              style: const TextStyle(
                                  color: AppColors.red,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13)),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: AppColors.gold, size: 11),
                              const SizedBox(width: 2),
                              Text(rating,
                                  style: const TextStyle(
                                      color: AppColors.gold,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(name,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(role,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('$cuts cuts',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ── Upcoming bookings (unchanged) ──────────────────────────────────────────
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
                  child: const Icon(Icons.content_cut,
                      color: AppColors.red, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b['service']!,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14)),
                      const SizedBox(height: 3),
                      Text(
                          '${b['barber']} · ${b['date']} · ${b['time']}',
                          style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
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
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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