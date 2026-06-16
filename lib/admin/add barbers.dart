import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// ── Brand tokens (matches app theme) ─────────────────────────────────────────
class _C {
  static const bg             = Color(0xFF0D0D0D);
  static const surface        = Color(0xFF1A1A1A);
  static const surfaceAlt     = Color(0xFF242424);
  static const red            = Color(0xFFB71C1C);
  static const redLight       = Color(0xFFE53935);
  static const gold           = Color(0xFFFFD700);
  static const textPrimary    = Color(0xFFF5F5F5);
  static const textSecondary  = Color(0xFF9E9E9E);
  static const border         = Color(0xFF2C2C2C);
  static const success        = Color(0xFF2E7D32);
}

// ── Status options ─────────────────────────────────────────────────────────
const _statusOptions   = ['Available', 'Busy', 'On Leave'];
const _workTypeOptions = ['Senior Barber', 'Style Specialist', 'Beard Expert', 'Junior Barber'];

class Barbers extends StatefulWidget {
  const Barbers({super.key});

  @override
  State<Barbers> createState() => _BarbersState();
}

class _BarbersState extends State<Barbers> {
  // ── Controllers ────────────────────────────────────────────────────────────
  final _formKey            = GlobalKey<FormState>();
  final _fullnameController  = TextEditingController();
  final _totalcutController  = TextEditingController();
  final _ratingsController   = TextEditingController();
  final _telephoneController = TextEditingController();
  final _locationController  = TextEditingController();

  String _selectedWorkType = _workTypeOptions[0];
  String _selectedStatus   = _statusOptions[0];
  bool   _isLoading        = false;

  final _col = FirebaseFirestore.instance.collection('Barbers');

