import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedTrip {
  final String id, title, location, dateRange, budget, duration, aiPlan, imageUrl;
  final Color accentColor;
  final DateTime savedAt;
  final int travelers;
  // Conversation history stored as JSON list of {role, content}
  final List<Map<String, String>> conversationHistory;
  // User rating (0 = not rated, 1-5 = rated)
  final double userRating;
  final String userReview;

  SavedTrip({
    required this.id, required this.title, required this.location,
    required this.dateRange, required this.budget, required this.duration,
    required this.aiPlan, required this.imageUrl, required this.accentColor,
    required this.savedAt, required this.travelers,
    this.conversationHistory = const [],
    this.userRating = 0,
    this.userReview = '',
  });

  SavedTrip copyWith({double? userRating, String? userReview}) => SavedTrip(
    id: id, title: title, location: location, dateRange: dateRange,
    budget: budget, duration: duration, aiPlan: aiPlan, imageUrl: imageUrl,
    accentColor: accentColor, savedAt: savedAt, travelers: travelers,
    conversationHistory: conversationHistory,
    userRating: userRating ?? this.userRating,
    userReview: userReview ?? this.userReview,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'location': location, 'dateRange': dateRange,
    'budget': budget, 'duration': duration, 'aiPlan': aiPlan, 'imageUrl': imageUrl,
    'accentColor': accentColor.value, 'savedAt': savedAt.toIso8601String(),
    'travelers': travelers,
    'conversationHistory': conversationHistory,
    'userRating': userRating,
    'userReview': userReview,
  };

  factory SavedTrip.fromJson(Map<String, dynamic> j) {
    List<Map<String, String>> hist = [];
    if (j['conversationHistory'] != null) {
      try {
        hist = (j['conversationHistory'] as List)
            .map((e) => Map<String, String>.from(e as Map))
            .toList();
      } catch (_) {}
    }
    return SavedTrip(
      id: j['id'] ?? '', title: j['title'] ?? '', location: j['location'] ?? '',
      dateRange: j['dateRange'] ?? '', budget: j['budget'] ?? '',
      duration: j['duration'] ?? '', aiPlan: j['aiPlan'] ?? '',
      imageUrl: j['imageUrl'] ?? '',
      accentColor: Color(j['accentColor'] ?? 0xFF009688),
      savedAt: j['savedAt'] is Timestamp
          ? (j['savedAt'] as Timestamp).toDate()
          : DateTime.tryParse(j['savedAt'] ?? '') ?? DateTime.now(),
      travelers: j['travelers'] ?? 1,
      conversationHistory: hist,
      userRating: (j['userRating'] ?? 0).toDouble(),
      userReview: j['userReview'] ?? '',
    );
  }
}

class TripsStorage {
  static const _localKey = 'saved_trips_v2';
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static CollectionReference? get _ref {
    final uid = _uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).collection('trips');
  }

  static Future<List<SavedTrip>> load() async {
    final ref = _ref;
    if (ref != null) {
      try {
        final snap = await ref.orderBy('savedAt', descending: true).get();
        final trips = snap.docs.map((d) => SavedTrip.fromJson(d.data() as Map<String, dynamic>)).toList();
        await _saveLocal(trips);
        return trips;
      } catch (e) {
        debugPrint('Firestore load error: $e');
      }
    }
    return _loadLocal();
  }

  static Future<void> add(SavedTrip trip) async {
    final ref = _ref;
    if (ref != null) {
      try {
        final data = trip.toJson();
        data['savedAt'] = FieldValue.serverTimestamp();
        await ref.doc(trip.id).set(data);
        debugPrint('✅ Trip saved to Firestore: ${trip.title}');
        return;
      } catch (e) {
        debugPrint('Firestore add error: $e');
      }
    }
    final trips = await _loadLocal();
    trips.insert(0, trip);
    await _saveLocal(trips);
  }

  static Future<void> remove(String id) async {
    final ref = _ref;
    if (ref != null) {
      try {
        await ref.doc(id).delete();
        return;
      } catch (e) {
        debugPrint('Firestore delete error: $e');
      }
    }
    final trips = await _loadLocal();
    trips.removeWhere((t) => t.id == id);
    await _saveLocal(trips);
  }

  static Future<List<SavedTrip>> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_localKey);
    if (raw == null) return [];
    try { return (jsonDecode(raw) as List).map((e) => SavedTrip.fromJson(e)).toList(); }
    catch (_) { return []; }
  }

  static Future<void> _saveLocal(List<SavedTrip> trips) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localKey, jsonEncode(trips.map((t) => t.toJson()).toList()));
  }

  static Future<void> update(SavedTrip trip) async {
    final ref = _ref;
    if (ref != null) {
      try {
        await ref.doc(trip.id).set(trip.toJson(), SetOptions(merge: true));
        return;
      } catch (e) {
        debugPrint('Firestore update error: $e');
      }
    }
    final trips = await _loadLocal();
    final idx = trips.indexWhere((t) => t.id == trip.id);
    if (idx >= 0) { trips[idx] = trip; await _saveLocal(trips); }
  }
}