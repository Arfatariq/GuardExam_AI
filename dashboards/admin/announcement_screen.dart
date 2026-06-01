// ignore_for_file: deprecated_member_use
// lib/screens/invigilator/announcements_screen.dart
//
// pubspec.yaml dependencies needed:
//   image_picker: ^1.1.2
//   cloud_firestore: (already added)
//   firebase_storage: ^12.3.2   ← add this for image uploads

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AnnouncementsScreen extends StatefulWidget {
  final String invigilatorName;
  final String invigilatorId;

  const AnnouncementsScreen({
    super.key,
    required this.invigilatorName,
    required this.invigilatorId,
  });

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen>
    with SingleTickerProviderStateMixin {
  static const Color _bg     = Color(0xFF0D1117);
  static const Color _card   = Color(0xFF161B27);
  static const Color _border = Color(0xFF1E2533);
  static const Color _teal   = Color(0xFF0D9488);

  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _FeedTab(),
                _ScheduleTab(),
                _GalleryTab(),
              ],
            ),
          ),
        ]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPostDialog(context),
        backgroundColor: _teal,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white54, size: 18),
        ),
        const SizedBox(width: 4),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Announcements',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          Text('Post news, schedules & updates',
              style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.4))),
        ]),
      ]),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      height: 40,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: TabBar(
        controller: _tabCtrl,
        indicator: BoxDecoration(
          color: _teal,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white38,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        tabs: const [
          Tab(text: '📢  News'),
          Tab(text: '📅  Schedule'),
          Tab(text: '🖼️  Gallery'),
        ],
      ),
    );
  }

  // ── Post dialog ────────────────────────────────────────────────
  void _showPostDialog(BuildContext context) {
    final tab = _tabCtrl.index;
    if (tab == 0 || tab == 1) {
      _showTextPostDialog(context, tab == 1);
    } else {
      _showImagePickerDialog(context);
    }
  }

  void _showTextPostDialog(BuildContext ctx, bool isSchedule) {
    final titleCtrl   = TextEditingController();
    final bodyCtrl    = TextEditingController();
    final dateCtrl    = TextEditingController();
    final venueCtrl   = TextEditingController();
    String selectedTag = isSchedule ? 'Schedule' : 'General';
    final tags = ['General', 'Urgent', 'Schedule', 'Exam', 'Holiday'];

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: _card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (ctx2, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx2).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Handle
              Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.white24,
                      borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text(isSchedule ? 'Add Schedule' : 'Post Announcement',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 20),

              // Tag chips
              Wrap(spacing: 8, children: tags.map((t) {
                final sel = selectedTag == t;
                return GestureDetector(
                  onTap: () => setModal(() => selectedTag = t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel ? _teal : Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? _teal : Colors.white12),
                    ),
                    child: Text(t, style: TextStyle(
                        fontSize: 12, color: sel ? Colors.white : Colors.white54,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
                  ),
                );
              }).toList()),

              const SizedBox(height: 16),
              _modalField(titleCtrl, 'Title', Icons.title_rounded),
              const SizedBox(height: 12),
              _modalField(bodyCtrl, isSchedule ? 'Description' : 'Message',
                  Icons.notes_rounded, maxLines: 4),

              if (isSchedule) ...[
                const SizedBox(height: 12),
                _modalField(dateCtrl, 'Date & Time  (e.g. Jan 20, 2025 · 9:00 AM)',
                    Icons.calendar_today_outlined),
                const SizedBox(height: 12),
                _modalField(venueCtrl, 'Venue / Hall', Icons.location_on_outlined),
              ],

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    Navigator.pop(ctx2);
                    await _savePost(
                      type: isSchedule ? 'schedule' : 'news',
                      title: titleCtrl.text.trim(),
                      body: bodyCtrl.text.trim(),
                      tag: selectedTag,
                      extra: isSchedule
                          ? {'date': dateCtrl.text.trim(), 'venue': venueCtrl.text.trim()}
                          : {},
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('Publish', style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _showImagePickerDialog(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: _card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          const Text('Add Photo', style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _pickerOption(
              icon: Icons.camera_alt_rounded,
              label: 'Camera',
              color: _teal,
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
            )),
            const SizedBox(width: 12),
            Expanded(child: _pickerOption(
              icon: Icons.photo_library_rounded,
              label: 'Gallery',
              color: const Color(0xFF6B46C1),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
            )),
          ]),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  Widget _pickerOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }

  Widget _modalField(TextEditingController ctrl, String hint, IconData icon,
      {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14, color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13),
        prefixIcon: Icon(icon, size: 18, color: _teal.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.04),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _teal, width: 1.2)),
      ),
    );
  }

  // ── Save to Firestore ──────────────────────────────────────────
  Future<void> _savePost({
    required String type,
    required String title,
    required String body,
    required String tag,
    Map<String, dynamic> extra = const {},
  }) async {
    try {
      await FirebaseFirestore.instance.collection('announcements').add({
        'type':             type,
        'title':            title,
        'body':             body,
        'tag':              tag,
        'postedBy':         widget.invigilatorName,
        'postedById':       widget.invigilatorId,
        'createdAt':        FieldValue.serverTimestamp(),
        'imageUrl':         null,
        ...extra,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Posted successfully!'),
          backgroundColor: _teal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to post: $e'),
          backgroundColor: const Color(0xFFE24B4A),
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  // ── Pick & upload image ────────────────────────────────────────
  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
        source: source, imageQuality: 75, maxWidth: 1080);
    if (picked == null) return;

    // Show caption dialog
    final captionCtrl = TextEditingController();
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Caption', style: TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(File(picked.path), height: 160,
                width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: captionCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Caption (optional)',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
              filled: true, fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.white.withOpacity(0.5))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _uploadImage(File(picked.path), captionCtrl.text.trim());
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: _teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('Upload', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadImage(File file, String caption) async {
    try {
      // Show uploading snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Uploading image...'),
          duration: Duration(seconds: 30),
          behavior: SnackBarBehavior.floating,
        ));
      }

      final ref = FirebaseStorage.instance
          .ref('announcements/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(file);
      final url = await ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('announcements').add({
        'type':       'gallery',
        'title':      caption.isNotEmpty ? caption : 'Photo',
        'body':       caption,
        'tag':        'Photo',
        'imageUrl':   url,
        'postedBy':   widget.invigilatorName,
        'postedById': widget.invigilatorId,
        'createdAt':  FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Photo uploaded!'),
          backgroundColor: _teal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
        _tabCtrl.animateTo(2); // Switch to gallery tab
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: const Color(0xFFE24B4A),
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }
}

// ══════════════════════════════════════════════════════════════════
// TAB 1 — News Feed
// ══════════════════════════════════════════════════════════════════
class _FeedTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('announcements')
          .where('type', whereIn: ['news', 'schedule'])
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(
              color: Color(0xFF0D9488), strokeWidth: 2));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return const _EmptyState(
            icon: Icons.campaign_outlined,
            message: 'No announcements yet.\nTap + Post to add one.');
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final d = docs[i].data() as Map<String, dynamic>;
            return _NewsCard(data: d, docId: docs[i].id);
          },
        );
      },
    );
  }
}

