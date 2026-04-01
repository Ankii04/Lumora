import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message.dart';
import '../models/note.dart';
import '../models/mood.dart';

class SupabaseService {
  static final SupabaseClient _client = Supabase.instance.client;

  static SupabaseClient get client => _client;

  // ─── AUTH ──────────────────────────────────────────────
  static User? get currentUser => _client.auth.currentUser;

  static Stream<AuthState> get authStateChanges =>
      _client.auth.onAuthStateChange;

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final res = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );
    return res;
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async => await _client.auth.signOut();

  static String get currentUserName =>
      _client.auth.currentUser?.userMetadata?['name'] as String? ?? 'Me';

  static String get currentUserId => _client.auth.currentUser?.id ?? '';

  // ─── MESSAGES ──────────────────────────────────────────
  static Future<List<Message>> getMessages() async {
    final data = await _client
        .from('messages')
        .select()
        .order('created_at', ascending: true)
        .limit(100);
    return (data as List).map((e) => Message.fromJson(e)).toList();
  }

  static Stream<List<Map<String, dynamic>>> messagesStream() {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true)
        .limit(100);
  }

  static Future<void> sendMessage(String content) async {
    await _client.from('messages').insert({
      'sender_id': currentUserId,
      'sender_name': currentUserName,
      'content': content,
    });
  }

  static Future<void> deleteMessage(String id) async {
    await _client.from('messages').delete().eq('id', id);
  }

  // ─── NOTES ─────────────────────────────────────────────
  static Future<List<StickyNote>> getNotes() async {
    final data = await _client
        .from('sticky_notes')
        .select()
        .order('created_at', ascending: false);
    final allNotes = (data as List).map((e) => StickyNote.fromJson(e)).toList();
    // Filter private notes: show if shared, OR if self created it
    return allNotes.where((n) => !n.isPrivate || n.userId == currentUserId).toList();
  }

  static Future<void> addNote(String content, String color, bool isPrivate) async {
    final prefix = isPrivate ? 'self:' : 'shared:';
    await _client.from('sticky_notes').insert({
      'user_id': currentUserId,
      'content': content,
      'color': '$prefix$color',
    });
  }

  static Future<void> deleteNote(String id) async {
    await _client.from('sticky_notes').delete().eq('id', id);
  }

  // ─── MOODS ─────────────────────────────────────────────
  static Future<List<Mood>> getMoods() async {
    final data = await _client
        .from('moods')
        .select()
        .order('date', ascending: false)
        .limit(20);
    return (data as List).map((e) => Mood.fromJson(e)).toList();
  }

  static Future<void> setMood(String emoji, String moodText, {double? latitude, double? longitude}) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    // Upsert: update if today's mood exists, else insert
    await _client.from('moods').upsert({
      'user_id': currentUserId,
      'user_name': currentUserName,
      'emoji': emoji,
      'mood_text': moodText,
      'date': today,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    }, onConflict: 'user_id,date');
  }

  static Future<void> deleteMood(String id) async {
    await _client.from('moods').delete().eq('id', id);
  }

}
