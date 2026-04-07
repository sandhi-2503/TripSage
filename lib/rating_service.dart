import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
//  Data models
// ─────────────────────────────────────────────

class DestinationRating {
  final double averageRating;
  final int totalRatings;

  const DestinationRating({
    this.averageRating = 0,
    this.totalRatings = 0,
  });

  factory DestinationRating.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    return DestinationRating(
      averageRating: (d['averageRating'] ?? 0).toDouble(),
      totalRatings: (d['totalRatings'] ?? 0) as int,
    );
  }

  String get displayRating =>
      averageRating > 0 ? averageRating.toStringAsFixed(1) : '–';

  String get displayCount =>
      totalRatings > 0 ? '($totalRatings)' : 'No ratings yet';
}

class UserReview {
  final String reviewId;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime timestamp;

  const UserReview({
    required this.reviewId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.timestamp,
  });

  factory UserReview.fromDoc(QueryDocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserReview(
      reviewId: doc.id,
      userId: d['userId'] ?? '',
      userName: d['userName']?.toString().trim().isNotEmpty == true ? d['userName'] : 'Traveller',
      rating: (d['rating'] ?? 0).toDouble(),
      comment: d['comment'] ?? '',
      timestamp: d['timestamp'] is Timestamp
          ? (d['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

// ─────────────────────────────────────────────
//  Rating Service
// ─────────────────────────────────────────────

class RatingService {
  static final _db = FirebaseFirestore.instance;

  // Normalise destination name → Firestore document key
  static String _docId(String destination) =>
      destination.toLowerCase().trim().replaceAll(RegExp(r'[^a-z0-9]+'), '_');

  static DocumentReference _destRef(String destination) =>
      _db.collection('destinations').doc(_docId(destination));

  static CollectionReference _reviewsRef(String destination) =>
      _destRef(destination).collection('reviews');

  // ── Get live rating stream ──────────────────────────────
  static Stream<DestinationRating> ratingStream(String destination) {
    return _destRef(destination).snapshots().map((snap) {
      if (!snap.exists) return const DestinationRating();
      return DestinationRating.fromDoc(snap);
    });
  }

  // ── Fetch one-time rating ───────────────────────────────
  static Future<DestinationRating> getRating(String destination) async {
    try {
      final snap = await _destRef(destination).get();
      if (!snap.exists) return const DestinationRating();
      return DestinationRating.fromDoc(snap);
    } catch (_) {
      return const DestinationRating();
    }
  }

  // ── Fetch reviews ───────────────────────────────────────
  static Future<List<UserReview>> getReviews(String destination,
      {int limit = 20}) async {
    try {
      final snap = await _reviewsRef(destination)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();
      return snap.docs.map((d) => UserReview.fromDoc(d)).toList();
    } catch (_) {
      return [];
    }
  }

  // ── Check if current user already reviewed ─────────────
  static Future<UserReview?> getUserReview(String destination) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    try {
      final snap = await _reviewsRef(destination)
          .where('userId', isEqualTo: uid)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      return UserReview.fromDoc(snap.docs.first);
    } catch (_) {
      return null;
    }
  }

  // ── Submit or update rating ─────────────────────────────
  static Future<String?> submitRating({
    required String destination,
    required double rating,
    required String comment,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Please log in to rate destinations';

    try {
      final destRef = _destRef(destination);
      final reviewsRef = _reviewsRef(destination);

      // Fetch real display name from Firestore users profile
      String realName = user.displayName ?? '';
      if (realName.isEmpty || realName == 'Anonymous') {
        try {
          final userDoc = await _db.collection('users').doc(user.uid).get();
          if (userDoc.exists) {
            realName = (userDoc.data() as Map<String, dynamic>)['name'] ?? '';
          }
        } catch (_) {}
      }
      if (realName.isEmpty) realName = user.email?.split('@').first ?? 'Traveller';

      // Check if user already reviewed this destination
      final existing = await reviewsRef
          .where('userId', isEqualTo: user.uid)
          .limit(1)
          .get();

      await _db.runTransaction((txn) async {
        final destSnap = await txn.get(destRef);
        final data = destSnap.data() as Map<String, dynamic>? ?? {};

        double currentAvg = (data['averageRating'] ?? 0).toDouble();
        int currentTotal = (data['totalRatings'] ?? 0) as int;

        double newAvg;
        int newTotal;

        if (existing.docs.isNotEmpty) {
          // Update existing review — adjust average
          final oldRating =
              ((existing.docs.first.data() as Map<String, dynamic>)['rating'] ??
                      0)
                  .toDouble();
          // Recalculate: remove old, add new
          final totalSum = currentAvg * currentTotal;
          newAvg = (totalSum - oldRating + rating) / currentTotal;
          newTotal = currentTotal;

          // Update review doc
          txn.update(reviewsRef.doc(existing.docs.first.id), {
            'rating': rating,
            'comment': comment,
            'timestamp': FieldValue.serverTimestamp(),
          });
        } else {
          // New review
          newAvg = currentTotal == 0
              ? rating
              : (currentAvg * currentTotal + rating) / (currentTotal + 1);
          newTotal = currentTotal + 1;

          // Create review doc
          final newReviewRef = reviewsRef.doc();
          txn.set(newReviewRef, {
            'userId': user.uid,
            'userName': realName,
            'rating': rating,
            'comment': comment,
            'timestamp': FieldValue.serverTimestamp(),
          });
        }

        // Round to 1 decimal
        newAvg = double.parse(newAvg.toStringAsFixed(1));

        // Update destination doc
        txn.set(destRef, {
          'averageRating': newAvg,
          'totalRatings': newTotal,
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });

      return null; // success
    } catch (e) {
      debugPrint('Rating error: $e');
      return 'Failed to submit rating. Please try again.';
    }
  }
}

// ─────────────────────────────────────────────
//  Rating Widget — shows live star + count
// ─────────────────────────────────────────────

class DestinationRatingBadge extends StatelessWidget {
  final String destination;
  final double fontSize;
  final double starSize;
  final Color starColor;
  final Color textColor;

  const DestinationRatingBadge({
    super.key,
    required this.destination,
    this.fontSize = 11,
    this.starSize = 12,
    this.starColor = const Color(0xFFFBBF24),
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DestinationRating>(
      stream: RatingService.ratingStream(destination),
      builder: (context, snapshot) {
        final rating = snapshot.data ?? const DestinationRating();
        if (rating.totalRatings == 0) {
          return Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.star_outline_rounded, color: starColor.withOpacity(0.5), size: starSize),
            const SizedBox(width: 3),
            Text('Rate', style: TextStyle(color: textColor.withOpacity(0.4), fontSize: fontSize)),
          ]);
        }
        return Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.star_rounded, color: starColor, size: starSize),
          const SizedBox(width: 2),
          Text(
            rating.displayRating,
            style: TextStyle(color: textColor, fontSize: fontSize, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 2),
          Text(
            rating.displayCount,
            style: TextStyle(color: textColor.withOpacity(0.5), fontSize: fontSize - 1),
          ),
        ]);
      },
    );
  }
}

// ─────────────────────────────────────────────
//  Full Rating & Reviews Sheet
// ─────────────────────────────────────────────

class RatingSheet extends StatefulWidget {
  final String destination;
  final String destinationTitle;
  final Color accentColor;

  const RatingSheet({
    super.key,
    required this.destination,
    required this.destinationTitle,
    required this.accentColor,
  });

  static Future<void> show(BuildContext context,
      {required String destination,
      required String destinationTitle,
      required Color accentColor}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RatingSheet(
        destination: destination,
        destinationTitle: destinationTitle,
        accentColor: accentColor,
      ),
    );
  }

  @override
  State<RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<RatingSheet> {
  double _selectedRating = 0;
  final _commentCtrl = TextEditingController();
  bool _submitting = false;
  bool _showForm = false;
  UserReview? _existingReview;
  List<UserReview> _reviews = [];
  bool _loadingReviews = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final results = await Future.wait([
      RatingService.getUserReview(widget.destination),
      RatingService.getReviews(widget.destination),
    ]);
    if (!mounted) return;
    final userReview = results[0] as UserReview?;
    final reviews = results[1] as List<UserReview>;
    setState(() {
      _existingReview = userReview;
      _reviews = reviews;
      _loadingReviews = false;
      if (userReview != null) {
        _selectedRating = userReview.rating;
        _commentCtrl.text = userReview.comment;
        _showForm = true;
      }
    });
  }

  Future<void> _submit() async {
    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please select a star rating first'),
        backgroundColor: Colors.orange,
      ));
      return;
    }
    setState(() => _submitting = true);
    final error = await RatingService.submitRating(
      destination: widget.destination,
      rating: _selectedRating,
      comment: _commentCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.redAccent));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Row(children: [
          Icon(Icons.check_circle, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text('Rating submitted! Thank you.'),
        ]),
        backgroundColor: const Color(0xFF009688),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      // Reload reviews
      _loadData();
      setState(() => _showForm = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    const Color bg = Color(0xFF0B1220);
    const Color card = Color(0xFF101827);

    return Container(
      height: screenH * 0.85,
      decoration: const BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(children: [
        // Handle
        Container(
          margin: const EdgeInsets.only(top: 12),
          width: 40, height: 4,
          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: 16),

        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.destinationTitle,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              StreamBuilder<DestinationRating>(
                stream: RatingService.ratingStream(widget.destination),
                builder: (ctx, snap) {
                  final r = snap.data ?? const DestinationRating();
                  if (r.totalRatings == 0) {
                    return const Text('No ratings yet — be the first!',
                        style: TextStyle(color: Colors.white38, fontSize: 12));
                  }
                  return Row(children: [
                    ...List.generate(5, (i) => Icon(
                      i < r.averageRating.round() ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: const Color(0xFFFBBF24), size: 18,
                    )),
                    const SizedBox(width: 8),
                    Text('${r.displayRating} · ${r.totalRatings} review${r.totalRatings == 1 ? '' : 's'}',
                        style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ]);
                },
              ),
            ])),
            // Rate button
            GestureDetector(
              onTap: () => setState(() => _showForm = !_showForm),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: widget.accentColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _existingReview != null ? 'Edit Review' : '+ Rate',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ]),
        ),

        const SizedBox(height: 12),
        Divider(color: Colors.white.withOpacity(0.07), height: 1),

        // Rating form (collapsible)
        if (_showForm) ...[
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                _existingReview != null ? 'Update your rating' : 'Rate this destination',
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              // Star selector
              Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _selectedRating = (i + 1).toDouble()),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      i < _selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: const Color(0xFFFBBF24),
                      size: 38,
                    ),
                  ),
                );
              })),
              const SizedBox(height: 6),
              Center(child: Text(
                _selectedRating == 0 ? 'Tap to rate' :
                _selectedRating == 1 ? '😞 Poor' :
                _selectedRating == 2 ? '😐 Fair' :
                _selectedRating == 3 ? '🙂 Good' :
                _selectedRating == 4 ? '😊 Great' : '🤩 Excellent!',
                style: TextStyle(
                  color: _selectedRating == 0 ? Colors.white38 : const Color(0xFFFBBF24),
                  fontSize: 13, fontWeight: FontWeight.w600,
                ),
              )),
              const SizedBox(height: 14),
              // Comment box
              Container(
                decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.08))),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: TextField(
                  controller: _commentCtrl,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Share your experience — tips, what you loved, best time to visit...',
                    hintStyle: TextStyle(color: Colors.white30, fontSize: 12),
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.accentColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  elevation: 0,
                ),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(
                        _existingReview != null ? 'Update Review' : 'Submit Review',
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                      ),
              )),
            ]),
          ),
          Divider(color: Colors.white.withOpacity(0.07), height: 1),
        ],

        // Reviews list
        Expanded(child: _loadingReviews
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF009688)))
            : _reviews.isEmpty
                ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('⭐', style: TextStyle(fontSize: 40)),
                    const SizedBox(height: 12),
                    const Text('No reviews yet', style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('Be the first to review ${widget.destinationTitle}!',
                        style: const TextStyle(color: Colors.white30, fontSize: 12),
                        textAlign: TextAlign.center),
                  ]))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    itemCount: _reviews.length,
                    itemBuilder: (ctx, i) => _reviewTile(_reviews[i]),
                  )),
      ]),
    );
  }

  Widget _reviewTile(UserReview r) {
    final isOwn = r.userId == FirebaseAuth.instance.currentUser?.uid;
    // Generate consistent color from username
    final avatarColors = [
      const Color(0xFF009688), const Color(0xFF3B82F6), const Color(0xFF8B5CF6),
      const Color(0xFFF97316), const Color(0xFFEC4899), const Color(0xFF06B6D4),
    ];
    final avatarColor = r.userName.isNotEmpty
        ? avatarColors[r.userName.codeUnitAt(0) % avatarColors.length]
        : widget.accentColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF101827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOwn ? widget.accentColor.withOpacity(0.5) : Colors.white.withOpacity(0.06),
          width: isOwn ? 1.5 : 1,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Avatar with initials
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: avatarColor.withOpacity(0.2), shape: BoxShape.circle,
              border: Border.all(color: avatarColor.withOpacity(0.4))),
            child: Center(child: Text(
              r.userName.isNotEmpty ? r.userName[0].toUpperCase() : 'T',
              style: TextStyle(color: avatarColor, fontSize: 16, fontWeight: FontWeight.w800),
            )),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Row(children: [
                Flexible(child: Text(
                  r.userName.isNotEmpty ? r.userName : 'Traveller',
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                )),
                if (isOwn) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: widget.accentColor.withOpacity(0.18), borderRadius: BorderRadius.circular(20)),
                    child: Text('You', style: TextStyle(color: widget.accentColor, fontSize: 9, fontWeight: FontWeight.w700)),
                  ),
                ],
              ])),
              // Stars inline with name
              Row(children: List.generate(5, (i) => Icon(
                i < r.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                color: const Color(0xFFFBBF24), size: 13,
              ))),
            ]),
            const SizedBox(height: 2),
            Row(children: [
              Text(_timeAgo(r.timestamp), style: const TextStyle(color: Colors.white38, fontSize: 10)),
              const SizedBox(width: 6),
              Container(width: 3, height: 3, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('${r.rating.toInt()}.0 / 5.0', style: const TextStyle(color: Colors.white38, fontSize: 10)),
            ]),
          ])),
        ]),
        if (r.comment.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), borderRadius: BorderRadius.circular(8)),
            child: Text('"${r.comment}"', style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.6, fontStyle: FontStyle.italic)),
          ),
        ],
        if (isOwn) ...[
          const SizedBox(height: 10),
          Row(children: [
            GestureDetector(
              onTap: () => setState(() {
                _showForm = true;
                _selectedRating = r.rating;
                _commentCtrl.text = r.comment;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: widget.accentColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Icon(Icons.edit_outlined, color: widget.accentColor, size: 12),
                  const SizedBox(width: 4),
                  Text('Edit', style: TextStyle(color: widget.accentColor, fontSize: 11, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          ]),
        ],
      ]),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 365) return '${(diff.inDays / 365).floor()}y ago';
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}