import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/supabase_service.dart';
import '../services/cache_service.dart';
import '../models/note.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<StickyNote> _notes = [];
  bool _loading = true;

  final List<String> _colors = [
    '#B16CEA', '#FF6B9D', '#FFD700', '#4CAF50',
    '#2196F3', '#FF5722', '#00BCD4', '#E91E63',
  ];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    // 1. Load from cache first
    if (_notes.isEmpty) {
      final cached = await CacheService.getCachedNotes();
      if (cached.isNotEmpty && mounted) {
        setState(() {
          _notes = cached.map((e) => StickyNote.fromJson(e)).toList();
          _loading = false;
        });
      }
    }

    // 2. Fetch fresh data
    try {
      final notes = await SupabaseService.getNotes();
      if (mounted) {
        setState(() {
          _notes = notes;
          _loading = false;
        });
        // 3. Update cache
        CacheService.cacheNotes(notes.map((e) => e.toJson()).toList());
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addNote() async {
    String content = '';
    String selectedColor = _colors[0];
    bool isPrivate = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 16, left: 20, right: 20, top: 20),
          decoration: const BoxDecoration(
            color: LumoraColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: LumoraColors.textHint, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text('New Sticky Note', style: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                maxLines: 5,
                style: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 14),
                decoration: const InputDecoration(hintText: 'Write your note here...', filled: true, fillColor: LumoraColors.surfaceVariant),
                onChanged: (v) => content = v,
              ),
              const SizedBox(height: 16),
              Text('Pick colour:', style: GoogleFonts.poppins(color: LumoraColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colors.length,
                  itemBuilder: (_, i) {
                    final c = _hexToColor(_colors[i]);
                    final isSelected = selectedColor == _colors[i];
                    return GestureDetector(
                      onTap: () => setModalState(() => selectedColor = _colors[i]),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Share with:', style: GoogleFonts.poppins(color: LumoraColors.textSecondary, fontSize: 13)),
                  Container(
                    decoration: BoxDecoration(color: LumoraColors.surfaceVariant, borderRadius: BorderRadius.circular(12), border: Border.all(color: LumoraColors.glassBorder)),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => setModalState(() => isPrivate = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(color: !isPrivate ? LumoraColors.primary.withValues(alpha: 0.2) : Colors.transparent, borderRadius: BorderRadius.circular(11)),
                            child: Text('Friend', style: GoogleFonts.poppins(color: !isPrivate ? LumoraColors.primary : LumoraColors.textHint, fontSize: 13, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setModalState(() => isPrivate = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(color: isPrivate ? LumoraColors.primary.withValues(alpha: 0.2) : Colors.transparent, borderRadius: BorderRadius.circular(11)),
                            child: Text('Self Only', style: GoogleFonts.poppins(color: isPrivate ? LumoraColors.primary : LumoraColors.textHint, fontSize: 13, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: LumoraColors.primaryGradient, borderRadius: BorderRadius.circular(14)),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    onPressed: () async {
                      if (content.trim().isEmpty) return;
                      Navigator.pop(ctx);
                      await SupabaseService.addNote(content.trim(), selectedColor, isPrivate);
                      _loadNotes();
                    },
                    child: Text('Save Note', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _hexToColor(String hex) {
    final h = hex.replaceFirst('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: LumoraColors.bgGradient),
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: LumoraColors.primary))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Sticky Notes 📌', style: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: _addNote,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(gradient: LumoraColors.primaryGradient, borderRadius: BorderRadius.circular(12)),
                          child: Row(children: [
                            const Icon(Icons.add, color: Colors.white, size: 18),
                            const SizedBox(width: 4),
                            Text('Add', style: GoogleFonts.poppins(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _notes.isEmpty
                      ? Center(child: Text('No notes yet!\nTap + to add one 📌', textAlign: TextAlign.center, style: GoogleFonts.poppins(color: LumoraColors.textHint, fontSize: 16, height: 1.6)))
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.0),
                          itemCount: _notes.length,
                          itemBuilder: (_, i) {
                            final note = _notes[i];
                            final color = _hexToColor(note.actualColor);
                            return GestureDetector(
                              onLongPress: () async {
                                await SupabaseService.deleteNote(note.id);
                                _loadNotes();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
                                ),
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                                        if (note.isPrivate)
                                          const Icon(Icons.lock_rounded, color: LumoraColors.textSecondary, size: 14),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Expanded(child: Text(note.content, style: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 13, height: 1.4), overflow: TextOverflow.fade)),
                                  ],
                                ),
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
