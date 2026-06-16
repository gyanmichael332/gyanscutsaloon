import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:untitled1/admin/add%20barbers.dart';
import 'package:untitled1/admin/add%20services%20page.dart';

// ── Brand tokens ──────────────────────────────────────────────────────────────
class _C {
  static const bg            = Color(0xFF0D0D0D);
  static const surface       = Color(0xFF1A1A1A);
  static const surfaceAlt    = Color(0xFF242424);
  static const red           = Color(0xFFB71C1C);
  static const redLight      = Color(0xFFE53935);
  static const gold          = Color(0xFFFFD700);
  static const textPrimary   = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFF9E9E9E);
  static const border        = Color(0xFF2C2C2C);
}

class Adminhome extends StatefulWidget {
  const Adminhome({super.key});

  @override
  State<Adminhome> createState() => _AdminhomeState();
}

class _AdminhomeState extends State<Adminhome> {
  // ── Firestore refs ─────────────────────────────────────────────────────────
  final _barbersCol  = FirebaseFirestore.instance.collection('Barbers');
  final _servicesCol = FirebaseFirestore.instance.collection('Services');
  final _bookingsCol = FirebaseFirestore.instance.collection('Bookings');
  final _usersCol    = FirebaseFirestore.instance.collection('users');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 28),
              _buildStatCards(),
              const SizedBox(height: 32),
              _buildQuickActions(),
              const SizedBox(height: 32),
              _buildRecentBookings(),
              const SizedBox(height: 32),
              _buildBarberStatus(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'BLADE & STYLE',
                style: TextStyle(
                  color: _C.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 7, height: 7,
                    decoration: const BoxDecoration(
                      color: Colors.green, shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Admin Dashboard',
                    style: TextStyle(color: _C.gold, fontSize: 12,
                        fontWeight: FontWeight.w600, letterSpacing: 1),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              color: _C.red,
              borderRadius: BorderRadius.circular(13),
              boxShadow: [
                BoxShadow(
                  color: _C.red.withOpacity(0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.admin_panel_settings,
                color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }

  // ── Stat cards ─────────────────────────────────────────────────────────────
  Widget _buildStatCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Overview',
            style: TextStyle(color: _C.textPrimary,
                fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _LiveStatCard(
                stream: _barbersCol.snapshots(),
                label: 'Barbers',
                icon: Icons.content_cut,
                color: _C.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LiveStatCard(
                stream: _servicesCol.snapshots(),
                label: 'Services',
                icon: Icons.spa_outlined,
                color: _C.gold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _LiveStatCard(
                stream: _bookingsCol.snapshots(),
                label: 'Bookings',
                icon: Icons.calendar_today_outlined,
                color: const Color(0xFF42A5F5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LiveStatCard(
                stream: _usersCol.snapshots(),
                label: 'Customers',
                icon: Icons.people_outline,
                color: const Color(0xFF66BB6A),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Quick actions ──────────────────────────────────────────────────────────
  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Actions',
            style: TextStyle(color: _C.textPrimary,
                fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Row(
          children: [
            // ── Add Barber ──────────────────────────────────────────────
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context){
                    return Barbers();
                  }));
                  // TODO: Navigator.push to your Barbers admin page
                },
                child: Container(
                  height: 90,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7B0000), _C.red],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: _C.red.withOpacity(0.40),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -12, top: -12,
                        child: Container(
                          width: 70, height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.07),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(Icons.person_add_outlined,
                                  color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Add Barber',
                                    style: TextStyle(color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14)),
                                SizedBox(height: 2),
                                Text('Manage team',
                                    style: TextStyle(
                                        color: Colors.white60, fontSize: 11)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // ── Add Service ─────────────────────────────────────────────
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context){
                    return Admin();
                  }));
                  // TODO: Navigator.push to your Services admin page
                },
                child: Container(
                  height: 90,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7B6200), Color(0xFFF9A825)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: _C.gold.withOpacity(0.30),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -12, top: -12,
                        child: Container(
                          width: 70, height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.07),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(Icons.content_cut,
                                  color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Add Service',
                                    style: TextStyle(color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14)),
                                SizedBox(height: 2),
                                Text('Manage menu',
                                    style: TextStyle(
                                        color: Colors.white60, fontSize: 11)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Recent bookings ────────────────────────────────────────────────────────
  Widget _buildRecentBookings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Recent Bookings',
                style: TextStyle(color: _C.textPrimary,
                    fontSize: 17, fontWeight: FontWeight.w800)),
            Row(
              children: [
                Container(width: 7, height: 7,
                    decoration: const BoxDecoration(
                        color: Colors.green, shape: BoxShape.circle)),
                const SizedBox(width: 5),
                const Text('Live',
                    style: TextStyle(color: Colors.green, fontSize: 11)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot>(
          stream: _bookingsCol
              .orderBy('createdAt', descending: true)
              .limit(5)
              .snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(
                      color: _C.red, strokeWidth: 2.5),
                ),
              );
            }

            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return _emptyState(
                  Icons.calendar_today_outlined, 'No bookings yet');
            }

            return Column(
              children: snap.data!.docs.map((doc) {
                final d          = doc.data() as Map<String, dynamic>;
                final service    = d['service']  as String? ?? '—';
                final barber     = d['barber']   as String? ?? '—';
                final date       = d['date']     as String? ?? '—';
                final time       = d['time']     as String? ?? '—';
                final status     = d['status']   as String? ?? 'Pending';
                final isConfirmed = status == 'Confirmed';

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _C.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _C.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(
                          color: _C.red.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(Icons.content_cut,
                            color: _C.red, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(service,
                                style: const TextStyle(
                                    color: _C.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                            const SizedBox(height: 3),
                            Text('$barber · $date · $time',
                                style: const TextStyle(
                                    color: _C.textSecondary, fontSize: 11)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: isConfirmed
                              ? Colors.green.withOpacity(0.12)
                              : _C.gold.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(status,
                            style: TextStyle(
                              color: isConfirmed ? Colors.green : _C.gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            )),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // ── Barber status list ─────────────────────────────────────────────────────
  Widget _buildBarberStatus() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Barber Status',
                style: TextStyle(color: _C.textPrimary,
                    fontSize: 17, fontWeight: FontWeight.w800)),
            Row(
              children: [
                Container(width: 7, height: 7,
                    decoration: const BoxDecoration(
                        color: Colors.green, shape: BoxShape.circle)),
                const SizedBox(width: 5),
                const Text('Live',
                    style: TextStyle(color: Colors.green, fontSize: 11)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot>(
          stream: _barbersCol.orderBy('createdAt', descending: true).snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(
                      color: _C.red, strokeWidth: 2.5),
                ),
              );
            }

            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return _emptyState(Icons.people_outline, 'No barbers added yet');
            }

            return Column(
              children: snap.data!.docs.map((doc) {
                final d        = doc.data() as Map<String, dynamic>;
                final name     = d['fullname'] as String? ?? '—';
                final role     = d['worktype'] as String? ?? '—';
                final status   = d['status']   as String? ?? 'Available';
                final ratings  = d['ratings']  as String? ?? '—';
                final initials = name.trim().isNotEmpty
                    ? name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase()
                    : '?';

                Color statusColor;
                switch (status) {
                  case 'Busy':     statusColor = _C.redLight;    break;
                  case 'On Leave': statusColor = _C.gold;        break;
                  default:         statusColor = Colors.green;
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _C.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _C.border),
                  ),
                  child: Row(
                    children: [
                      // Avatar
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: _C.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: _C.red.withOpacity(0.35)),
                        ),
                        alignment: Alignment.center,
                        child: Text(initials,
                            style: const TextStyle(
                                color: _C.red,
                                fontWeight: FontWeight.w900,
                                fontSize: 14)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name,
                                style: const TextStyle(
                                    color: _C.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                            const SizedBox(height: 3),
                            Text(role,
                                style: const TextStyle(
                                    color: _C.textSecondary, fontSize: 11)),
                          ],
                        ),
                      ),
                      // Rating
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: _C.gold, size: 13),
                          const SizedBox(width: 3),
                          Text(ratings,
                              style: const TextStyle(
                                  color: _C.gold,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(width: 10),
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6, height: 6,
                              decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 5),
                            Text(status,
                                style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // ── Empty state helper ─────────────────────────────────────────────────────
  Widget _emptyState(IconData icon, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: _C.border, size: 36),
          const SizedBox(height: 10),
          Text(message,
              style: const TextStyle(
                  color: _C.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// ── Live stat card widget ─────────────────────────────────────────────────────
class _LiveStatCard extends StatelessWidget {
  final Stream<QuerySnapshot> stream;
  final String label;
  final IconData icon;
  final Color color;

  const _LiveStatCard({
    required this.stream,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (_, snap) {
        final count = snap.data?.docs.length ?? 0;
        final loading = snap.connectionState == ConnectionState.waiting;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _C.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _C.border),
          ),
          child: Row(
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  loading
                      ? SizedBox(
                    width: 28, height: 20,
                    child: LinearProgressIndicator(
                      color: color,
                      backgroundColor: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )
                      : Text('$count',
                      style: TextStyle(
                          color: color,
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                  Text(label,
                      style: const TextStyle(
                          color: _C.textSecondary, fontSize: 12)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}