class _NewsCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;
  const _NewsCard({required this.data, required this.docId});

  Color _tagColor(String tag) {
    switch (tag.toLowerCase()) {
      case 'urgent':   return const Color(0xFFE24B4A);
      case 'schedule': return const Color(0xFF185FA5);
      case 'exam':     return const Color(0xFFEF9F27);
      case 'holiday':  return const Color(0xFF0F6E56);
      default:         return const Color(0xFF0D9488);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tag      = data['tag']      ?? 'General';
    final title    = data['title']    ?? '';
    final body     = data['body']     ?? '';
    final postedBy = data['postedBy'] ?? '';
    final isSchedule = data['type'] == 'schedule';
    final date     = data['date']     ?? '';
    final venue    = data['venue']    ?? '';
    final ts       = data['createdAt'] as Timestamp?;
    final timeStr  = ts != null ? _formatTime(ts.toDate()) : '';
    final color    = _tagColor(tag);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF161B27),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E2533)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Top color bar
        Container(height: 3,
            decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)))),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Tag + time
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8)),
                child: Text(tag, style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w600, color: color)),
              ),
              if (isSchedule) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: const Color(0xFF185FA5).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8)),
                  child: const Text('📅 Schedule', style: TextStyle(
                      fontSize: 10, fontWeight: FontWeight.w600,
                      color: Color(0xFF185FA5))),
                ),
              ],
              const Spacer(),
              Text(timeStr, style: TextStyle(
                  fontSize: 10, color: Colors.white.withOpacity(0.35))),
            ]),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
            if (body.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(body, style: TextStyle(
                  fontSize: 13, color: Colors.white.withOpacity(0.6), height: 1.5)),
            ],
            if (isSchedule && (date.isNotEmpty || venue.isNotEmpty)) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(10)),
                child: Column(children: [
                  if (date.isNotEmpty)
                    _scheduleRow(Icons.calendar_today_outlined, date),
                  if (venue.isNotEmpty)
                    _scheduleRow(Icons.location_on_outlined, venue),
                ]),
              ),
            ],
            const SizedBox(height: 10),
            Row(children: [
              CircleAvatar(radius: 10,
                  backgroundColor: const Color(0xFF0D9488).withOpacity(0.2),
                  child: Text(
                    postedBy.isNotEmpty ? postedBy[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 9, color: Color(0xFF0D9488),
                        fontWeight: FontWeight.w700),
                  )),
              const SizedBox(width: 6),
              Text('Posted by $postedBy', style: TextStyle(
                  fontSize: 11, color: Colors.white.withOpacity(0.35))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _scheduleRow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [
      Icon(icon, size: 13, color: Colors.white38),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: TextStyle(
          fontSize: 12, color: Colors.white.withOpacity(0.55)))),
    ]),
  );

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