  @override
  void dispose() {
    _fullnameController.dispose();
    _totalcutController.dispose();
    _ratingsController.dispose();
    _telephoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ── Submit ─────────────────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _col.add({
        'fullname':  _fullnameController.text.trim(),
        'totalcut':  _totalcutController.text.trim(),
        'worktype':  _selectedWorkType,
        'status':    _selectedStatus,
        'ratings':   _ratingsController.text.trim(),
        'telephone': _telephoneController.text.trim(),
        'location':  _locationController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      _fullnameController.clear();
      _totalcutController.clear();
      _ratingsController.clear();
      _telephoneController.clear();
      _locationController.clear();
      setState(() {
        _selectedWorkType = _workTypeOptions[0];
        _selectedStatus   = _statusOptions[0];
      });

      if (!mounted) return;
      _showSnack('Barber added successfully ✓', isError: false);
    } catch (e) {
      if (!mounted) return;
      _showSnack('Failed to save: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Delete ─────────────────────────────────────────────────────────────────
  Future<void> _delete(String docId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _C.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Barber',
            style: TextStyle(color: _C.textPrimary, fontWeight: FontWeight.w800)),
        content: Text('Remove "$name" from the team?',
            style: const TextStyle(color: _C.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: _C.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove',
                style: TextStyle(color: _C.redLight)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _col.doc(docId).delete();
      if (mounted) _showSnack('"$name" removed.', isError: false);
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: isError ? _C.redLight : _C.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildForm(),
                    const SizedBox(height: 32),
                    _buildBarbersList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: const BoxDecoration(
        color: _C.surface,
        border: Border(bottom: BorderSide(color: _C.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: _C.red,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.people_alt_outlined,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Admin Panel',
                  style: TextStyle(color: _C.textPrimary,
                      fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
              Text('Blade & Style · Barbers',
                  style: TextStyle(color: _C.textSecondary, fontSize: 12)),
            ],
          ),
          const Spacer(),
          // Live count badge
          StreamBuilder<QuerySnapshot>(
            stream: _col.snapshots(),
            builder: (_, snap) {
              final count = snap.data?.docs.length ?? 0;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _C.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _C.red.withOpacity(0.3)),
                ),
                child: Text('$count barbers',
                    style: const TextStyle(color: _C.red,
                        fontSize: 12, fontWeight: FontWeight.w700)),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Form ───────────────────────────────────────────────────────────────────
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          const Text('Add New Barber',
              style: TextStyle(color: _C.textPrimary,
                  fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Fill in the details and tap Save.',
              style: TextStyle(color: _C.textSecondary, fontSize: 13)),
          const SizedBox(height: 20),

          // Full name
          _label('Full Name'),
          _field(
            controller: _fullnameController,
            hint: 'e.g. Kwame Asante',
            icon: Icons.person_outline,
            validator: (v) =>
            (v == null || v.isEmpty) ? 'Enter barber\'s full name' : null,
          ),
          const SizedBox(height: 16),

          // Telephone + Total cuts (side by side)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Telephone'),
                    _field(
                      controller: _telephoneController,
                      hint: 'e.g. 0241234567',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (v) =>
                      (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Total Cuts'),
                    _field(
                      controller: _totalcutController,
                      hint: 'e.g. 1200',
                      icon: Icons.content_cut,
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                      (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Ratings + Location (side by side)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Rating (0 – 5)'),
                    _field(
                      controller: _ratingsController,
                      hint: 'e.g. 4.9',
                      icon: Icons.star_outline,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        final d = double.tryParse(v);
                        if (d == null || d < 0 || d > 5) return '0 – 5 only';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Location'),
                    _field(
                      controller: _locationController,
                      hint: 'e.g. Accra, Osu',
                      icon: Icons.location_on_outlined,
                      validator: (v) =>
                      (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Work type dropdown
          _label('Work Type'),
          _dropdown(
            value: _selectedWorkType,
            items: _workTypeOptions,
            icon: Icons.work_outline,
            onChanged: (v) => setState(() => _selectedWorkType = v!),
          ),
          const SizedBox(height: 16),

          // Status selector
          _label('Availability Status'),
          const SizedBox(height: 10),
          _buildStatusPicker(),
          const SizedBox(height: 28),

          // Submit button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_C.red, _C.redLight],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _C.red.withOpacity(0.40),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2.5),
                )
                    : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_upload_outlined,
                        color: Colors.white, size: 20),
                    SizedBox(width: 10),
                    Text('SAVE TO FIRESTORE',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Status chip picker ─────────────────────────────────────────────────────
  Widget _buildStatusPicker() {
    const colors = {
      'Available': Colors.green,
      'Busy':      _C.redLight,
      'On Leave':  _C.gold,
    };
    return Row(
      children: _statusOptions.map((s) {
        final active = _selectedStatus == s;
        final color  = colors[s] ?? _C.textSecondary;
        return GestureDetector(
          onTap: () => setState(() => _selectedStatus = s),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: active ? color.withOpacity(0.15) : _C.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? color : _C.border,
                width: active ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: active ? color : _C.textSecondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(s,
                    style: TextStyle(
                      color: active ? color : _C.textSecondary,
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    )),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Live barbers list ──────────────────────────────────────────────────────
  Widget _buildBarbersList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Current Barbers',
                style: TextStyle(color: _C.textPrimary,
                    fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            Container(
              width: 6, height: 6,
              decoration: const BoxDecoration(
                  color: Colors.green, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            const Text('Live',
                style: TextStyle(color: Colors.green, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot>(
          stream: _col.orderBy('createdAt', descending: true).snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: _C.red),
                ),
              );
            }

            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: _C.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _C.border),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.people_alt_outlined,
                        color: _C.border, size: 40),
                    SizedBox(height: 12),
                    Text('No barbers yet',
                        style: TextStyle(color: _C.textSecondary,
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4),
                    Text('Add your first barber above.',
                        style: TextStyle(
                            color: _C.textSecondary, fontSize: 12)),
                  ],
                ),
              );
            }

            return Column(
              children: snap.data!.docs.map((doc) {
                final d = doc.data() as Map<String, dynamic>;
                return _BarberTile(
                  docId:     doc.id,
                  fullname:  d['fullname']  ?? '',
                  worktype:  d['worktype']  ?? '',
                  totalcut:  d['totalcut']  ?? '',
                  ratings:   d['ratings']   ?? '',
                  telephone: d['telephone'] ?? '',
                  location:  d['location']  ?? '',
                  status:    d['status']    ?? 'Available',
                  onDelete: () =>
                      _delete(doc.id, d['fullname'] ?? 'Barber'),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // ── Shared helpers ─────────────────────────────────────────────────────────
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text,
        style: const TextStyle(
            color: _C.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5)),
  );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: _C.textPrimary, fontSize: 14),
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _C.textSecondary, fontSize: 13),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, color: _C.textSecondary, size: 18),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 44),
        filled: true,
        fillColor: _C.surface,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.red, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.redLight),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.redLight, width: 1.5),
        ),
        errorStyle: const TextStyle(color: _C.redLight, fontSize: 11),
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      dropdownColor: _C.surfaceAlt,
      style: const TextStyle(color: _C.textPrimary, fontSize: 14),
      icon: const Icon(Icons.keyboard_arrow_down_rounded,
          color: _C.textSecondary),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: _C.textSecondary, size: 18),
        prefixIconConstraints: const BoxConstraints(minWidth: 44),
        filled: true,
        fillColor: _C.surface,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _C.red, width: 1.5),
        ),
      ),
      items: items
          .map((s) => DropdownMenuItem(
        value: s,
        child: Text(s),
      ))
          .toList(),
    );
  }
}

// ── Barber tile ───────────────────────────────────────────────────────────────
class _BarberTile extends StatelessWidget {
  final String docId, fullname, worktype, totalcut,
      ratings, telephone, location, status;
  final VoidCallback onDelete;

  const _BarberTile({
    required this.docId,
    required this.fullname,
    required this.worktype,
    required this.totalcut,
    required this.ratings,
    required this.telephone,
    required this.location,
    required this.status,
    required this.onDelete,
  });

  Color get _statusColor {
    switch (status) {
      case 'Busy':     return _C.redLight;
      case 'On Leave': return _C.gold;
      default:         return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final initials = fullname.trim().isNotEmpty
        ? fullname.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase()
        : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      child: Column(
        children: [
          // ── Top row: avatar + name + delete ───────────────────────────
          Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: _C.surfaceAlt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _C.red.withOpacity(0.4)),
                ),
                alignment: Alignment.center,
                child: Text(initials,
                    style: const TextStyle(color: _C.red,
                        fontWeight: FontWeight.w900, fontSize: 16)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fullname,
                        style: const TextStyle(color: _C.textPrimary,
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 3),
                    Text(worktype,
                        style: const TextStyle(
                            color: _C.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6, height: 6,
                      decoration: BoxDecoration(
                          color: _statusColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 5),
                    Text(status,
                        style: TextStyle(color: _statusColor,
                            fontSize: 11, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Delete
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: _C.redLight.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _C.redLight.withOpacity(0.3)),
                  ),
                  child: const Icon(Icons.delete_outline,
                      color: _C.redLight, size: 18),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(color: _C.border, height: 1),
          const SizedBox(height: 12),

          // ── Bottom row: stats ──────────────────────────────────────────
          Row(
            children: [
              _stat(Icons.content_cut,      '$totalcut cuts', _C.textSecondary),
              const SizedBox(width: 16),
              _stat(Icons.star_rounded,     ratings,          _C.gold),
              const SizedBox(width: 16),
              _stat(Icons.phone_outlined,   telephone,        _C.textSecondary),
              const Spacer(),
              _stat(Icons.location_on_outlined, location,     _C.textSecondary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 13),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(color: color,
                fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}