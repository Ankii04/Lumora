import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/supabase_service.dart';
import '../services/cache_service.dart';
import '../services/location_service.dart';
import '../models/mood.dart';
import 'package:geolocator/geolocator.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  List<Mood> _moods = [];
  bool _loadingMood = true;

  final List<Map<String, String>> _moodOptions = [
    {'emoji': '😍', 'text': 'In love'},
    {'emoji': '😊', 'text': 'Happy'},
    {'emoji': '😎', 'text': 'Cool'},
    {'emoji': '🥰', 'text': 'Grateful'},
    {'emoji': '😴', 'text': 'Sleepy'},
    {'emoji': '😔', 'text': 'Sad'},
    {'emoji': '😤', 'text': 'Frustrated'},
    {'emoji': '🤩', 'text': 'Excited'},
    {'emoji': '😌', 'text': 'Peaceful'},
    {'emoji': '🥺', 'text': 'Emotional'},
  ];

  @override
  void initState() {
    super.initState();
    _loadMoods();
  }

  Future<void> _loadMoods() async {
    // 1. Load from cache first for immediate UI
    if (_moods.isEmpty) {
      final cached = await CacheService.getCachedMoods();
      if (cached.isNotEmpty && mounted) {
        setState(() {
          _moods = cached.map((e) => Mood.fromJson(e)).toList();
          _loadingMood = false;
        });
      }
    }

    // 2. Fetch fresh data from Supabase
    try {
      final moods = await SupabaseService.getMoods();
      if (mounted) {
        setState(() {
          _moods = moods;
          _loadingMood = false;
        });
        // 3. Update cache
        CacheService.cacheMoods(moods.map((e) => e.toJson()).toList());
      }
    } catch (_) {
      if (mounted) setState(() => _loadingMood = false);
    }
  }

  Future<void> _pickMood() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: LumoraColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('How are you feeling? 💭', style: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12, runSpacing: 12,
              children: _moodOptions.map((m) => GestureDetector(
                onTap: () async {
                  Navigator.pop(ctx);
                  Position? pos;
                  try {
                    pos = await LocationService.getCurrentPosition();
                  } catch (e) {
                    debugPrint("Location fetch failed: $e");
                  }
                  
                  await SupabaseService.setMood(
                    m['emoji']!, 
                    m['text']!, 
                    latitude: pos?.latitude, 
                    longitude: pos?.longitude
                  );
                  _loadMoods();
                },
                child: Column(
                  children: [
                    Text(m['emoji']!, style: const TextStyle(fontSize: 36)),
                    Text(m['text']!, style: GoogleFonts.poppins(color: LumoraColors.textSecondary, fontSize: 12)),
                  ],
                ),
              )).toList(),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: LumoraColors.bgGradient),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Today's Mood", style: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                GestureDetector(
                  onTap: _pickMood,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(gradient: LumoraColors.primaryGradient, borderRadius: BorderRadius.circular(12)),
                    child: Text('Set Mood', style: GoogleFonts.poppins(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loadingMood
                ? const Center(child: CircularProgressIndicator(color: LumoraColors.primary))
                : _moods.isEmpty
                    ? Center(child: Text('No moods logged!\nHow are you feeling? 😊', textAlign: TextAlign.center, style: GoogleFonts.poppins(color: LumoraColors.textHint, fontSize: 16, height: 1.6)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _moods.length,
                        itemBuilder: (_, i) {
                          final mood = _moods[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(gradient: LumoraColors.cardGradient, borderRadius: BorderRadius.circular(16), border: Border.all(color: LumoraColors.glassBorder)),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Text(mood.emoji, style: const TextStyle(fontSize: 36)),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(mood.moodText, style: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
                                      Text('${mood.userName} • ${mood.date.toString().substring(0, 10)}', style: GoogleFonts.poppins(color: LumoraColors.textHint, fontSize: 12)),
                                      if (mood.latitude != null)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.location_on_outlined, color: LumoraColors.primary, size: 12),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${mood.latitude!.toStringAsFixed(3)}, ${mood.longitude!.toStringAsFixed(3)}',
                                                style: GoogleFonts.poppins(color: LumoraColors.textHint, fontSize: 11, fontWeight: FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (mood.userId == SupabaseService.currentUserId)
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: LumoraColors.textHint, size: 20),
                                    onPressed: () async {
                                      await SupabaseService.deleteMood(mood.id);
                                      _loadMoods();
                                    },
                                  ),
                              ],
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