// ══════════════════════════════════════════════════════════════════
// TAB 2 — Schedule
// ══════════════════════════════════════════════════════════════════
class _ScheduleTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('announcements')
          .where('type', isEqualTo: 'schedule')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(
              color: Color(0xFF0D9488), strokeWidth: 2));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return const _EmptyState(
            icon: Icons.calendar_month_outlined,
            message: 'No schedules posted yet.\nTap + Post on the Schedule tab.');
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final d = docs[i].data() as Map<String, dynamic>;
            return _ScheduleCard(data: d);
          },
        );
      },
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _ScheduleCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final title    = data['title']    ?? '';
    final body     = data['body']     ?? '';
    final date     = data['date']     ?? '';
    final venue    = data['venue']    ?? '';
    final postedBy = data['postedBy'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF161B27),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF185FA5).withOpacity(0.25)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Left blue strip
        Container(width: 4,
            decoration: const BoxDecoration(
                color: Color(0xFF185FA5),
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16)))),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              if (body.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(body, style: TextStyle(
                    fontSize: 12, color: Colors.white.withOpacity(0.55))),
              ],
              const SizedBox(height: 10),
              if (date.isNotEmpty)
                _row(Icons.calendar_today_outlined, date),
              if (venue.isNotEmpty)
                _row(Icons.location_on_outlined, venue),
              const SizedBox(height: 6),
              Text('Posted by $postedBy', style: TextStyle(
                  fontSize: 10, color: Colors.white.withOpacity(0.3))),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _row(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [
      Icon(icon, size: 13, color: const Color(0xFF185FA5)),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: TextStyle(
          fontSize: 12, color: Colors.white.withOpacity(0.6)))),
    ]),
  );
}

// ══════════════════════════════════════════════════════════════════
// TAB 3 — Gallery
// ══════════════════════════════════════════════════════════════════
class _GalleryTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('announcements')
          .where('type', isEqualTo: 'gallery')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(
              color: Color(0xFF0D9488), strokeWidth: 2));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return const _EmptyState(
            icon: Icons.photo_library_outlined,
            message: 'No photos yet.\nTap + Post to add from camera or gallery.');
        }
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final d = docs[i].data() as Map<String, dynamic>;
            final url     = d['imageUrl']  as String? ?? '';
            final caption = d['title']     as String? ?? '';
            final by      = d['postedBy']  as String? ?? '';
            return _GalleryTile(url: url, caption: caption, postedBy: by);
          },
        );
      },
    );
  }
}

class _GalleryTile extends StatelessWidget {
  final String url, caption, postedBy;
  const _GalleryTile(
      {required this.url, required this.caption, required this.postedBy});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openFullscreen(context),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: const Color(0xFF161B27),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(fit: StackFit.expand, children: [
            url.isNotEmpty
                ? Image.network(url, fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) => progress == null
                        ? child
                        : const Center(child: CircularProgressIndicator(
                            color: Color(0xFF0D9488), strokeWidth: 2)),
                    errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.broken_image_outlined,
                            color: Colors.white24, size: 40)))
                : const Center(child: Icon(Icons.image_outlined,
                    color: Colors.white24, size: 40)),
            // Caption overlay
            if (caption.isNotEmpty)
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter, end: Alignment.topCenter,
                      colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                    ),
                  ),
                  child: Text(caption,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11,
                          color: Colors.white, fontWeight: FontWeight.w500)),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  void _openFullscreen(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(caption, style: const TextStyle(color: Colors.white, fontSize: 14)),
      ),
      body: Center(child: InteractiveViewer(
        child: Image.network(url, fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined,
                color: Colors.white38, size: 60)),
      )),
    )));
  }
}

// ── Empty state ────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 52, color: Colors.white12),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.3), height: 1.6)),
      ]),
    );
  }
}