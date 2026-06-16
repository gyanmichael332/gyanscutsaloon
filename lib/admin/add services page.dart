import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// ── Brand tokens (matches app theme) ─────────────────────────────────────────
class _C {
  static const bg          = Color(0xFF0D0D0D);
  static const surface     = Color(0xFF1A1A1A);
  static const surfaceAlt  = Color(0xFF242424);
  static const red         = Color(0xFFB71C1C);
  static const redLight    = Color(0xFFE53935);
  static const gold        = Color(0xFFFFD700);
  static const textPrimary = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFF9E9E9E);
  static const border      = Color(0xFF2C2C2C);
  static const success     = Color(0xFF2E7D32);
}

// ── Available icon options for services ───────────────────────────────────────
const _iconOptions = [
  (label: 'Scissors',     value: 'content_cut',              icon: Icons.content_cut),
  (label: 'Beard',        value: 'face_retouching_natural',  icon: Icons.face_retouching_natural),
  (label: 'Spa / Towel',  value: 'spa',                      icon: Icons.spa_outlined),
  (label: 'Style',        value: 'auto_fix_high',            icon: Icons.auto_fix_high),
  (label: 'Wash',         value: 'wash',                     icon: Icons.wash_outlined),
  (label: 'Razor',        value: 'bathroom',                 icon: Icons.bathroom_outlined),
];

class Admin extends StatefulWidget {
  const Admin({super.key});

  @override
  State<Admin> createState() => _AdminState();
}

class _AdminState extends State<Admin> {
  // ── Form state ─────────────────────────────────────────────────────────────
  final _formKey          = GlobalKey<FormState>();
  final _nameController   = TextEditingController();
  final _priceController  = TextEditingController();
  final _durationController = TextEditingController();
  final _descController   = TextEditingController();

  String  _selectedIcon   = _iconOptions[0].value;
  bool    _isLoading      = false;

  // ── Firestore list stream ──────────────────────────────────────────────────
  final _col = FirebaseFirestore.instance.collection('Services');

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // ── Submit to Firestore ────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _col.add({
        'name':      _nameController.text.trim(),
        'icon':      _selectedIcon,
        'price':     _priceController.text.trim(),
        'duration':  _durationController.text.trim(),
        'desc':      _descController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      _nameController.clear();
      _priceController.clear();
      _durationController.clear();
      _descController.clear();
      setState(() => _selectedIcon = _iconOptions[0].value);

      if (!mounted) return;
      _showSnack('Service added successfully ✓', isError: false);
    } catch (e) {
      if (!mounted) return;
      _showSnack('Failed to save: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Delete a service ───────────────────────────────────────────────────────
  Future<void> _delete(String docId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _C.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Service',
            style: TextStyle(color: _C.textPrimary, fontWeight: FontWeight.w800)),
        content: Text('Remove "$name" from services?',
            style: const TextStyle(color: _C.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: _C.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: _C.redLight)),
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
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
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
                    _buildServicesList(),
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
            child: const Icon(Icons.content_cut, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Admin Panel',
                  style: TextStyle(color: _C.textPrimary,
                      fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
              Text('Blade & Style · Services',
                  style: const TextStyle(color: _C.textSecondary, fontSize: 12)),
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
                child: Text('$count services',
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
          const Text('Add New Service',
              style: TextStyle(color: _C.textPrimary,
                  fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Fill in the details and tap Save.',
              style: TextStyle(color: _C.textSecondary, fontSize: 13)),
          const SizedBox(height: 20),

          // Service name
          _label('Service Name'),
          _field(
            controller: _nameController,
            hint: 'e.g. Classic Cut',
            icon: Icons.content_cut,
            validator: (v) => (v == null || v.isEmpty) ? 'Enter a service name' : null,
          ),
          const SizedBox(height: 16),

          // Price + Duration side by side
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Price (₵)'),
                    _field(
                      controller: _priceController,
                      hint: 'e.g. 35',
                      icon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Duration'),
                    _field(
                      controller: _durationController,
                      hint: 'e.g. 30 min',
                      icon: Icons.timer_outlined,
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Description
          _label('Description'),
          _field(
            controller: _descController,
            hint: 'Short description of the service…',
            icon: Icons.notes,
            maxLines: 3,
            validator: (v) => (v == null || v.isEmpty) ? 'Enter a description' : null,
          ),
          const SizedBox(height: 16),

          // Icon picker
          _label('Service Icon'),
          const SizedBox(height: 10),
          _buildIconPicker(),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
                    Icon(Icons.cloud_upload_outlined, color: Colors.white, size: 20),
                    SizedBox(width: 10),
                    Text('SAVE TO FIRESTORE',
                        style: TextStyle(color: Colors.white,
                            fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Icon picker grid ───────────────────────────────────────────────────────
  Widget _buildIconPicker() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _iconOptions.map((opt) {
        final active = _selectedIcon == opt.value;
        return GestureDetector(
          onTap: () => setState(() => _selectedIcon = opt.value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: active ? _C.red.withOpacity(0.12) : _C.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? _C.red : _C.border,
                width: active ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(opt.icon,
                    color: active ? _C.red : _C.textSecondary, size: 18),
                const SizedBox(width: 7),
                Text(opt.label,
                    style: TextStyle(
                      color: active ? _C.red : _C.textSecondary,
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    )),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Live services list from Firestore ──────────────────────────────────────
  Widget _buildServicesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Current Services',
                style: TextStyle(color: _C.textPrimary,
                    fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            Container(
              width: 6, height: 6,
              decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            const Text('Live', style: TextStyle(color: Colors.green, fontSize: 11)),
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
                    Icon(Icons.content_cut, color: _C.border, size: 40),
                    SizedBox(height: 12),
                    Text('No services yet',
                        style: TextStyle(color: _C.textSecondary,
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4),
                    Text('Add your first service above.',
                        style: TextStyle(color: _C.textSecondary, fontSize: 12)),
                  ],
                ),
              );
            }

            final docs = snap.data!.docs;
            return Column(
              children: docs.map((doc) {
                final d = doc.data() as Map<String, dynamic>;
                return _ServiceTile(
                  docId:    doc.id,
                  name:     d['name']    ?? '',
                  price:    d['price']   ?? '',
                  duration: d['duration'] ?? '',
                  desc:     d['desc']    ?? '',
                  iconKey:  d['icon']    ?? 'content_cut',
                  onDelete: () => _delete(doc.id, d['name'] ?? 'Service'),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text,
        style: const TextStyle(color: _C.textSecondary,
            fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
}

// ── Service tile widget ───────────────────────────────────────────────────────
class _ServiceTile extends StatelessWidget {
  final String docId, name, price, duration, desc, iconKey;
  final VoidCallback onDelete;

  const _ServiceTile({
    required this.docId,
    required this.name,
    required this.price,
    required this.duration,
    required this.desc,
    required this.iconKey,
    required this.onDelete,
  });

  IconData get _icon {
    return _iconOptions
        .firstWhere((o) => o.value == iconKey,
        orElse: () => _iconOptions.first)
        .icon;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              color: _C.red.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: _C.red, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(color: _C.textPrimary,
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 3),
                Text(desc,
                    style: const TextStyle(color: _C.textSecondary, fontSize: 12),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _chip('₵$price', _C.gold),
                    const SizedBox(width: 8),
                    _chip(duration, _C.textSecondary),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Delete button
          GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: _C.redLight.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _C.redLight.withOpacity(0.3)),
              ),
              child: const Icon(Icons.delete_outline, color: _C.redLight, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}