import 'package:flutter/material.dart';
import 'main scaffold.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  // ── State ──────────────────────────────────────────────────────────────────
  int    _step            = 0; // 0=service, 1=barber, 2=datetime, 3=confirm
  int?   _selectedService;
  int?   _selectedBarber;
  int?   _selectedDay;
  String? _selectedTime;

  // ── Mock data ──────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _services = [
    {'icon': Icons.content_cut,             'name': 'Classic Cut',    'price': '₵35',  'duration': '30 min', 'desc': 'Precision scissor & clipper cut tailored to your style.'},
    {'icon': Icons.face_retouching_natural, 'name': 'Beard Trim',     'price': '₵20',  'duration': '20 min', 'desc': 'Shape and define your beard with expert lining.'},
    {'icon': Icons.spa_outlined,            'name': 'Hot Towel Shave','price': '₵45',  'duration': '45 min', 'desc': 'Traditional straight-razor shave with steamed towel.'},
    {'icon': Icons.auto_fix_high,           'name': 'Hair & Beard',   'price': '₵55',  'duration': '60 min', 'desc': 'Full grooming package — cut, trim, and finish.'},
    {'icon': Icons.wash_outlined,           'name': 'Hair Wash',      'price': '₵15',  'duration': '15 min', 'desc': 'Deep cleanse with premium shampoo and conditioner.'},
  ];

  final List<Map<String, String>> _barbers = [
    {'name': 'Kwame A.',  'role': 'Senior Barber',   'rating': '4.9', 'available': 'Available'},
    {'name': 'Kofi M.',   'role': 'Style Specialist', 'rating': '4.8', 'available': 'Available'},
    {'name': 'Ama S.',    'role': 'Beard Expert',     'rating': '4.7', 'available': 'Busy'},
  ];

  final List<Map<String, String>> _days = [
    {'day': 'Mon', 'date': '16'},
    {'day': 'Tue', 'date': '17'},
    {'day': 'Wed', 'date': '18'},
    {'day': 'Thu', 'date': '19'},
    {'day': 'Fri', 'date': '20'},
    {'day': 'Sat', 'date': '21'},
    {'day': 'Sun', 'date': '22'},
  ];

  final List<String> _times = [
    '09:00 AM','10:00 AM','11:00 AM','12:00 PM',
    '01:00 PM','02:00 PM','03:00 PM','04:00 PM','05:00 PM',
  ];

  // ── Helpers ────────────────────────────────────────────────────────────────
  bool get _canAdvance {
    switch (_step) {
      case 0: return _selectedService != null;
      case 1: return _selectedBarber != null;
      case 2: return _selectedDay != null && _selectedTime != null;
      default: return true;
    }
  }

  String get _stepLabel => ['Select Service', 'Choose Barber', 'Pick Date & Time', 'Confirm'][_step];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildProgressBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: [
                  _buildServiceStep(),
                  _buildBarberStep(),
                  _buildDateTimeStep(),
                  _buildConfirmStep(),
                ][_step],
              ),
            ),
            _buildFooter(),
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
          if (_step > 0)
            GestureDetector(
              onTap: () => setState(() => _step--),
              child: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 16),
              ),
            )
          else const SizedBox(width: 38),
          const Spacer(),
          Column(
            children: [
              const Text('BLADE & STYLE',
                  style: TextStyle(color: AppColors.textPrimary,
                      fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 3)),
              Text(_stepLabel,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
          const Spacer(),
          const SizedBox(width: 38),
        ],
      ),
    );
  }

  // ── Progress bar ───────────────────────────────────────────────────────────
  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: List.generate(4, (i) {
          final done   = i < _step;
          final active = i == _step;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 4,
                    decoration: BoxDecoration(
                      color: done || active ? AppColors.red : AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (i < 3) const SizedBox(width: 6),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ── Step 0: Services ───────────────────────────────────────────────────────
  Widget _buildServiceStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text('What service do you need?',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Pick one to get started.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),
        ..._services.asMap().entries.map((e) {
          final i = e.key; final s = e.value;
          final active = _selectedService == i;
          return GestureDetector(
            onTap: () => setState(() => _selectedService = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: active ? AppColors.red.withOpacity(0.1) : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: active ? AppColors.red : AppColors.border,
                    width: active ? 1.5 : 1),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      color: active ? AppColors.red : AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(s['icon'] as IconData,
                        color: active ? Colors.white : AppColors.textSecondary, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s['name'] as String,
                            style: TextStyle(
                              color: active ? AppColors.textPrimary : AppColors.textPrimary,
                              fontWeight: FontWeight.w700, fontSize: 15,
                            )),
                        const SizedBox(height: 3),
                        Text(s['desc'] as String,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(s['price'] as String,
                          style: TextStyle(
                            color: active ? AppColors.red : AppColors.gold,
                            fontWeight: FontWeight.w800, fontSize: 15,
                          )),
                      const SizedBox(height: 2),
                      Text(s['duration'] as String,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── Step 1: Barbers ────────────────────────────────────────────────────────
  Widget _buildBarberStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text('Choose your barber',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('All our barbers are certified professionals.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),
        ..._barbers.asMap().entries.map((e) {
          final i = e.key; final b = e.value;
          final active   = _selectedBarber == i;
          final busy     = b['available'] == 'Busy';
          final initials = b['name']!.split(' ').map((w) => w[0]).take(2).join();
          return GestureDetector(
            onTap: busy ? null : () => setState(() => _selectedBarber = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: busy ? AppColors.surface.withOpacity(0.5) : (active ? AppColors.red.withOpacity(0.1) : AppColors.surface),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: active ? AppColors.red : AppColors.border,
                    width: active ? 1.5 : 1),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active ? AppColors.red : AppColors.border, width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(initials,
                        style: TextStyle(
                          color: active ? AppColors.red : AppColors.textSecondary,
                          fontWeight: FontWeight.w800, fontSize: 16,
                        )),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b['name']!,
                            style: TextStyle(
                              color: busy ? AppColors.textSecondary : AppColors.textPrimary,
                              fontWeight: FontWeight.w700, fontSize: 15,
                            )),
                        const SizedBox(height: 3),
                        Text(b['role']!,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(children: [
                        const Icon(Icons.star_rounded, color: AppColors.gold, size: 14),
                        const SizedBox(width: 3),
                        Text(b['rating']!,
                            style: const TextStyle(color: AppColors.gold,
                                fontWeight: FontWeight.w700, fontSize: 13)),
                      ]),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: busy
                              ? AppColors.red.withOpacity(0.1)
                              : Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(b['available']!,
                            style: TextStyle(
                              color: busy ? AppColors.red : Colors.green,
                              fontSize: 11, fontWeight: FontWeight.w600,
                            )),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── Step 2: Date & Time ────────────────────────────────────────────────────
  Widget _buildDateTimeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text('Pick date & time',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('June 2025 — select an open slot.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),
        // Day selector
        SizedBox(
          height: 72,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _days.length,
            itemBuilder: (context, i) {
              final d      = _days[i];
              final active = _selectedDay == i;
              return GestureDetector(
                onTap: () => setState(() => _selectedDay = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: active ? AppColors.red : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: active ? AppColors.red : AppColors.border),
                    boxShadow: active ? [
                      BoxShadow(color: AppColors.red.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))
                    ] : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(d['day']!,
                          style: TextStyle(
                            color: active ? Colors.white70 : AppColors.textSecondary,
                            fontSize: 11,
                          )),
                      const SizedBox(height: 4),
                      Text(d['date']!,
                          style: TextStyle(
                            color: active ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w800, fontSize: 18,
                          )),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        const Text('Available Times',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 10,
            mainAxisSpacing: 10, childAspectRatio: 2.6,
          ),
          itemCount: _times.length,
          itemBuilder: (context, i) {
            final t      = _times[i];
            final active = _selectedTime == t;
            // Gray out a couple slots to simulate busy times
            final busy = i == 2 || i == 5;
            return GestureDetector(
              onTap: busy ? null : () => setState(() => _selectedTime = t),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: busy
                      ? AppColors.border.withOpacity(0.4)
                      : (active ? AppColors.red : AppColors.surface),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: active ? AppColors.red : AppColors.border,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(t,
                    style: TextStyle(
                      color: busy
                          ? AppColors.textSecondary.withOpacity(0.4)
                          : (active ? Colors.white : AppColors.textPrimary),
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    )),
              ),
            );
          },
        ),
      ],
    );
  }

  // ── Step 3: Confirm ────────────────────────────────────────────────────────
  Widget _buildConfirmStep() {
    if (_selectedService == null || _selectedBarber == null || _selectedDay == null || _selectedTime == null) {
      return const SizedBox();
    }
    final svc    = _services[_selectedService!];
    final barber = _barbers[_selectedBarber!];
    final day    = _days[_selectedDay!];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text('Confirm Booking',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Review your appointment details below.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 28),
        // Summary card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _confirmRow('Service',  svc['name'] as String),
              const Divider(color: AppColors.border, height: 24),
              _confirmRow('Price',    svc['price'] as String),
              const Divider(color: AppColors.border, height: 24),
              _confirmRow('Duration', svc['duration'] as String),
              const Divider(color: AppColors.border, height: 24),
              _confirmRow('Barber',   barber['name']!),
              const Divider(color: AppColors.border, height: 24),
              _confirmRow('Date',     '${day['day']}, Jun ${day['date']}'),
              const Divider(color: AppColors.border, height: 24),
              _confirmRow('Time',     _selectedTime!),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Policy note
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.gold.withOpacity(0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.gold.withOpacity(0.2)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.gold, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Free cancellation up to 2 hours before your appointment.',
                  style: TextStyle(color: AppColors.gold, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _confirmRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        Text(value,
            style: const TextStyle(color: AppColors.textPrimary,
                fontWeight: FontWeight.w700, fontSize: 14)),
      ],
    );
  }

  // ── Footer CTA ─────────────────────────────────────────────────────────────
  Widget _buildFooter() {
    final isLast = _step == 3;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: SizedBox(
        width: double.infinity, height: 54,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: _canAdvance
                ? const LinearGradient(colors: [AppColors.red, AppColors.redLight])
                : LinearGradient(colors: [AppColors.border, AppColors.border]),
            borderRadius: BorderRadius.circular(14),
            boxShadow: _canAdvance ? [
              BoxShadow(color: AppColors.red.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 6)),
            ] : [],
          ),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: _canAdvance ? () {
              if (isLast) {
                // TODO: submit booking to backend
                setState(() { _step = 0; _selectedService = null; _selectedBarber = null; _selectedDay = null; _selectedTime = null; });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    behavior: SnackBarBehavior.floating,
                    content: const Text('Booking confirmed! 🎉',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                );
              } else {
                setState(() => _step++);
              }
            } : null,
            child: Text(
              isLast ? 'CONFIRM BOOKING' : 'CONTINUE',
              style: const TextStyle(
                color: Colors.white, fontSize: 15,
                fontWeight: FontWeight.w800, letterSpacing: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}