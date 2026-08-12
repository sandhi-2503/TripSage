// ignore: avoid_web_libraries_in_flutter
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/ai_service.dart';
import 'trips_storage.dart';
import 'login_page.dart';
import 'rating_service.dart';
import 'weather_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'pages/safety/safety_center_page.dart';
// ─────────────────────────────────────────────
//  Theme Notifier — global dark/light mode
// ─────────────────────────────────────────────
class AppTheme extends ChangeNotifier {
  static final AppTheme _inst = AppTheme._();
  factory AppTheme() => _inst;
  AppTheme._();

  bool _isDark = true;
  bool get isDark => _isDark;

  static const _key = 'theme_dark';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool(_key) ?? true;
    notifyListeners();
  }

  Future<void> toggle() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, _isDark);
    notifyListeners();
  }

  // ── DARK palette ──
  static const Color dkBg        = Color(0xFF060B16);
  static const Color dkSurface   = Color(0xFF0D1929);
  static const Color dkCard      = Color(0xFF101827);
  static const Color dkBorder    = Color(0x14FFFFFF);
  static const Color dkText      = Colors.white;
  static const Color dkSubtext   = Color(0x99FFFFFF);
  static const Color dkHint      = Color(0x4DFFFFFF);

  // ── LIGHT palette ──
  static const Color ltBg        = Color(0xFFF0F4F8);
  static const Color ltSurface   = Color(0xFFFFFFFF);
  static const Color ltCard      = Color(0xFFF7FAFC);
  static const Color ltBorder    = Color(0x1A000000);
  static const Color ltText      = Color(0xFF0D1929);
  static const Color ltSubtext   = Color(0x99060B16);
  static const Color ltHint      = Color(0x66060B16);

  Color get bg        => _isDark ? dkBg      : ltBg;
  Color get surface   => _isDark ? dkSurface : ltSurface;
  Color get card      => _isDark ? dkCard    : ltCard;
  Color get border    => _isDark ? dkBorder  : ltBorder;
  Color get text      => _isDark ? dkText    : ltText;
  Color get subtext   => _isDark ? dkSubtext : ltSubtext;
  Color get hint      => _isDark ? dkHint    : ltHint;
  Color get iconBg    => _isDark ? const Color(0xFF0D1929) : const Color(0xFFE8EFF6);

  ThemeData get themeData => _isDark ? _darkTheme : _lightTheme;

  static final _darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: dkBg,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.dark(primary: Color(0xFF009688), secondary: Color(0xFF009688)),
    dialogBackgroundColor: dkCard,
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: dkBg),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: dkSurface),
  );

  static final _lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: ltBg,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.light(primary: Color(0xFF009688), secondary: Color(0xFF009688)),
    dialogBackgroundColor: ltSurface,
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: ltSurface),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: ltCard),
  );
}

// ─────────────────────────────────────────────
//  Trip model
// ─────────────────────────────────────────────
class TripItem {
  final String title, location, category, imageUrl, price, duration, season, seasonIcon, summary, bestFor;
  final Color accentColor;
  final List<String> highlights, keywords;

  const TripItem({
    required this.title, required this.location, required this.category,
    required this.imageUrl, required this.price, required this.duration,
    required this.season, required this.seasonIcon, required this.accentColor,
    required this.highlights, required this.summary, required this.bestFor,
    this.keywords = const [],
  });
}

// ─────────────────────────────────────────────
//  All destinations — unique, real images
// ─────────────────────────────────────────────
const List<TripItem> _allTrips = [
  // POPULAR
  TripItem(title: "Goa Beaches", location: "Goa, India", category: "Popular",
    imageUrl: "https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?w=800&q=80",
    price: "₹12,000", duration: "3–5 days", season: "Nov–Mar", seasonIcon: "☀️",
    accentColor: Color(0xFF0EA5E9),
    highlights: ["Baga Beach", "Dudhsagar Falls", "Spice Plantation", "Old Goa Church", "Night Markets"],
    summary: "Goa is India's premier beach destination — golden sands, Portuguese heritage, and electric nightlife across 100km of coastline.", bestFor: "Beach lovers, couples, backpackers",
    keywords: ["beach", "sea", "party", "nightlife", "coast", "goa", "sand", "water"]),

  TripItem(title: "Jaipur Pink City", location: "Rajasthan, India", category: "Popular",
    imageUrl: "https://images.unsplash.com/photo-1477587458883-47145ed31805?w=800&q=80",
    price: "₹9,500", duration: "4–6 days", season: "Oct–Feb", seasonIcon: "🌤️",
    accentColor: Color(0xFFF97316),
    highlights: ["Amber Fort", "Hawa Mahal", "City Palace", "Jantar Mantar", "Nahargarh Fort"],
    summary: "The Pink City is a living museum of Rajput grandeur with intricate palaces and vibrant bazaars.", bestFor: "History buffs, photographers, families",
    keywords: ["fort", "palace", "heritage", "rajasthan", "history", "desert", "culture"]),

  TripItem(title: "Kerala Backwaters", location: "Kerala, India", category: "Popular",
    imageUrl: "https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=800&q=80",
    price: "₹14,000", duration: "5–7 days", season: "Sep–Mar", seasonIcon: "🌿",
    accentColor: Color(0xFF22C55E),
    highlights: ["Alleppey Houseboat", "Munnar Tea", "Kovalam Beach", "Periyar Wildlife", "Ayurvedic Spas"],
    summary: "Kerala is God's Own Country — lush backwaters, houseboat stays, misty tea gardens and Ayurveda.", bestFor: "Honeymooners, nature lovers, wellness seekers",
    keywords: ["backwater", "houseboat", "green", "tea", "nature", "river", "boat", "tropical"]),

  TripItem(title: "Varanasi Ghats", location: "Uttar Pradesh, India", category: "Popular",
    imageUrl: "https://images.unsplash.com/photo-1561361513-2d000a50f36d?w=800&q=80",
    price: "₹8,000", duration: "3–4 days", season: "Oct–Mar", seasonIcon: "🕯️",
    accentColor: Color(0xFF6366F1),
    highlights: ["Ganga Aarti", "Sarnath", "Dawn Boat Ride", "Kashi Vishwanath", "Manikarnika Ghat"],
    summary: "One of the world's oldest living cities — the Ganga Aarti creates a once-in-a-lifetime spiritual experience.", bestFor: "Spiritual seekers, photographers, solo travellers",
    keywords: ["spiritual", "ganga", "temple", "holy", "river", "ghat", "hindu", "sacred"]),

  TripItem(title: "Leh–Ladakh", location: "Ladakh, India", category: "Popular",
    imageUrl: "https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?w=800&q=80",
    price: "₹18,500", duration: "7–10 days", season: "May–Sep", seasonIcon: "⛰️",
    accentColor: Color(0xFFEAB308),
    highlights: ["Pangong Lake", "Khardung La Pass", "Nubra Valley", "Magnetic Hill", "Monasteries"],
    summary: "Cold desert at 3,500m altitude — turquoise lakes, ancient monasteries and legendary star-filled skies.", bestFor: "Bikers, adventure seekers, photographers",
    keywords: ["mountain", "high altitude", "bike", "desert", "cold", "monastery", "himalaya", "lake"]),

  // BEACH
  TripItem(title: "Andaman Islands", location: "Andaman & Nicobar", category: "Beach",
    imageUrl: "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80",
    price: "₹22,000", duration: "6–8 days", season: "Nov–May", seasonIcon: "🏖️",
    accentColor: Color(0xFF06B6D4),
    highlights: ["Radhanagar Beach", "Scuba Diving", "Cellular Jail", "Havelock Island", "Bioluminescent Beach"],
    summary: "Crystal-clear turquoise waters, pristine coral reefs and Asia's most beautiful beaches.", bestFor: "Divers, beach lovers, honeymooners",
    keywords: ["island", "beach", "diving", "scuba", "coral", "sea", "snorkelling", "coast"]),

  TripItem(title: "Lakshadweep", location: "Lakshadweep, India", category: "Beach",
    imageUrl: "https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800&q=80",
    price: "₹28,000", duration: "5–7 days", season: "Oct–May", seasonIcon: "🌊",
    accentColor: Color(0xFF0891B2),
    highlights: ["Agatti Island", "Snorkelling", "Coral Reefs", "Lagoon Kayaking", "Glass-bottom Boat"],
    summary: "India's only coral island territory — an unspoiled paradise with some of the clearest water in the world.", bestFor: "Snorkellers, eco-travellers, couples",
    keywords: ["coral", "island", "snorkel", "lagoon", "beach", "sea", "kayak", "clear water"]),

  TripItem(title: "Kovalam Beach", location: "Kerala, India", category: "Beach",
    imageUrl: "https://images.unsplash.com/photo-1519046904884-53103b34b206?w=800&q=80",
    price: "₹10,000", duration: "3–5 days", season: "Sep–Mar", seasonIcon: "☀️",
    accentColor: Color(0xFF10B981),
    highlights: ["Lighthouse Beach", "Ayurvedic Spa", "Seafood Shacks", "Sunset Views", "Vizhinjam"],
    summary: "Kerala's iconic beach resort with lighthouse-guarded bays, world-class Ayurveda, and fresh seafood grills.", bestFor: "Relaxation, couples, wellness",
    keywords: ["beach", "lighthouse", "spa", "ayurveda", "seafood", "sunset", "kerala"]),

  TripItem(title: "Gokarna", location: "Karnataka, India", category: "Beach",
    imageUrl: "https://images.unsplash.com/photo-1473116763249-2faaef81ccda?w=800&q=80",
    price: "₹7,500", duration: "3–4 days", season: "Oct–Mar", seasonIcon: "🌅",
    accentColor: Color(0xFFF59E0B),
    highlights: ["Om Beach", "Kudle Beach", "Half Moon Beach", "Mahabaleshwar Temple", "Cliff Trek"],
    summary: "Goa's quieter cousin — Om Beach's crescent coves, cliff treks between beaches, and a sacred Shiva temple.", bestFor: "Backpackers, yogis, budget travellers",
    keywords: ["beach", "budget", "backpacker", "yoga", "temple", "trek", "cliff", "quiet"]),

  TripItem(title: "Puri Beach", location: "Odisha, India", category: "Beach",
    imageUrl: "https://images.unsplash.com/photo-1605649461784-eec35e5a4a9e?w=800&q=80",
    price: "₹7,000", duration: "3–4 days", season: "Oct–Feb", seasonIcon: "🌊",
    accentColor: Color(0xFF0EA5E9),
    highlights: ["Puri Beach", "Jagannath Temple", "Chilika Lake", "Sea Turtles", "Sand Art Festival"],
    summary: "One of India's most sacred beaches — home to the famous Jagannath Temple and the vast Chilika bird lagoon.", bestFor: "Spiritual seekers, beach lovers, families",
    keywords: ["beach", "temple", "spiritual", "lake", "turtle", "odisha", "sacred"]),

  // HILLS
  TripItem(title: "Ooty Nilgiris", location: "Tamil Nadu, India", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=800&q=80",
    price: "₹8,500", duration: "3–5 days", season: "Apr–Jun", seasonIcon: "🌄",
    accentColor: Color(0xFF16A34A),
    highlights: ["Nilgiri Mountain Railway", "Botanical Garden", "Doddabetta Peak", "Tea Estates", "Pykara Falls"],
    summary: "The Queen of Hill Stations — lush Nilgiri hills, colonial charm, UNESCO toy train rides and misty tea estates.", bestFor: "Families, couples, nature lovers",
    keywords: ["hills", "hill station", "tea", "mountain", "mist", "toy train", "nilgiri", "ooty", "nature", "green"]),

  TripItem(title: "Shimla", location: "Himachal Pradesh, India", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1569949381669-ecf31ae8e613?w=800&q=80",
    price: "₹9,000", duration: "4–5 days", season: "Mar–Jun", seasonIcon: "❄️",
    accentColor: Color(0xFF8B5CF6),
    highlights: ["The Ridge", "Mall Road", "Jakhu Temple", "Kufri", "Toy Train"],
    summary: "Former summer capital of British India — colonial architecture, snow-capped peaks and apple orchards.", bestFor: "Families, couples, colonial history fans",
    keywords: ["hills", "snow", "cold", "colonial", "mountain", "shimla", "himachal", "apple"]),

  TripItem(title: "Darjeeling", location: "West Bengal, India", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1544735716-392fe2489ffa?w=800&q=80",
    price: "₹10,000", duration: "4–5 days", season: "Mar–May", seasonIcon: "☁️",
    accentColor: Color(0xFF059669),
    highlights: ["Tiger Hill Sunrise", "Darjeeling Himalayan Railway", "Tea Gardens", "Peace Pagoda", "Batasia Loop"],
    summary: "Famous for its sunrise over Kanchenjunga, the UNESCO Himalayan Railway, and the world's finest Darjeeling tea.", bestFor: "Nature lovers, photographers, tea enthusiasts",
    keywords: ["hills", "tea", "mountain", "sunrise", "himalaya", "toy train", "darjeeling", "mist", "cold"]),

  TripItem(title: "Kodaikanal", location: "Tamil Nadu, India", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1590736969955-71cc94901144?w=800&q=80",
    price: "₹8,000", duration: "3–4 days", season: "Apr–Jun", seasonIcon: "🌧️",
    accentColor: Color(0xFF14B8A6),
    highlights: ["Kodai Lake", "Coaker's Walk", "Berijam Lake", "Pine Forest", "Bear Shola Falls"],
    summary: "The Princess of Hill Stations — a serene star-shaped lake, pine forests, silver cascades and mist-covered valleys.", bestFor: "Couples, honeymooners, nature lovers",
    keywords: ["hills", "lake", "mist", "pine", "forest", "falls", "waterfall", "tamilnadu"]),

  TripItem(title: "Coorg Coffee Hills", location: "Karnataka, India", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1596895111956-bf1cf0599ce5?w=800&q=80",
    price: "₹9,000", duration: "3–4 days", season: "Oct–Mar", seasonIcon: "☕",
    accentColor: Color(0xFF059669),
    highlights: ["Coffee Estates", "Abbey Falls", "Namdroling Monastery", "Elephant Camp", "Trekking"],
    summary: "Karnataka's Scotland — misty coffee and spice plantations with Tibetan monasteries, elephant camps and lush forests.", bestFor: "Trekkers, nature lovers, coffee lovers",
    keywords: ["hills", "coffee", "mist", "forest", "plantation", "trek", "elephant", "monastery"]),

  TripItem(title: "Munnar Hills", location: "Kerala, India", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1591017403286-fd8493524e1e?w=800&q=80",
    price: "₹10,000", duration: "4–5 days", season: "Sep–Mar", seasonIcon: "🌿",
    accentColor: Color(0xFF16A34A),
    highlights: ["Tea Plantations", "Eravikulam NP", "Top Station", "Mattupetty Dam", "Neelakurinji Blooms"],
    summary: "A highland paradise at 1,600m — endless rolling hills blanketed in emerald tea gardens and cool mountain air.", bestFor: "Nature lovers, couples, trekkers",
    keywords: ["hills", "tea", "mountain", "mist", "plantation", "kerala", "munnar", "green", "nature"]),

  TripItem(title: "Mussoorie", location: "Uttarakhand, India", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1494548162494-384bba4ab999?w=800&q=80",
    price: "₹9,500", duration: "3–4 days", season: "Mar–Jun", seasonIcon: "⛰️",
    accentColor: Color(0xFF3B82F6),
    highlights: ["Kempty Falls", "Gun Hill", "Mall Road", "Camel's Back Road", "Landour"],
    summary: "The Queen of Hills — charming colonial hill station with waterfalls, cable car rides and Dehradun valley views.", bestFor: "Families, couples, weekend trips",
    keywords: ["hills", "waterfall", "mountain", "colonial", "uttarakhand", "mist", "viewpoint"]),

  TripItem(title: "Nainital", location: "Uttarakhand, India", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1551632811-561732d1e306?w=800&q=80",
    price: "₹8,500", duration: "3–4 days", season: "Mar–Jun", seasonIcon: "🏔️",
    accentColor: Color(0xFF6366F1),
    highlights: ["Naini Lake", "Tiffin Top", "Snow View", "Nainital Zoo", "Bhimtal Lake"],
    summary: "Built around a crescent-shaped Himalayan lake — boating, cable car to Snow View and birding at high altitude.", bestFor: "Families, couples, birdwatchers",
    keywords: ["hills", "lake", "mountain", "boating", "nainital", "uttarakhand", "snow", "cold"]),

  TripItem(title: "Manali", location: "Himachal Pradesh", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1626015365107-39b8dc78b1cd?w=800&q=80",
    price: "₹11,000", duration: "5–7 days", season: "Mar–Jun", seasonIcon: "🏔️",
    accentColor: Color(0xFF14B8A6),
    highlights: ["Rohtang Pass", "Solang Valley", "Old Manali", "Hadimba Temple", "Paragliding"],
    summary: "Classic Himalayan getaway — snow-capped peaks, hippie old town, paragliding, and alpine adventure sports.", bestFor: "Couples, families, adventure seekers",
    keywords: ["hills", "mountain", "snow", "himalaya", "paragliding", "adventure", "manali", "pass"]),

  TripItem(title: "Spiti Valley", location: "Himachal Pradesh", category: "Hills",
    imageUrl: "https://images.unsplash.com/photo-1585409677983-0f6c41ca9c3b?w=800&q=80",
    price: "₹15,000", duration: "8–12 days", season: "Jun–Oct", seasonIcon: "❄️",
    accentColor: Color(0xFF8B5CF6),
    highlights: ["Key Monastery", "Chandratal Lake", "Star Gazing", "Kaza Village", "Pin Valley NP"],
    summary: "Cold desert mountain valley — lunar landscapes, 1000-year-old monasteries and Asia's darkest night skies.", bestFor: "Off-beat travellers, photographers, bikers",
    keywords: ["hills", "mountain", "desert", "monastery", "stars", "remote", "himalaya", "high altitude"]),

  // WATERFALL
  TripItem(title: "Dudhsagar Falls", location: "Goa/Karnataka Border", category: "Waterfall",
    imageUrl: "https://images.unsplash.com/photo-1467890947394-8171244e5410?w=800&q=80",
    price: "₹5,000", duration: "1–2 days", season: "Jun–Jan", seasonIcon: "💧",
    accentColor: Color(0xFF0EA5E9),
    highlights: ["Milk Sea Waterfall", "Jeep Safari", "Swimming Pool", "Railway Bridge", "Forest Trek"],
    summary: "One of India's tallest waterfalls at 310m — looks like rivers of milk cascading down a forested cliff face.", bestFor: "Day trippers, photographers, nature lovers",
    keywords: ["waterfall", "falls", "water", "jungle", "trek", "goa", "tall", "milk"]),

  TripItem(title: "Athirappilly Falls", location: "Kerala, India", category: "Waterfall",
    imageUrl: "https://images.unsplash.com/photo-1433086966358-54859d0ed716?w=800&q=80",
    price: "₹6,000", duration: "2–3 days", season: "Jun–Jan", seasonIcon: "🌊",
    accentColor: Color(0xFF22C55E),
    highlights: ["Athirappilly Falls", "Vazhachal Falls", "Chalakudy River", "Forest Walk", "Elephant Spotting"],
    summary: "Kerala's Niagara — the largest waterfall in the state, surrounded by dense Sholayar rainforest and rare wildlife.", bestFor: "Nature lovers, wildlife enthusiasts, families",
    keywords: ["waterfall", "falls", "kerala", "jungle", "forest", "wildlife", "river", "elephant"]),

  TripItem(title: "Jog Falls", location: "Karnataka, India", category: "Waterfall",
    imageUrl: "https://images.unsplash.com/photo-1501854140801-50d01698950b?w=800&q=80",
    price: "₹5,500", duration: "1–2 days", season: "Jul–Dec", seasonIcon: "💧",
    accentColor: Color(0xFF3B82F6),
    highlights: ["Raja Falls", "Rani Falls", "Rover Falls", "Rocket Falls", "Shivamogga Town"],
    summary: "India's second-highest waterfall — four distinct falls (Raja, Rani, Rover, Rocket) plunging 253m into a deep gorge.", bestFor: "Day trippers, photographers, monsoon travellers",
    keywords: ["waterfall", "falls", "karnataka", "gorge", "monsoon", "nature", "tall"]),

  TripItem(title: "Kempty Falls", location: "Mussoorie, Uttarakhand", category: "Waterfall",
    imageUrl: "https://images.unsplash.com/photo-1455218873509-8097305ee378?w=800&q=80",
    price: "₹4,000", duration: "1 day", season: "Jun–Sep", seasonIcon: "🌧️",
    accentColor: Color(0xFF14B8A6),
    highlights: ["Kempty Falls", "Swimming", "Cable Car", "Hill Views", "Local Market"],
    summary: "Spectacular multi-level waterfall near Mussoorie where the British held 'camp tea' parties in colonial times.", bestFor: "Families, day trippers, hill visitors",
    keywords: ["waterfall", "falls", "mussoorie", "hills", "swimming", "monsoon", "uttarakhand"]),

  TripItem(title: "Valley of Flowers", location: "Uttarakhand, India", category: "Waterfall",
    imageUrl: "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?w=800&q=80",
    price: "₹11,000", duration: "5–6 days", season: "Jul–Sep", seasonIcon: "🌸",
    accentColor: Color(0xFFDB2777),
    highlights: ["Alpine Flowers", "Hemkund Sahib", "Pushpawati River", "Snow Peaks", "Rare Wildlife"],
    summary: "UNESCO World Heritage Site — 500+ alpine species carpet this glacial valley against snow-capped Himalayan peaks.", bestFor: "Trekkers, botanists, nature photographers",
    keywords: ["waterfall", "river", "flowers", "himalaya", "trek", "uttarakhand", "alpine", "valley"]),

  // ADVENTURE
  TripItem(title: "Rishikesh", location: "Uttarakhand, India", category: "Adventure",
    imageUrl: "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&q=80",
    price: "₹6,000", duration: "3–5 days", season: "Feb–May", seasonIcon: "🌊",
    accentColor: Color(0xFF3B82F6),
    highlights: ["White Water Rafting", "Bungee Jump", "Camping", "Beatles Ashram", "Yoga"],
    summary: "Yoga capital meets adrenaline hub — Grade 4 rapids, India's highest bungee at 83m, cliff jumping and spiritual evenings.", bestFor: "Adventure seekers, yoga lovers, backpackers",
    keywords: ["adventure", "rafting", "bungee", "yoga", "camping", "river", "rishikesh", "extreme"]),

  TripItem(title: "Auli Ski Resort", location: "Uttarakhand, India", category: "Adventure",
    imageUrl: "https://images.unsplash.com/photo-1548777123-e216912df7d8?w=800&q=80",
    price: "₹12,000", duration: "3–4 days", season: "Jan–Mar", seasonIcon: "⛷️",
    accentColor: Color(0xFF0EA5E9),
    highlights: ["Skiing Slopes", "Gondola Ride", "Nanda Devi View", "Auli Artificial Lake", "Trekking"],
    summary: "India's premier ski resort at 2,500m — Himalayan slopes, cable cars and panoramic views of Nanda Devi peak.", bestFor: "Skiers, snowboarders, winter sports fans",
    keywords: ["ski", "skiing", "snow", "winter sports", "adventure", "mountain", "auli", "himalaya"]),

  TripItem(title: "Chopta & Tungnath", location: "Uttarakhand, India", category: "Adventure",
    imageUrl: "https://images.unsplash.com/photo-1461301214746-1e109215d6d3?w=800&q=80",
    price: "₹7,500", duration: "4–5 days", season: "Apr–Jun", seasonIcon: "🌸",
    accentColor: Color(0xFF6366F1),
    highlights: ["Chandrashila Trek", "Tungnath Temple", "Bugyal Meadows", "Deoriatal Lake", "Rhododendron Forests"],
    summary: "Mini Switzerland of India — the trek to Chandrashila peak passes the world's highest Shiva temple at 3,680m.", bestFor: "Trekkers, nature lovers, spiritual seekers",
    keywords: ["trek", "trekking", "adventure", "mountain", "temple", "meadow", "himalaya", "uttarakhand"]),

  // HERITAGE
  TripItem(title: "Agra & Taj Mahal", location: "Uttar Pradesh, India", category: "Heritage",
    imageUrl: "https://images.unsplash.com/photo-1564507592333-c60657eea523?w=800&q=80",
    price: "₹7,000", duration: "2–3 days", season: "Oct–Mar", seasonIcon: "🏛️",
    accentColor: Color(0xFFEC4899),
    highlights: ["Taj Mahal", "Agra Fort", "Fatehpur Sikri", "Itmad-ud-Daulah", "Mehtab Bagh"],
    summary: "The world's greatest monument to love — the Taj Mahal changes colour through the day in breathtaking Mughal grandeur.", bestFor: "History lovers, couples, first-time India visitors",
    keywords: ["heritage", "fort", "palace", "mughal", "monument", "taj", "agra", "history", "unesco"]),

  TripItem(title: "Hampi Ruins", location: "Karnataka, India", category: "Heritage",
    imageUrl: "https://images.unsplash.com/photo-1582510003544-4d00b7f74220?w=800&q=80",
    price: "₹8,500", duration: "3–4 days", season: "Nov–Feb", seasonIcon: "🌤️",
    accentColor: Color(0xFFD97706),
    highlights: ["Virupaksha Temple", "Stone Chariot", "Vittala Temple", "Coracle Ride", "Hippy Island"],
    summary: "Surreal UNESCO World Heritage Site — ruins of the magnificent Vijayanagara Empire across boulder-strewn landscapes.", bestFor: "History buffs, backpackers, photographers",
    keywords: ["heritage", "ruins", "temple", "history", "unesco", "hampi", "karnataka", "ancient"]),

  TripItem(title: "Mysore Palace", location: "Karnataka, India", category: "Heritage",
    imageUrl: "https://images.unsplash.com/photo-1600093463592-8e36ae95ef56?w=800&q=80",
    price: "₹6,500", duration: "2–3 days", season: "Oct–Feb", seasonIcon: "🏯",
    accentColor: Color(0xFF7C3AED),
    highlights: ["Mysore Palace", "Chamundi Hills", "Brindavan Gardens", "Devaraja Market", "Silk Showrooms"],
    summary: "City of Palaces — Mysore Palace illuminated by 97,000 bulbs on Sunday evenings is one of India's greatest spectacles.", bestFor: "Culture lovers, families, history buffs",
    keywords: ["palace", "heritage", "history", "temple", "silk", "mysore", "karnataka", "royal"]),

  TripItem(title: "Ajanta & Ellora Caves", location: "Maharashtra, India", category: "Heritage",
    imageUrl: "https://images.unsplash.com/photo-1570168007204-dfb528c6958f?w=800&q=80",
    price: "₹8,000", duration: "2–3 days", season: "Oct–Mar", seasonIcon: "🏛️",
    accentColor: Color(0xFFEC4899),
    highlights: ["Ajanta Buddhist Caves", "Ellora Rock Temples", "Kailasa Temple", "Cave Paintings", "Aurangabad"],
    summary: "Two UNESCO World Heritage Sites — rock-cut Buddhist monasteries with 2000-year-old murals and the Kailasa Temple.", bestFor: "History buffs, art lovers, archaeologists",
    keywords: ["cave", "heritage", "history", "unesco", "buddhist", "temple", "ancient", "rock cut", "painting"]),

  // NATURE
  TripItem(title: "Kaziranga NP", location: "Assam, India", category: "Nature",
    imageUrl: "https://images.unsplash.com/photo-1564591126765-6f27d61ee76b?w=800&q=80",
    price: "₹12,000", duration: "3–4 days", season: "Nov–Apr", seasonIcon: "🦏",
    accentColor: Color(0xFF65A30D),
    highlights: ["One-horned Rhino", "Elephant Safari", "Bird Watching", "Tiger Spotting", "Jeep Safari"],
    summary: "UNESCO World Heritage Site — two-thirds of the world's one-horned rhinos live here in Brahmaputra floodplains.", bestFor: "Wildlife enthusiasts, photographers, families",
    keywords: ["wildlife", "safari", "rhino", "elephant", "tiger", "nature", "assam", "jungle", "bird"]),

  TripItem(title: "Sundarbans", location: "West Bengal, India", category: "Nature",
    imageUrl: "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800&q=80",
    price: "₹9,500", duration: "3–4 days", season: "Sep–Mar", seasonIcon: "🐯",
    accentColor: Color(0xFF0D9488),
    highlights: ["Royal Bengal Tiger", "Mangrove Forest", "Boat Safari", "Watchtower", "Estuarine Crocodile"],
    summary: "World's largest mangrove forest — Royal Bengal Tigers that swim between islands in tidal waterways.", bestFor: "Wildlife lovers, adventure seekers, eco-travellers",
    keywords: ["wildlife", "tiger", "mangrove", "forest", "boat", "nature", "bengal", "crocodile", "safari"]),

  TripItem(title: "Jim Corbett NP", location: "Uttarakhand, India", category: "Nature",
    imageUrl: "https://images.unsplash.com/photo-1474511320723-9a56873867b5?w=800&q=80",
    price: "₹11,000", duration: "3–4 days", season: "Nov–Jun", seasonIcon: "🐅",
    accentColor: Color(0xFF65A30D),
    highlights: ["Tiger Safari", "Elephant Ride", "Ramganga River", "Bird Watching", "Dhikuli Zone"],
    summary: "India's oldest national park — Bengal tigers, 600+ bird species and the Ramganga river ecosystem.", bestFor: "Wildlife enthusiasts, photographers, trekkers",
    keywords: ["wildlife", "tiger", "safari", "jungle", "forest", "elephant", "corbett", "nature", "bird"]),

  TripItem(title: "Ranthambore NP", location: "Rajasthan, India", category: "Nature",
    imageUrl: "https://images.unsplash.com/photo-1527240368419-a909acbf1960?w=800&q=80",
    price: "₹13,000", duration: "3–4 days", season: "Oct–Jun", seasonIcon: "🐯",
    accentColor: Color(0xFFD97706),
    highlights: ["Tiger Safari", "Ranthambore Fort", "Padam Lake", "Bird Watching", "Jeep Safari"],
    summary: "India's most famous tiger reserve — tigers often spotted near the 10th-century Ranthambore Fort ruins.", bestFor: "Wildlife enthusiasts, photographers",
    keywords: ["wildlife", "tiger", "safari", "jungle", "rajasthan", "fort", "nature", "bird"]),

  // CITY
  TripItem(title: "Mumbai", location: "Maharashtra, India", category: "City",
    imageUrl: "https://images.unsplash.com/photo-1566552881560-0be862a7c445?w=800&q=80",
    price: "₹8,000", duration: "3–5 days", season: "Nov–Feb", seasonIcon: "🌆",
    accentColor: Color(0xFFF43F5E),
    highlights: ["Gateway of India", "Marine Drive", "Dharavi", "Bollywood Tour", "Street Food Trail"],
    summary: "India's maximum city — ambition, creativity and chaos. Gateway of India to Bollywood studios to Dharavi.", bestFor: "First-timers, foodies, culture seekers",
    keywords: ["city", "metro", "bollywood", "food", "nightlife", "sea", "gateway", "mumbai", "shopping"]),

  TripItem(title: "Delhi", location: "Delhi, India", category: "City",
    imageUrl: "https://images.unsplash.com/photo-1587474260584-136574528ed5?w=800&q=80",
    price: "₹7,500", duration: "4–5 days", season: "Oct–Mar", seasonIcon: "🏙️",
    accentColor: Color(0xFF6366F1),
    highlights: ["Red Fort", "Qutub Minar", "Chandni Chowk", "Humayun's Tomb", "India Gate"],
    summary: "Capital of empires — 3,000 years of history with Mughal grandeur and colonial-era streets coexisting.", bestFor: "History lovers, foodies, culture seekers",
    keywords: ["city", "history", "metro", "heritage", "food", "mughal", "delhi", "fort", "shopping"]),

  TripItem(title: "Bangalore", location: "Karnataka, India", category: "City",
    imageUrl: "https://images.unsplash.com/photo-1596176530529-78163a4f7af2?w=800&q=80",
    price: "₹6,000", duration: "3–4 days", season: "Sep–Feb", seasonIcon: "🌦️",
    accentColor: Color(0xFF8B5CF6),
    highlights: ["Lalbagh Garden", "Cubbon Park", "Craft Beer Scene", "UB City", "ISKCON Temple"],
    summary: "Silicon Valley of India — cosmopolitan city with India's best craft beer scene and temperate weather year-round.", bestFor: "Young travellers, tech enthusiasts, foodies",
    keywords: ["city", "tech", "beer", "food", "garden", "bangalore", "modern", "shopping", "nightlife"]),

  TripItem(title: "Hyderabad", location: "Telangana, India", category: "City",
    imageUrl: "https://images.unsplash.com/photo-1574322560259-e11a7b4d6e6a?w=800&q=80",
    price: "₹7,000", duration: "3–4 days", season: "Oct–Feb", seasonIcon: "🌆",
    accentColor: Color(0xFFF97316),
    highlights: ["Charminar", "Golconda Fort", "Biryani Trail", "Ramoji Film City", "Hussain Sagar"],
    summary: "City of Nizams — Charminar, Golconda Fort, and the world-famous Hyderabadi biryani.", bestFor: "Foodies, history lovers, film fans",
    keywords: ["city", "biryani", "food", "history", "nizam", "fort", "hyderabad", "heritage"]),

  // SPIRITUAL
  TripItem(title: "Golden Temple", location: "Amritsar, Punjab", category: "Spiritual",
    imageUrl: "https://images.unsplash.com/photo-1609947017136-9daf32a5a7c4?w=800&q=80",
    price: "₹6,000", duration: "2–3 days", season: "Oct–Mar", seasonIcon: "✨",
    accentColor: Color(0xFFEAB308),
    highlights: ["Golden Temple", "Langar (Free Kitchen)", "Wagah Border", "Jallianwala Bagh", "Amritsari Kulcha"],
    summary: "The holiest shrine of Sikhism — the Golden Temple gleaming in the sacred pool is one of India's most moving sights.", bestFor: "Spiritual seekers, first-time India visitors",
    keywords: ["spiritual", "temple", "sikh", "holy", "sacred", "amritsar", "punjab", "golden", "religion"]),

  TripItem(title: "Tirupati Temple", location: "Andhra Pradesh, India", category: "Spiritual",
    imageUrl: "https://images.unsplash.com/photo-1576487236230-eaa4afe68192?w=800&q=80",
    price: "₹5,000", duration: "2–3 days", season: "Sep–Feb", seasonIcon: "🙏",
    accentColor: Color(0xFF6366F1),
    highlights: ["Venkateswara Temple", "Laddu Prasadam", "Tirumala Hills", "Kapila Theertham", "Chandragiri Fort"],
    summary: "World's richest and most visited temple — Sri Venkateswara atop Tirumala receives 50,000+ devotees daily.", bestFor: "Hindu pilgrims, spiritual seekers",
    keywords: ["spiritual", "temple", "pilgrimage", "hindu", "holy", "tirupati", "andhra", "sacred"]),

  TripItem(title: "Rishikesh & Haridwar", location: "Uttarakhand, India", category: "Spiritual",
    imageUrl: "https://images.unsplash.com/photo-1561361513-2d000a50f36d?w=800&q=80",
    price: "₹5,500", duration: "2–3 days", season: "Oct–Apr", seasonIcon: "🕉️",
    accentColor: Color(0xFF059669),
    highlights: ["Ganga Aarti Haridwar", "Yoga Ashrams", "Beatles Ashram", "Har Ki Pauri", "Triveni Ghat"],
    summary: "Twin spiritual capitals — Haridwar's Ganga Aarti is India's most spectacular and Rishikesh is the world's yoga capital.", bestFor: "Spiritual seekers, yoga practitioners, pilgrims",
    keywords: ["spiritual", "yoga", "ganga", "temple", "ashram", "holy", "rishikesh", "haridwar", "pilgrimage"]),

  // OFFBEAT
  TripItem(title: "Majuli Island", location: "Assam, India", category: "Offbeat",
    imageUrl: "https://images.unsplash.com/photo-1547036967-23d11aacaee0?w=800&q=80",
    price: "₹7,000", duration: "3–4 days", season: "Oct–Mar", seasonIcon: "🏝️",
    accentColor: Color(0xFF059669),
    highlights: ["World's Largest River Island", "Satras (Monasteries)", "Mask Making", "Migratory Birds", "Boat Ride"],
    summary: "World's largest river island — a Vaishnavite cultural heartland of Assam with unique satras, tribal crafts and migratory birds.", bestFor: "Off-beat travellers, culture seekers, birders",
    keywords: ["island", "offbeat", "river", "culture", "bird", "assam", "tribal", "remote", "monastery"]),

  TripItem(title: "Tawang", location: "Arunachal Pradesh, India", category: "Offbeat",
    imageUrl: "https://images.unsplash.com/photo-1571401835393-8c5f35328320?w=800&q=80",
    price: "₹14,000", duration: "5–7 days", season: "Mar–Oct", seasonIcon: "🏔️",
    accentColor: Color(0xFF8B5CF6),
    highlights: ["Tawang Monastery", "Sela Pass", "Madhuri Lake", "War Memorial", "Tibetan Culture"],
    summary: "Northeast India's crown jewel — India's largest monastery, dramatic Sela Pass at 13,700ft and pristine Madhuri Lake.", bestFor: "Off-beat travellers, trekkers, Buddhist pilgrims",
    keywords: ["offbeat", "northeast", "monastery", "mountain", "buddhist", "arunachal", "remote", "lake", "tibet"]),

  TripItem(title: "Mawlynnong Village", location: "Meghalaya, India", category: "Offbeat",
    imageUrl: "https://images.unsplash.com/photo-1516026672322-bc52d61a55d5?w=800&q=80",
    price: "₹8,000", duration: "3–4 days", season: "Sep–Apr", seasonIcon: "🌿",
    accentColor: Color(0xFF16A34A),
    highlights: ["Cleanest Village Asia", "Living Root Bridges", "Sky Walk", "Waterfall", "Cherrapunji Nearby"],
    summary: "Asia's cleanest village near Cherrapunji — famous for its living root bridges, sky walk over forests, and immaculate streets.", bestFor: "Eco-travellers, photographers, off-beat explorers",
    keywords: ["offbeat", "northeast", "village", "meghalaya", "root bridge", "waterfall", "clean", "nature"]),
];

const List<Map<String, dynamic>> _categoryMeta = [
  {"name": "Popular", "emoji": "🔥", "desc": "Trending destinations"},
  {"name": "Beach", "emoji": "🏖️", "desc": "Sun, sand & sea"},
  {"name": "Hills", "emoji": "⛰️", "desc": "Misty mountain escapes"},
  {"name": "Waterfall", "emoji": "💧", "desc": "Spectacular cascades"},
  {"name": "Adventure", "emoji": "🧗", "desc": "Thrills & adrenaline"},
  {"name": "Heritage", "emoji": "🏛️", "desc": "History & culture"},
  {"name": "Nature", "emoji": "🌿", "desc": "Wildlife & forests"},
  {"name": "City", "emoji": "🌆", "desc": "Vibrant urban life"},
  {"name": "Spiritual", "emoji": "🙏", "desc": "Temples & pilgrimage"},
  {"name": "Offbeat", "emoji": "🗺️", "desc": "Hidden gems"},
];

class _ChatMessage {
  final String text;
  final bool isUser, isLoading;
  _ChatMessage({required this.text, required this.isUser, this.isLoading = false});
}

// ─────────────────────────────────────────────
//  HomePage
// ─────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin<HomePage> {
  int _navIndex = 0;
  String _searchQuery = "";
  SavedTrip? _viewingTrip;
  final AppTheme _theme = AppTheme();

  // Chat
  final List<_ChatMessage> _msgs = [];
  final List<ChatTurn> _history = [];
  final TextEditingController _chatCtrl = TextEditingController();
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _chatScroll = ScrollController();
  bool _sending = false, _canSave = false, _saved = false;

  // Current trip for saving
  String _tripTitle = "", _tripLoc = "", _tripImg = "", _tripDate = "", _tripBudget = "", _tripDur = "";
  Color _tripColor = const Color(0xFF009688);
  int _tripTravelers = 1;

  // Profile
  List<SavedTrip> _savedTrips = [];
  String _pName = "Traveller", _pPhone = "", _pEmail = "", _pJoin = "";

  final List<String> _chips = [
    "Plan 3 days in Goa 🏖️", "Hill stations near Chennai ⛰️",
    "Waterfall trip in Kerala 💧", "Wildlife safari Rajasthan 🐯",
  ];

  @override
  void initState() {
    super.initState();
    _theme.init().then((_) { if (mounted) setState(() {}); });
    _theme.addListener(() { if (mounted) setState(() {}); });
    _msgs.add(_ChatMessage(
      text: "✈️ Hi! I'm your TripSage AI planner.\n\nAsk me anything about travel in India — I'll create personalized itineraries, suggest hotels, budget breakdowns and more!\n\nSave any plan to My Trips to access it anytime.",
      isUser: false,
    ));
    _loadAll();
  }

  Future<void> _loadAll() async {
    await _loadProfile();
    await _loadTrips();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (doc.exists) {
          final d = doc.data()!;
          String join = "";
          if (d['createdAt'] is Timestamp) {
            final dt = (d['createdAt'] as Timestamp).toDate();
            join = "${["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"][dt.month-1]} ${dt.year}";
          }
          if (mounted) setState(() {
            _pName = (d['name'] ?? '').isNotEmpty ? d['name'] : 'Traveller';
            _pPhone = d['phone'] ?? '';
            _pEmail = d['email'] ?? '';
            _pJoin = join;
          });
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('profile_name', _pName);
          await prefs.setString('profile_phone', _pPhone);
          await prefs.setString('profile_email', _pEmail);
          return;
        }
      } catch (e) { debugPrint('Profile error: $e'); }
    }
    // Fallback SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() {
      _pName = prefs.getString('profile_name') ?? 'Traveller';
      _pPhone = prefs.getString('profile_phone') ?? '';
      _pEmail = prefs.getString('profile_email') ?? '';
    });
  }

  Future<void> _loadTrips() async {
    final trips = await TripsStorage.load();
    if (mounted) setState(() => _savedTrips = trips);
  }

  @override
  void dispose() {
    _theme.removeListener(() {});
    _chatCtrl.dispose();
    _searchCtrl.dispose();
    _chatScroll.dispose();
    super.dispose();
  }

  List<TripItem> get _filtered {
    if (_searchQuery.isEmpty) return _allTrips;
    final q = _searchQuery.toLowerCase();
    return _allTrips.where((t) =>
      t.title.toLowerCase().contains(q) || t.location.toLowerCase().contains(q) ||
      t.category.toLowerCase().contains(q) || t.keywords.any((k) => k.contains(q)) ||
      t.summary.toLowerCase().contains(q) || t.bestFor.toLowerCase().contains(q)
    ).toList();
  }

  // Get a relevant destination image URL using Unsplash Source (no API key needed)
  String _getDestinationImageUrl(String destinationName) {
    // Map of known Indian destinations to specific, verified Unsplash photo IDs
    const knownPhotos = {
      // South India
      'ooty': 'photo-1578662996442-48f60103fc96',
      'nilgiris': 'photo-1578662996442-48f60103fc96',
      'munnar': 'photo-1591017403286-fd8493524e1e',
      'kodaikanal': 'photo-1590736969955-71cc94901144',
      'coorg': 'photo-1596895111956-bf1cf0599ce5',
      'kodagu': 'photo-1596895111956-bf1cf0599ce5',
      'kerala': 'photo-1602216056096-3b40cc0c9944',
      'alleppey': 'photo-1602216056096-3b40cc0c9944',
      'alappuzha': 'photo-1602216056096-3b40cc0c9944',
      'wayanad': 'photo-1591017403286-fd8493524e1e',
      'kovalam': 'photo-1519046904884-53103b34b206',
      'goa': 'photo-1512343879784-a960bf40e7f2',
      'coimbatore': 'photo-1578662996442-48f60103fc96',
      'chennai': 'photo-1582719478250-c89cae4dc85b',
      'madurai': 'photo-1569949381669-ecf31ae8e613',
      'mysore': 'photo-1600093463592-8e36ae95ef56',
      'bangalore': 'photo-1596176530529-78163a4f7af2',
      'bengaluru': 'photo-1596176530529-78163a4f7af2',
      'hampi': 'photo-1582510003544-4d00b7f74220',
      'gokarna': 'photo-1520250497591-112f2f40a3f4',
      'mangalore': 'photo-1519046904884-53103b34b206',
      'pondicherry': 'photo-1512343879784-a960bf40e7f2',
      'hyderabad': 'photo-1574322560259-e11a7b4d6e6a',
      // North India
      'delhi': 'photo-1587474260584-136574528ed5',
      'agra': 'photo-1564507592333-c60657eea523',
      'jaipur': 'photo-1477587458883-47145ed31805',
      'rajasthan': 'photo-1477587458883-47145ed31805',
      'varanasi': 'photo-1561361513-2d000a50f36d',
      'lucknow': 'photo-1587474260584-136574528ed5',
      'shimla': 'photo-1569949381669-ecf31ae8e613',
      'manali': 'photo-1626015365107-39b8dc78b1cd',
      'dharamshala': 'photo-1626015365107-39b8dc78b1cd',
      'mussoorie': 'photo-1464822759023-fed622ff2c3b',
      'nainital': 'photo-1551632811-561732d1e306',
      'rishikesh': 'photo-1544551763-77ef2d0cfc6c',
      'haridwar': 'photo-1582719508461-905c673771fd',
      'dehradun': 'photo-1551632811-561732d1e306',
      'spiti': 'photo-1585409677983-0f6c41ca9c3b',
      'ladakh': 'photo-1626621341517-bbf3d9990a23',
      'leh': 'photo-1626621341517-bbf3d9990a23',
      // East India
      'darjeeling': 'photo-1544735716-392fe2489ffa',
      'kolkata': 'photo-1558618666-fcd25c85cd64',
      'puri': 'photo-1605649461784-eec35e5a4a9e',
      'gangtok': 'photo-1544735716-392fe2489ffa',
      'sikkim': 'photo-1544735716-392fe2489ffa',
      'assam': 'photo-1564591126765-6f27d61ee76b',
      'shillong': 'photo-1516026672322-bc52d61a55d5',
      'meghalaya': 'photo-1516026672322-bc52d61a55d5',
      // West India
      'mumbai': 'photo-1566552881560-0be862a7c445',
      'pune': 'photo-1596176530529-78163a4f7af2',
      'aurangabad': 'photo-1570168007204-dfb528c6958f',
      'udaipur': 'photo-1477587458883-47145ed31805',
      'jodhpur': 'photo-1477587458883-47145ed31805',
      'jaisalmer': 'photo-1477587458883-47145ed31805',
      'andaman': 'photo-1507525428034-b723cf961d3e',
      'lakshadweep': 'photo-1544551763-46a013bb70d5',
      // Generic fallbacks
      'beach': 'photo-1507525428034-b723cf961d3e',
      'hill': 'photo-1464822759023-fed622ff2c3b',
      'mountain': 'photo-1626621341517-bbf3d9990a23',
      'waterfall': 'photo-1433086966358-54859d0ed716',
      'temple': 'photo-1518982380512-5a3d5df6be4b',
      'fort': 'photo-1477587458883-47145ed31805',
      'wildlife': 'photo-1564591126765-6f27d61ee76b',
      'forest': 'photo-1441974231531-c6227db76b6e',
      'paris': 'photo-1502602898657-3e91760cbb34',
      'london': 'photo-1513635269975-59663e0ac1ad',
      'bali': 'photo-1537996194471-e657df975ab4',
      'singapore': 'photo-1525625293412-fd505d26fe80',
      'dubai': 'photo-1512453979798-5ea266f8880c',
      'tokyo': 'photo-1540959733332-eab4deabeeaf',
      'bangkok': 'photo-1508009603885-50cf7c579365',
      'nepal': 'photo-1626621341517-bbf3d9990a23',
      'sri lanka': 'photo-1602216056096-3b40cc0c9944',
      'maldives': 'photo-1507525428034-b723cf961d3e',
    };

    final lower = destinationName.toLowerCase().trim();
    // Try exact match first
    if (knownPhotos.containsKey(lower)) {
      return 'https://images.unsplash.com/${knownPhotos[lower]}?w=800&q=80';
    }
    // Try partial match
    for (final key in knownPhotos.keys) {
      if (lower.contains(key) || key.contains(lower)) {
        return 'https://images.unsplash.com/${knownPhotos[key]}?w=800&q=80';
      }
    }
    // Use Unsplash Source API for unknown destinations (no API key needed)
    final query = Uri.encodeComponent(destinationName + ' travel destination');
    return 'https://source.unsplash.com/800x600/?$query';
  }

  // Extract destination name from a user message string
  // Extract destination from a user message (used when they type directly in chat)
  String _extractDestinationFrom(String text) {
    final lower = text.toLowerCase();
    final prefixes = ["trip to ", "plan a trip to ", "travel to ", "visit ", "going to ", "days in ", "week in ", "nights in "];
    for (final prefix in prefixes) {
      final idx = lower.indexOf(prefix);
      if (idx >= 0) {
        final after = text.substring(idx + prefix.length);
        final dest = after.split(RegExp(r"[,\.\n]")).first
            .split(RegExp(r"\s+(?:for|from|with|budget|and)\s")).first
            .trim();
        if (dest.length > 2 && dest.length < 60) {
          return dest.split(" ").map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : w).join(" ");
        }
      }
    }
    return "";
  }

  Future<void> _sendMessage([String? q]) async {
    final text = (q ?? _chatCtrl.text).trim();
    if (text.isEmpty || _sending) return;
    _chatCtrl.clear();
    // Auto-capture destination from message if not already set
    if (_tripTitle.isEmpty || _tripLoc.isEmpty) {
      final dest = _extractDestinationFrom(text);
      if (dest.isNotEmpty) {
        _tripTitle = dest;
        _tripLoc = dest;
      }
    }
    setState(() {
      _sending = true; _canSave = false; _saved = false;
      _msgs.add(_ChatMessage(text: text, isUser: true));
      _msgs.add(_ChatMessage(text: "", isUser: false, isLoading: true));
    });
    _scrollBottom();
    try {
      final reply = await AIService.generateTripPlan(text, history: List.from(_history));
      _history.add(ChatTurn(role: "user", content: text));
      _history.add(ChatTurn(role: "assistant", content: reply));
      setState(() { _msgs.removeLast(); _msgs.add(_ChatMessage(text: reply, isUser: false)); _sending = false; _canSave = true; });
    } catch (e) {
      setState(() { _msgs.removeLast(); _msgs.add(_ChatMessage(text: "⚠️ Something went wrong. Please try again.", isUser: false)); _sending = false; });
    }
    _scrollBottom();
  }

  /// Renders chat text with basic markdown formatting
  Widget _buildChatText(String text, bool isUser) {
    if (isUser) {
      return Text(text, style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.55));
    }
    // Split into lines
    final lines = text.split('\n');
    final spans = <InlineSpan>[];

    for (int li = 0; li < lines.length; li++) {
      String line = lines[li];

      // Remove markdown links [text](url) — keep only the display text
      line = line.replaceAllMapped(
        RegExp(r'\[([^\]]+)\]\([^)]+\)'),
        (m) => m.group(1) ?? '',
      );

      // Heading lines (### / ## / #) → bold heading style
      if (line.startsWith('### ') || line.startsWith('## ') || line.startsWith('# ')) {
        final headText = line.replaceFirst(RegExp(r'^#{1,3} '), '');
        if (spans.isNotEmpty) spans.add(const TextSpan(text: '\n'));
        spans.add(TextSpan(
          text: '$headText\n',
          style: TextStyle(
            color: Colors.white.withOpacity(0.95),
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.8,
          ),
        ));
        continue;
      }

      // Normal line: parse **bold** segments
      final parts = line.split('**');
      for (int pi = 0; pi < parts.length; pi++) {
        if (parts[pi].isEmpty) continue;
        final isBold = pi % 2 == 1;
        spans.add(TextSpan(
          text: parts[pi],
          style: TextStyle(
            color: isBold ? Colors.white : Colors.white.withOpacity(0.88),
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            fontSize: 13.5,
            height: 1.55,
          ),
        ));
      }
      if (li < lines.length - 1) spans.add(const TextSpan(text: '\n'));
    }

    return RichText(text: TextSpan(children: spans));
  }


  void _scrollBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScroll.hasClients) _chatScroll.animateTo(_chatScroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  // Extract destination name from user's first message if title not set
  String _extractDestFromHistory() {
    if (_history.isEmpty) return "";
    final msg = _history.first.content;
    // Simple keyword extraction - find destination after common patterns
    final lower = msg.toLowerCase();
    for (final prefix in ["trip to ", "travel to ", "visit ", "going to ", "plan.*?to "]) {
      final idx = lower.indexOf(prefix.replaceAll(".*?", ""));
      if (idx >= 0) {
        final after = msg.substring(idx + prefix.replaceAll(".*?", "").length);
        // Take words until punctuation or common stop words
        final words = after.split(RegExp(r"[,\.\n]")).first.trim();
        final dest = words.split(RegExp(r"\s+(?:for|in|from|with|and)\s")).first.trim();
        if (dest.length > 2 && dest.length < 50) return _capitalizeWords(dest);
      }
    }
    return "";
  }

  String _capitalizeWords(String s) =>
    s.split(' ').map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : w).join(' ');

  Future<void> _saveTrip() async {
    if (_saved) return;
    final plan = _history.isNotEmpty ? _history.last.content : "No plan generated.";
    // Try to get a meaningful title from: set context > history extraction > first user msg
    String title = _tripTitle.isNotEmpty ? _tripTitle : _extractDestFromHistory();
    String location = _tripLoc.isNotEmpty ? _tripLoc : title;
    // Last resort: take first few words of first user message
    if (title.isEmpty && _history.isNotEmpty) {
      final msg = _history.first.content;
      title = msg.length > 40 ? msg.substring(0, 40).trim() + "..." : msg.trim();
      location = title;
    }
    if (title.isEmpty) title = "My Trip";
    if (location.isEmpty) location = title;
    final trip = SavedTrip(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      location: location,
      dateRange: _tripDate, budget: _tripBudget, duration: _tripDur,
      aiPlan: plan, accentColor: _tripColor,
      savedAt: DateTime.now(), travelers: _tripTravelers,
      conversationHistory: _history.map((t) => {'role': t.role, 'content': t.content}).toList(),
      imageUrl: _tripImg.isNotEmpty ? _tripImg : _getDestinationImageUrl(location),
    );
    await TripsStorage.add(trip);
    await _loadTrips();
    setState(() { _saved = true; _canSave = false; });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: const [Icon(Icons.check_circle, color: Colors.white, size: 18), SizedBox(width: 10), Text("Trip saved to My Trips!")]),
      backgroundColor: const Color(0xFF009688), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void _planDest(TripItem trip) {
    setState(() {
      _navIndex = 1;
      _tripTitle = trip.title;
      _tripLoc = trip.location;
      _tripImg = trip.imageUrl;
      _tripColor = trip.accentColor;
      _tripBudget = trip.price;
      _tripDur = trip.duration;
      _canSave = false;
      _saved = false;
    });
    Future.delayed(const Duration(milliseconds: 200), () => _sendMessage("Plan a trip to ${trip.title} in ${trip.location}. Duration: ${trip.duration}. Budget: ${trip.price} per person. Include hotels, day-by-day itinerary, budget breakdown, food and pro tips."));
  }

  void _showPlanModal() => showDialog(context: context, barrierColor: Colors.black.withOpacity(0.7),
    builder: (ctx) => _PlanTripModal(onStart: ({required String loc, required String dates, required int pax, required String budget, required List<String> interests, required String extra}) {
      Navigator.pop(ctx);
      setState(() { _navIndex = 1; _tripTitle = loc.split(' ').map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : w).join(' '); _tripLoc = loc; _tripDate = dates; _tripBudget = budget; _tripTravelers = pax; _tripImg = ''; _tripColor = const Color(0xFF009688); });
      Future.delayed(const Duration(milliseconds: 200), () => _sendMessage("Plan a trip to $loc for $pax traveler(s) from $dates. Budget: $budget. Interests: ${interests.join(', ')}. $extra Give complete plan with hotels, itinerary, budget, food, tips."));
    }));

  void _showSummary(TripItem trip) => showDialog(context: context, barrierColor: Colors.black.withOpacity(0.75),
    builder: (ctx) => _TripSummaryDialog(trip: trip, onPlan: () { Navigator.pop(ctx); _planDest(trip); }));

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF101827), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text("Logout", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      content: const Text("Are you sure you want to logout?", style: TextStyle(color: Colors.white70)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel", style: TextStyle(color: Colors.white54))),
        ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          child: const Text("Logout")),
      ],
    ));
    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (route) => false);
    }
  }

  // ─────────────────────────────────────────────
  //  Build
  // ─────────────────────────────────────────────
  // Platform-safe URL launcher
  Future<void> _openUrl(String url) async {
  try {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }

  } catch (e) {
    debugPrint('Cannot open URL: $url');
  }
}

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isWide = w > 800;
    final t = _theme;

    return AnimatedTheme(
      duration: const Duration(milliseconds: 350),
      data: t.themeData,
      child: Scaffold(
        backgroundColor: t.bg,
        body: isWide ? _wideLayout(t) : _mobileLayout(t),
      ),
    );
  }

  // ── WIDE (desktop) ──
  Widget _wideLayout(AppTheme t) {
    return Row(children: [
      SizedBox(width: 240, child: _sidebar(t)),
      Expanded(child: _pageContent(false, t)),
    ]);
  }

  // ── MOBILE layout with bottom nav ──
  Widget _mobileLayout(AppTheme t) {
    return Column(children: [
      Expanded(child: _pageContent(true, t)),
      _bottomNav(t),
    ]);
  }

  Widget _bottomNav(AppTheme t) {
    const Color brand = Color(0xFF009688);
    final items = [
      {"icon": Icons.explore_outlined, "label": "Discover"},
      {"icon": Icons.auto_awesome_outlined, "label": "AI Planner"},
      {"icon": Icons.map_outlined, "label": "My Trips"},
      {"icon": Icons.person_outline, "label": "Profile"},
    ];
    return Container(
      decoration: BoxDecoration(color: const Color(0xFF060B16), border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08)))),
      child: SafeArea(top: false, child: Row(children: [
        // existing nav items
        ...List.generate(items.length, (i) {
          final selected = _navIndex == i && _viewingTrip == null;
          return Expanded(child: GestureDetector(
            onTap: () => setState(() { _viewingTrip = null; _navIndex = i; }),
            child: Container(padding: const EdgeInsets.symmetric(vertical: 10), child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(items[i]["icon"] as IconData, color: selected ? brand : Colors.white38, size: 22),
              const SizedBox(height: 3),
              Text(items[i]["label"] as String, style: TextStyle(color: selected ? brand : Colors.white38, fontSize: 10, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
            ])),
          ));
        }),

        // Safety Center quick access button (does not change _navIndex)
        Container(width: 74, alignment: Alignment.center, child: GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SafetyCenterPage())),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.shield_outlined, color: Colors.white38, size: 22),
            const SizedBox(height: 3),
            Text('Safety', style: TextStyle(color: Colors.white38, fontSize: 10))
          ]),
        )),
      ])),
    );
  }

  Widget _pageContent(bool isMobile, AppTheme t) {
    final padding = isMobile ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14) : const EdgeInsets.symmetric(horizontal: 24, vertical: 18);
    if (_viewingTrip != null) return _tripDetailPage(_viewingTrip!, t);
    if (_navIndex == 1) return Padding(padding: padding, child: _aiPlanner(isMobile, t));
    if (_navIndex == 2) return Padding(padding: padding, child: _myTrips(isMobile, t));
    if (_navIndex == 3) return _profile(isMobile, t);
    return _discover(isMobile, t);
  }

  // ── SIDEBAR ──
  Widget _sidebar(AppTheme t) {
    const Color brand = Color(0xFF009688);
    Widget item(IconData icon, String label, int idx) {
      final sel = _navIndex == idx && _viewingTrip == null;
      return InkWell(
        onTap: () => setState(() { _viewingTrip = null; _navIndex = idx; }),
        borderRadius: BorderRadius.circular(12),
        child: Container(margin: const EdgeInsets.symmetric(vertical: 3), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(color: sel ? brand.withOpacity(0.15) : Colors.transparent, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [Icon(icon, size: 19, color: sel ? brand : t.subtext), const SizedBox(width: 10), Text(label, style: TextStyle(color: sel ? t.text : t.subtext, fontWeight: sel ? FontWeight.w600 : FontWeight.w400, fontSize: 14))])),
      );
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(color: t.bg, border: Border(right: BorderSide(color: t.border))),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ClipOval(child: Image.asset("assets/logo(1).jpeg", height: 36, width: 36, fit: BoxFit.cover)),
          const SizedBox(width: 10),
          Text("TripSage", style: TextStyle(color: t.text, fontSize: 17, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 28),
        Text("MENU", style: TextStyle(color: t.hint, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        item(Icons.explore_outlined, "Discover", 0),
        item(Icons.auto_awesome_outlined, "AI Planner", 1),

        // Safety Center — opens a separate page
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SafetyCenterPage())),
          borderRadius: BorderRadius.circular(12),
          child: Container(margin: const EdgeInsets.symmetric(vertical: 3), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [Icon(Icons.shield_outlined, size: 19, color: t.subtext), const SizedBox(width: 10), Text("Safety Center", style: TextStyle(color: t.subtext, fontWeight: FontWeight.w400, fontSize: 14))])),
        ),

        item(Icons.map_outlined, "My Trips", 2),
        item(Icons.person_outline, "Profile", 3),
        const Spacer(),
        // Theme toggle in sidebar
        
      ]),
    );
  }

  // ── DISCOVER ──
  Widget _discover(bool isMobile, AppTheme t) {
    const Color brand = Color(0xFF009688);
    final filtered = _filtered;

    Widget searchBar() => Container(
      decoration: BoxDecoration(color: const Color(0xFF0D1929), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.07))),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(children: [
        const Icon(Icons.search, size: 17, color: Colors.white38), const SizedBox(width: 8),
        Expanded(child: TextField(controller: _searchCtrl, onChanged: (v) => setState(() => _searchQuery = v), style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: const InputDecoration(border: InputBorder.none, isDense: true, hintText: "Search: hills, waterfall, beach, wildlife, temple...", hintStyle: TextStyle(color: Colors.white30, fontSize: 12.5), contentPadding: EdgeInsets.symmetric(vertical: 11)))),
        if (_searchQuery.isNotEmpty) GestureDetector(onTap: () { _searchCtrl.clear(); setState(() => _searchQuery = ""); }, child: const Icon(Icons.close, size: 16, color: Colors.white38)),
      ]));

    Widget kwChips() => SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
      for (final kw in ["🏔️ Hills", "💧 Waterfall", "🐯 Wildlife", "🙏 Temple", "🏖️ Beach", "❄️ Snow", "🌿 Nature", "🏛️ Heritage"])
        GestureDetector(
          onTap: () { final q = kw.split(' ').last.toLowerCase(); _searchCtrl.text = q; setState(() => _searchQuery = q); },
          child: Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF0D1929), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.1))), child: Text(kw, style: const TextStyle(color: Colors.white60, fontSize: 11)))),
    ]));

    return CustomScrollView(slivers: [
      SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(isMobile ? 16 : 24, 16, isMobile ? 16 : 24, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Explore India", style: TextStyle(color: t.text, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text("Discover AI-curated adventures", style: TextStyle(color: t.subtext, fontSize: 12)),
          ])),
          // Theme toggle (mobile only shows here; desktop has it in sidebar)
          if (isMobile) GestureDetector(
            onTap: () => _theme.toggle(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 36, height: 36,
              decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: t.border)),
              child: Icon(t.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 17, color: t.isDark ? const Color(0xFFFBBF24) : const Color(0xFF6366F1)),
            ),
          ),
          if (isMobile) const SizedBox(width: 8),
          GestureDetector(onTap: () => setState(() { _viewingTrip = null; _navIndex = 3; }), child: CircleAvatar(radius: 17, backgroundColor: brand, child: Text(_pName.isNotEmpty ? _pName[0].toUpperCase() : "T", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)))),
        ]),
        const SizedBox(height: 14),

        // Plan Trip Banner
        GestureDetector(onTap: _showPlanModal, child: Container(width: double.infinity, padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF004D40), Color(0xFF009688)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Plan Your Perfect Trip", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text("AI plans your itinerary instantly", style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11)),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
              child: const Text("Plan Now", style: TextStyle(color: Color(0xFF009688), fontSize: 12, fontWeight: FontWeight.w700))),
          ]),
        )),
        const SizedBox(height: 12),
        searchBar(),
        const SizedBox(height: 10),
        kwChips(),
        const SizedBox(height: 16),
      ]))),

      // Search results
      if (_searchQuery.isNotEmpty) ...[
        SliverToBoxAdapter(child: Padding(padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
          child: Row(children: [
            Text("${filtered.length} results  ", style: const TextStyle(color: Colors.white54, fontSize: 13)),
            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3), decoration: BoxDecoration(color: brand.withOpacity(0.15), borderRadius: BorderRadius.circular(20)), child: Text("\"$_searchQuery\"", style: const TextStyle(color: Color(0xFF009688), fontSize: 12, fontWeight: FontWeight.w600))),
          ]))),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        if (filtered.isEmpty)
          SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(40), child: Center(child: Column(children: [
            const Text("🔍", style: TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            Text("No results for \"$_searchQuery\"", style: const TextStyle(color: Colors.white54, fontSize: 15)),
            const SizedBox(height: 6),
            const Text("Try: hills, waterfall, beach, tiger, temple", style: TextStyle(color: Colors.white30, fontSize: 12)),
          ])))),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate((ctx, i) => _tripCard(filtered[i]), childCount: filtered.length),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: isMobile ? 2 : 3, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: isMobile ? 0.68 : 0.72),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ] else ...[
        for (final cat in _categoryMeta)
          SliverToBoxAdapter(child: _catSection(cat, _allTrips.where((t) => t.category == cat["name"]).toList(), isMobile)),
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    ]);
  }

  Widget _catSection(Map<String, dynamic> cat, List<TripItem> trips, bool isMobile) {
    if (trips.isEmpty) return const SizedBox.shrink();
    const Color brand = Color(0xFF009688);
    final cardW = isMobile ? 170.0 : 210.0;
    final cardH = isMobile ? 270.0 : 290.0;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: EdgeInsets.fromLTRB(isMobile ? 16 : 24, 6, isMobile ? 16 : 24, 10), child: Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(color: _theme.card, borderRadius: BorderRadius.circular(10)), child: Center(child: Text(cat["emoji"], style: const TextStyle(fontSize: 17)))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(cat["name"], style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
          Text(cat["desc"], style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10)),
        ])),
        GestureDetector(onTap: () => setState(() => _navIndex = 1), child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: brand.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: brand.withOpacity(0.3))),
          child: Row(children: const [Text("AI Plan", style: TextStyle(color: Color(0xFF009688), fontSize: 10, fontWeight: FontWeight.w600)), SizedBox(width: 3), Icon(Icons.auto_awesome, color: Color(0xFF009688), size: 10)]))),
      ])),
      SizedBox(height: cardH, child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(left: isMobile ? 16 : 24, right: 8),
        itemCount: trips.length,
        itemBuilder: (ctx, i) => Container(width: cardW, margin: const EdgeInsets.only(right: 10, bottom: 4), child: _tripCard(trips[i])),
      )),
      const SizedBox(height: 14),
      Padding(padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24), child: Divider(color: Colors.white.withOpacity(0.05), height: 1)),
      const SizedBox(height: 4),
    ]);
  }

  Widget _tripCard(TripItem trip) {
    return GestureDetector(
      onTap: () => _showSummary(trip),
      child: Container(
        decoration: BoxDecoration(color: _theme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: _theme.border)),
        clipBehavior: Clip.hardEdge,
        child: Column(children: [
          Expanded(flex: 5, child: Stack(children: [
            Positioned.fill(child: Image.network(trip.imageUrl, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [trip.accentColor.withOpacity(0.5), trip.accentColor.withOpacity(0.2)])), child: Center(child: Text(trip.category == "Hills" ? "⛰️" : trip.category == "Beach" ? "🏖️" : trip.category == "Waterfall" ? "💧" : "🗺️", style: const TextStyle(fontSize: 36)))))),
            Positioned.fill(child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.75)])))),
            Positioned(top: 7, left: 7, child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: trip.accentColor, borderRadius: BorderRadius.circular(20)), child: Text(trip.category, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w600)))),
            Positioned(top: 7, right: 7, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(20)), child: Text("${trip.seasonIcon} ${trip.season}", style: const TextStyle(color: Colors.white, fontSize: 8)))),
            Positioned(bottom: 7, left: 8, right: 8, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(trip.title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Row(children: [const Icon(Icons.location_on, color: Colors.white54, size: 9), const SizedBox(width: 2), Expanded(child: Text(trip.location, style: const TextStyle(color: Colors.white54, fontSize: 9), maxLines: 1, overflow: TextOverflow.ellipsis))]),
            ])),
          ])),
          Expanded(flex: 3, child: Padding(padding: const EdgeInsets.fromLTRB(9, 7, 9, 7), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DestinationRatingBadge(destination: trip.title, fontSize: 10, starSize: 11),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(child: Text(trip.duration, style: const TextStyle(color: Colors.white54, fontSize: 9))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: trip.accentColor.withOpacity(0.15), borderRadius: BorderRadius.circular(20)), child: Text(trip.price, style: TextStyle(color: trip.accentColor, fontSize: 9, fontWeight: FontWeight.w700))),
            ]),
            const Spacer(),
            Center(child: Text("Tap for details", style: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 9))),
          ]))),
        ]),
      ),
    );
  }

  // ── AI PLANNER ──
  Widget _aiPlanner(bool isMobile, AppTheme t) {
    const Color brand = Color(0xFF009688);
    final Color surface = t.bg;
    final Color surface2 = t.card;
    final showChips = _msgs.length == 1;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("AI Trip Planner", style: TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w700)),
          Text("Ask anything — I remember our conversation", style: TextStyle(color: Colors.white38, fontSize: 11)),
        ])),
        if (_history.isNotEmpty) Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: brand.withOpacity(0.12), borderRadius: BorderRadius.circular(20), border: Border.all(color: brand.withOpacity(0.3))), child: Text("${_history.length ~/ 2} turns", style: const TextStyle(color: Color(0xFF009688), fontSize: 11))),
      ]),
      const SizedBox(height: 12),
      Expanded(child: Container(
        decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.05))),
        child: ClipRRect(borderRadius: BorderRadius.circular(16), child: ListView.builder(
          controller: _chatScroll, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          itemCount: _msgs.length,
          itemBuilder: (ctx, i) {
            final msg = _msgs[i];
            if (msg.isLoading) return Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              CircleAvatar(radius: 13, backgroundColor: brand.withOpacity(0.2), child: const Icon(Icons.auto_awesome, color: Color(0xFF009688), size: 14)),
              const SizedBox(width: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), decoration: BoxDecoration(color: surface2, borderRadius: BorderRadius.circular(14)), child: _TypingDots()),
            ]));
            return Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(
              mainAxisAlignment: msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!msg.isUser) ...[CircleAvatar(radius: 13, backgroundColor: brand.withOpacity(0.2), child: const Icon(Icons.auto_awesome, color: Color(0xFF009688), size: 14)), const SizedBox(width: 8)],
                Flexible(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                  decoration: BoxDecoration(
                    color: msg.isUser ? brand : surface2,
                    borderRadius: BorderRadius.only(topLeft: const Radius.circular(14), topRight: const Radius.circular(14), bottomLeft: Radius.circular(msg.isUser ? 14 : 3), bottomRight: Radius.circular(msg.isUser ? 3 : 14)),
                    border: msg.isUser ? null : Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: _buildChatText(msg.text, msg.isUser),
                )),
                if (msg.isUser) ...[const SizedBox(width: 8), CircleAvatar(radius: 13, backgroundColor: surface2, child: Text(_pName.isNotEmpty ? _pName[0].toUpperCase() : "T", style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)))],
              ],
            ));
          },
        )),
      )),

      if (_canSave || _saved) ...[
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: _saved ? const Color(0xFF1A3A2A) : brand, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 13), elevation: 0),
          onPressed: _saved ? null : _saveTrip,
          icon: Icon(_saved ? Icons.check_circle_rounded : Icons.bookmark_add_rounded, color: _saved ? const Color(0xFF4ADE80) : Colors.white, size: 17),
          label: Text(_saved ? "Saved to My Trips ✓" : "Save This Trip", style: TextStyle(color: _saved ? const Color(0xFF4ADE80) : Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        )),
      ],

      if (showChips) ...[
        const SizedBox(height: 10),
        SizedBox(height: 32, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: _chips.length, separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (ctx, i) => GestureDetector(onTap: () => _sendMessage(_chips[i]), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF0D2030), borderRadius: BorderRadius.circular(20), border: Border.all(color: brand.withOpacity(0.4))), child: Text(_chips[i], style: const TextStyle(color: Color(0xFF4ECDC4), fontSize: 11)))))),
      ],

      const SizedBox(height: 10),
      Container(decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.07))), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(children: [
          Expanded(child: TextField(controller: _chatCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), onSubmitted: (_) => _sendMessage(),
            decoration: InputDecoration(hintText: _sending ? "Thinking..." : "Ask about any destination...", hintStyle: const TextStyle(color: Colors.white30, fontSize: 13), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10)))),
          const SizedBox(width: 6),
          AnimatedContainer(duration: const Duration(milliseconds: 200), decoration: BoxDecoration(color: _sending ? Colors.white12 : brand, borderRadius: BorderRadius.circular(10)),
            child: InkWell(onTap: _sending ? null : _sendMessage, borderRadius: BorderRadius.circular(10), child: Padding(padding: const EdgeInsets.all(10), child: _sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54)) : const Icon(Icons.send_rounded, color: Colors.white, size: 18)))),
        ])),
    ]);
  }

  // ── MY TRIPS ──
  Widget _myTrips(bool isMobile, AppTheme t) {
    const Color brand = Color(0xFF009688);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("My Trips", style: TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w700)),
          Text("${_savedTrips.length} saved trip${_savedTrips.length == 1 ? '' : 's'}", style: const TextStyle(color: Colors.white38, fontSize: 12)),
        ])),
      ]),
      const SizedBox(height: 16),
      if (_savedTrips.isEmpty)
        Expanded(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: t.card, shape: BoxShape.circle), child: Icon(Icons.map_outlined, size: 60, color: Colors.white.withOpacity(0.15))),
          const SizedBox(height: 20),
          const Text("No trips saved yet", style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text("Plan with AI and save it here", style: TextStyle(color: Colors.white30, fontSize: 12)),
          const SizedBox(height: 20),
          ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: brand, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11)), onPressed: () => setState(() => _navIndex = 1), icon: const Icon(Icons.auto_awesome, size: 16), label: const Text("Plan a Trip", style: TextStyle(fontWeight: FontWeight.w600))),
        ])))
      else
        Expanded(child: ListView.builder(itemCount: _savedTrips.length, itemBuilder: (ctx, i) => _savedTripCard(_savedTrips[i]))),
    ]);
  }

  Widget _savedTripCard(SavedTrip trip) {
    return GestureDetector(
      onTap: () => setState(() => _viewingTrip = trip),
      child: Container(margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: _theme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _theme.border)),
        child: Column(children: [
          SizedBox(height: 110, child: Stack(children: [
            Positioned.fill(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(16)), child: trip.imageUrl.isNotEmpty ? Image.network(trip.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: trip.accentColor.withOpacity(0.3))) : Container(color: trip.accentColor.withOpacity(0.3)))),
            Positioned.fill(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(16)), child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.75)]))))),
            Positioned(bottom: 10, left: 12, right: 12, child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(trip.title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                Row(children: [const Icon(Icons.location_on, color: Colors.white54, size: 10), const SizedBox(width: 2), Text(trip.location, style: const TextStyle(color: Colors.white54, fontSize: 10))]),
              ])),
              GestureDetector(onTap: () async { await TripsStorage.remove(trip.id); _loadTrips(); }, child: Container(width: 28, height: 28, decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(7)), child: const Icon(Icons.delete_outline, color: Colors.white38, size: 14))),
            ])),
          ])),
          Padding(padding: const EdgeInsets.all(12), child: Row(children: [
            if (trip.dateRange.isNotEmpty) ...[_chip(Icons.calendar_today_rounded, trip.dateRange, trip.accentColor), const SizedBox(width: 8)],
            if (trip.budget.isNotEmpty) _chip(Icons.currency_rupee_rounded, trip.budget, trip.accentColor),
            const Spacer(),
            if (trip.userRating > 0) ...[
              Row(children: List.generate(5, (i) => Icon(i < trip.userRating ? Icons.star_rounded : Icons.star_outline_rounded, color: const Color(0xFFFBBF24), size: 13))),
              const SizedBox(width: 6),
            ],
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: trip.accentColor, borderRadius: BorderRadius.circular(20)), child: const Text("View →", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))),
          ])),
        ]),
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color.withOpacity(_theme.isDark ? 0.12 : 0.1), borderRadius: BorderRadius.circular(20)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: color, size: 10), const SizedBox(width: 4), Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w500))]));

  // ── PROFILE ──
  Widget _profile(bool isMobile, AppTheme t) {
    const Color brand = Color(0xFF009688);
    final initials = _pName.split(' ').map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').take(2).join();
    return CustomScrollView(slivers: [
      // Hero banner
      SliverToBoxAdapter(child: Container(height: 200, width: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF003D33), Color(0xFF009688), Color(0xFF00BCD4)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Stack(children: [
          Positioned(top: -30, right: -20, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.05)))),
          Positioned(bottom: -40, left: -10, child: Container(width: 160, height: 160, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.04)))),
          Positioned(bottom: 24, left: 20, right: 20, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(width: 64, height: 64, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: Colors.white, width: 3), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)]),
              child: Center(child: Text(initials.isEmpty ? "T" : initials, style: const TextStyle(color: Color(0xFF009688), fontSize: 24, fontWeight: FontWeight.w800)))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_pName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3), decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(20)),
                child: Text(_pJoin.isNotEmpty ? "✈️ Member since $_pJoin" : "✈️ TripSage Member", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500))),
            ])),
          ])),
        ]),
      )),

      SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(isMobile ? 16 : 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Stats
        Row(children: [
          Expanded(child: _statCard("🗺️", "${_savedTrips.length}", "Trips Saved", brand)),
          const SizedBox(width: 12),
          Expanded(child: _statCard("🤖", "${_history.length ~/ 2}", "AI Chats", const Color(0xFF3B82F6))),
          const SizedBox(width: 12),
          Expanded(child: _statCard("⭐", "Free", "Plan", const Color(0xFFEAB308))),
        ]),
        const SizedBox(height: 24),

        // Account Details — from Firebase signup
        Row(children: [
          const Text("Account Details", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: brand.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
            child: const Text("From Signup", style: TextStyle(color: Color(0xFF009688), fontSize: 10, fontWeight: FontWeight.w500))),
        ]),
        const SizedBox(height: 10),
        _detailCard(Icons.person_rounded, "Full Name", _pName.isNotEmpty ? _pName : "Not set — re-signup to add", brand),
        const SizedBox(height: 8),
        _detailCard(Icons.phone_rounded, "Phone Number", _pPhone.isNotEmpty ? _pPhone : "Not provided", const Color(0xFF3B82F6)),
        const SizedBox(height: 8),
        _detailCard(Icons.email_rounded, "Email Address", _pEmail.isNotEmpty ? _pEmail : "Not provided", const Color(0xFF8B5CF6)),
        if (_pJoin.isNotEmpty) ...[const SizedBox(height: 8), _detailCard(Icons.calendar_today_rounded, "Member Since", _pJoin, const Color(0xFF059669))],
        const SizedBox(height: 24),

        // Recent trips
        if (_savedTrips.isNotEmpty) ...[
          Row(children: [
            const Text("Recent Trips", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            const Spacer(),
            GestureDetector(onTap: () => setState(() => _navIndex = 2), child: const Text("See all →", style: TextStyle(color: Color(0xFF009688), fontSize: 13))),
          ]),
          const SizedBox(height: 10),
          for (final t in _savedTrips.take(3))
            GestureDetector(onTap: () => setState(() => _viewingTrip = t), child: Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: _theme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: _theme.border)),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 42, height: 42, child: t.imageUrl.isNotEmpty ? Image.network(t.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: t.accentColor.withOpacity(0.3), child: Icon(Icons.place, color: t.accentColor, size: 18))) : Container(color: t.accentColor.withOpacity(0.3), child: Icon(Icons.place, color: t.accentColor, size: 18)))),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)), Text(t.location, style: const TextStyle(color: Colors.white38, fontSize: 11))])),
                Icon(Icons.chevron_right_rounded, color: t.accentColor, size: 18),
              ])),
            ),
          const SizedBox(height: 20),
        ],

        // Logout
        SizedBox(width: double.infinity, child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.redAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 13)),
          onPressed: _logout,
          icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 18),
          label: const Text("Logout", style: TextStyle(color: Colors.redAccent, fontSize: 14, fontWeight: FontWeight.w600)),
        )),
        const SizedBox(height: 32),
      ]))),
    ]);
  }

  Widget _statCard(String emoji, String value, String label, Color color) => Container(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10), decoration: BoxDecoration(color: color.withOpacity(_theme.isDark ? 0.1 : 0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.3))),
    child: Column(children: [Text(emoji, style: const TextStyle(fontSize: 18)), const SizedBox(height: 5), Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w800)), const SizedBox(height: 2), Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9))]));

  Widget _detailCard(IconData icon, String label, String value, Color color) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: _theme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: _theme.border)),
    child: Row(children: [Container(width: 38, height: 38, decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(9)), child: Icon(icon, color: color, size: 18)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)), const SizedBox(height: 2), Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))])), const Icon(Icons.chevron_right_rounded, color: Colors.white12, size: 16)]));

  // ── TRIP DETAIL PAGE ──
  Widget _tripDetailPage(SavedTrip trip, AppTheme t) {
    final Color surface2 = t.card;
    final enc = Uri.encodeComponent(trip.location);
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(child: SizedBox(height: 200, child: Stack(children: [
        Positioned.fill(child: trip.imageUrl.isNotEmpty ? Image.network(trip.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: trip.accentColor.withOpacity(0.3))) : Container(color: trip.accentColor.withOpacity(0.3))),
        Positioned.fill(child: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, Colors.black.withOpacity(0.88)], begin: Alignment.topCenter, end: Alignment.bottomCenter)))),
        Positioned(top: 18, left: 14, child: GestureDetector(onTap: () => setState(() => _viewingTrip = null), child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white.withOpacity(0.2))), child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18)))),
        Positioned(bottom: 18, left: 18, right: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3), decoration: BoxDecoration(color: trip.accentColor, borderRadius: BorderRadius.circular(20)), child: const Text("Saved Trip", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600))),
          const SizedBox(height: 6),
          Text(trip.title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          Row(children: [const Icon(Icons.location_on, color: Colors.white60, size: 12), const SizedBox(width: 3), Text(trip.location, style: const TextStyle(color: Colors.white60, fontSize: 12))]),
        ])),
      ]))),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (trip.dateRange.isNotEmpty) _chip(Icons.calendar_today_rounded, trip.dateRange, trip.accentColor),
          if (trip.budget.isNotEmpty) _chip(Icons.currency_rupee_rounded, trip.budget, trip.accentColor),
          if (trip.duration.isNotEmpty) _chip(Icons.schedule_rounded, trip.duration, Colors.white38),
          _chip(Icons.people_rounded, "${trip.travelers} traveler${trip.travelers > 1 ? 's' : ''}", Colors.white38),
        ]),
        const SizedBox(height: 20),
        _secHeader("🗺️ Maps & Navigation", trip.accentColor), const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _mapCard("View on Maps", Icons.map_rounded, trip.accentColor, () => _openUrl("https://www.google.com/maps/search/$enc"))),
          const SizedBox(width: 10),
          Expanded(child: _mapCard("Get Directions", Icons.navigation_rounded, const Color(0xFF3B82F6), () => _openUrl("https://www.google.com/maps/dir/?api=1&destination=$enc"))),
        ]),
        const SizedBox(height: 10),
        _mapCard("Find Nearby Hotels", Icons.hotel_rounded, const Color(0xFFF59E0B), () => _openUrl("https://www.google.com/maps/search/hotels+near+$enc"), wide: true),
        const SizedBox(height: 20),
        _secHeader("📞 Emergency Contacts", trip.accentColor), const SizedBox(height: 10),
        _emergencyGrid(),
        const SizedBox(height: 20),
        // ── Live Weather Section ──
        _secHeader("🌤️ Live Weather", trip.accentColor), const SizedBox(height: 10),
        WeatherCard(
          destination: trip.title,
          accentColor: trip.accentColor,
          isDark: _theme.isDark,
        ),
        const SizedBox(height: 20),
        // ── Community Ratings Section ──
        _sectionHeader2("⭐ Ratings & Reviews", trip.accentColor), const SizedBox(height: 10),
        _buildRatingSection(trip),
        const SizedBox(height: 8),
        // View community reviews button
        GestureDetector(
          onTap: () => RatingSheet.show(context,
            destination: trip.title,
            destinationTitle: trip.title,
            accentColor: trip.accentColor,
          ),
          child: Container(
            width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFF101827), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.07))),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              DestinationRatingBadge(destination: trip.title, fontSize: 13, starSize: 16),
              const SizedBox(width: 10),
              const Text('· View all reviews', style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38, size: 16),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        _secHeader("📋 Your AI Trip Plan", trip.accentColor), const SizedBox(height: 10),
        Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: surface2, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.06))),
          child: SelectableText(trip.aiPlan, style: const TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.7))),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: OutlinedButton.icon(style: OutlinedButton.styleFrom(side: BorderSide(color: trip.accentColor.withOpacity(0.5)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
            onPressed: () {
              // Restore full conversation history from saved trip
              _history.clear();
              for (final turn in trip.conversationHistory) {
                _history.add(ChatTurn(role: turn['role'] ?? 'user', content: turn['content'] ?? ''));
              }
              // Restore trip context
              _tripTitle = trip.title;
              _tripLoc = trip.location;
              _tripImg = trip.imageUrl;
              _tripColor = trip.accentColor;
              _tripBudget = trip.budget;
              _tripDur = trip.duration;
              _tripTravelers = trip.travelers;
              _canSave = false; _saved = false;
              setState(() { _navIndex = 1; _viewingTrip = null; });
              // Show chat history as messages
              _msgs.clear();
              // Rebuild message list from history
              for (int i = 0; i < _history.length; i++) {
                final turn = _history[i];
                _msgs.add(_ChatMessage(text: turn.content, isUser: turn.role == 'user'));
              }
              if (_msgs.isEmpty) {
                _msgs.add(_ChatMessage(text: "✈️ Continuing your trip to ${trip.location}. What would you like to plan next?", isUser: false));
              }
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_chatScroll.hasClients) _chatScroll.jumpTo(_chatScroll.position.maxScrollExtent);
              });
            },
            icon: Icon(Icons.chat_bubble_outline_rounded, color: trip.accentColor, size: 15), label: Text("Continue Planning", style: TextStyle(color: trip.accentColor, fontSize: 12)))),
          const SizedBox(width: 10),
          Expanded(child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12), elevation: 0),
            onPressed: () async { await TripsStorage.remove(trip.id); await _loadTrips(); setState(() { _viewingTrip = null; _navIndex = 2; }); },
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 15), label: const Text("Delete Trip", style: TextStyle(color: Colors.white, fontSize: 12)))),
        ]),
        const SizedBox(height: 30),
      ]))),
      SliverToBoxAdapter(child: const SizedBox(height: 100)),
    ]);
  }

  Widget _secHeader(String t, Color c) => Row(children: [Container(width: 4, height: 16, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))), const SizedBox(width: 8), Text(t, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700))]);

  Widget _sectionHeader2(String t, Color c) => _secHeader(t, c);

  Widget _mapCard(String label, IconData icon, Color color, VoidCallback onTap, {bool wide = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: wide ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(_theme.isDark ? 0.1 : 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 32, height: 32, decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(color: _theme.text, fontSize: 12, fontWeight: FontWeight.w600)),
            Text('Tap to open Google Maps', style: TextStyle(color: _theme.hint, fontSize: 9)),
          ])),
          Icon(Icons.open_in_new_rounded, color: color.withOpacity(0.6), size: 14),
        ]),
      ),
    );
  }

  Widget _emergencyGrid() {
    final contacts = [
      {"e": "🚨", "t": "Emergency", "n": "112", "c": const Color(0xFFDC2626)},
      {"e": "🚑", "t": "Ambulance", "n": "108", "c": const Color(0xFFEF4444)},
      {"e": "🚔", "t": "Police", "n": "100", "c": const Color(0xFF3B82F6)},
      {"e": "🔥", "t": "Fire", "n": "101", "c": const Color(0xFFF97316)},
      {"e": "🏥", "t": "Hospital", "n": "104", "c": const Color(0xFF22C55E)},
      {"e": "📞", "t": "Tourist", "n": "1800-11-1363", "c": const Color(0xFF009688)},
    ];
    Widget tile(Map<String, dynamic> c) {
      final color = c["c"] as Color;
      return Expanded(child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.25))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(c["e"] as String, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(c["t"] as String, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis, maxLines: 1),
          const SizedBox(height: 2),
          Text(c["n"] as String, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis, maxLines: 1),
        ]),
      ));
    }
    return Column(children: [
      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        tile(contacts[0]), const SizedBox(width: 8), tile(contacts[1]), const SizedBox(width: 8), tile(contacts[2]),
      ])),
      const SizedBox(height: 8),
      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        tile(contacts[3]), const SizedBox(width: 8), tile(contacts[4]), const SizedBox(width: 8), tile(contacts[5]),
      ])),
    ]);
  }

  Widget _buildRatingSection(SavedTrip trip) {
    return StreamBuilder<DestinationRating>(
      stream: RatingService.ratingStream(trip.title),
      builder: (context, snapshot) {
        final rating = snapshot.data ?? const DestinationRating();
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF101827), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.07))),
          child: Row(children: [
            // Big average number
            Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Text(
                rating.totalRatings > 0 ? rating.averageRating.toStringAsFixed(1) : '–',
                style: TextStyle(color: rating.totalRatings > 0 ? Colors.white : Colors.white38, fontSize: 32, fontWeight: FontWeight.w800),
              ),
              Row(children: List.generate(5, (i) => Icon(
                rating.totalRatings > 0 && i < rating.averageRating.round()
                    ? Icons.star_rounded : Icons.star_outline_rounded,
                color: const Color(0xFFFBBF24), size: 14,
              ))),
              const SizedBox(height: 2),
              Text(
                rating.totalRatings > 0 ? '${rating.totalRatings} review${rating.totalRatings == 1 ? "" : "s"}' : 'No ratings',
                style: const TextStyle(color: Colors.white38, fontSize: 10),
              ),
            ]),
            const SizedBox(width: 16),
            Container(width: 1, height: 60, color: Colors.white.withOpacity(0.07)),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Community Rating', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                rating.totalRatings > 0
                    ? 'Based on ${rating.totalRatings} traveller${rating.totalRatings == 1 ? "" : "s"} who visited ${trip.title}'
                    : 'No one has rated ${trip.title} yet. Be the first!',
                style: const TextStyle(color: Colors.white38, fontSize: 11, height: 1.4),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => RatingSheet.show(context,
                  destination: trip.title,
                  destinationTitle: trip.title,
                  accentColor: trip.accentColor,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xFFFBBF24).withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.4))),
                  child: const Text('⭐ Add Your Rating', style: TextStyle(color: Color(0xFFFBBF24), fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ),
            ])),
          ]),
        );
      },
    );
  }
}


class _TripSummaryDialog extends StatelessWidget {
  final TripItem trip;
  final VoidCallback onPlan;
  const _TripSummaryDialog({required this.trip, required this.onPlan});

  @override
  Widget build(BuildContext context) {
    return Dialog(backgroundColor: Colors.transparent, insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(color: const Color(0xFF0B1220), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.07))),
        clipBehavior: Clip.hardEdge,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(height: 180, child: Stack(children: [
            Positioned.fill(child: Image.network(trip.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [trip.accentColor.withOpacity(0.7), trip.accentColor.withOpacity(0.3)]))))),
            Positioned.fill(child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.82)])))),
            Positioned(top: 12, right: 12, child: GestureDetector(onTap: () => Navigator.pop(context), child: Container(width: 30, height: 30, decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.close, color: Colors.white, size: 15)))),
            Positioned(top: 12, left: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3), decoration: BoxDecoration(color: trip.accentColor, borderRadius: BorderRadius.circular(20)), child: Text(trip.category, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)))),
            Positioned(bottom: 12, left: 14, right: 14, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(trip.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Row(children: [const Icon(Icons.location_on, color: Colors.white60, size: 12), const SizedBox(width: 3), Text(trip.location, style: const TextStyle(color: Colors.white60, fontSize: 12))]),
            ])),
          ])),
          Flexible(child: SingleChildScrollView(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              DestinationRatingBadge(destination: trip.title, fontSize: 12, starSize: 15),
              const SizedBox(width: 12),
              Text(trip.duration, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(width: 12),
              Text(trip.season, style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ]),
            const SizedBox(height: 12),
            // Live mini weather
            WeatherCard(destination: trip.title, accentColor: trip.accentColor, isDark: true),
            const SizedBox(height: 10),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: trip.accentColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20), border: Border.all(color: trip.accentColor.withOpacity(0.3))),
              child: Text("From ${trip.price} / person", style: TextStyle(color: trip.accentColor, fontSize: 13, fontWeight: FontWeight.w700))),
            const SizedBox(height: 14),
            const Text("About", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(trip.summary, style: const TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.6)),
            const SizedBox(height: 14),
            const Text("Highlights", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(spacing: 7, runSpacing: 7, children: trip.highlights.map((h) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFF101827), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.08))), child: Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 5, height: 5, decoration: BoxDecoration(color: trip.accentColor, shape: BoxShape.circle)), const SizedBox(width: 5), Text(h, style: const TextStyle(color: Colors.white60, fontSize: 11))]))).toList()),
            const SizedBox(height: 14),
            Row(children: [const Text("Best for: ", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)), Expanded(child: Text(trip.bestFor, style: const TextStyle(color: Colors.white54, fontSize: 12)))]),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                RatingSheet.show(context, destination: trip.title, destinationTitle: trip.title, accentColor: trip.accentColor);
              },
              child: Container(
                width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(color: const Color(0xFFFBBF24).withOpacity(0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.4))),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: const [Icon(Icons.star_rounded, color: Color(0xFFFBBF24), size: 16), SizedBox(width: 6), Text("⭐ Rate & Review this place", style: TextStyle(color: Color(0xFFFBBF24), fontSize: 13, fontWeight: FontWeight.w600))]),
              ),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(side: BorderSide(color: trip.accentColor.withOpacity(0.4)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)), onPressed: () => Navigator.pop(context), child: const Text("Back", style: TextStyle(color: Colors.white54, fontSize: 13)))),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: trip.accentColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12), elevation: 0), onPressed: onPlan,
                icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 15), label: const Text("Plan with AI", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)))),
            ]),
          ]))),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Plan Trip Modal
// ─────────────────────────────────────────────
class _PlanTripModal extends StatefulWidget {
  final Function({required String loc, required String dates, required int pax, required String budget, required List<String> interests, required String extra}) onStart;
  const _PlanTripModal({required this.onStart});
  @override State<_PlanTripModal> createState() => _PlanTripModalState();
}
class _PlanTripModalState extends State<_PlanTripModal> {
  final _locCtrl = TextEditingController();
  final _extraCtrl = TextEditingController();
  int _pax = 2; String _budget = "Mid range"; DateTimeRange? _dates;
  final _budgets = ["Budget", "Mid range", "Luxury"];
  final _interests = [{"l": "Adventure", "e": "🧗"}, {"l": "Beach", "e": "🏖️"}, {"l": "Cultural", "e": "🏛️"}, {"l": "Hiking", "e": "🥾"}, {"l": "Night Life", "e": "🌃"}, {"l": "Relaxation", "e": "😌"}, {"l": "Nature", "e": "🌲"}, {"l": "Foodie", "e": "🍜"}, {"l": "Spiritual", "e": "🕌"}, {"l": "Road Trip", "e": "🚗"}];
  final Set<String> _sel = {};

  @override void dispose() { _locCtrl.dispose(); _extraCtrl.dispose(); super.dispose(); }
  String get _datesText { if (_dates == null) return "Select dates"; final s = _dates!.start; final e = _dates!.end; return "${_m(s.month)} ${s.day} – ${_m(e.month)} ${e.day} (${e.difference(s).inDays + 1}d)"; }
  String _m(int m) => ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"][m-1];

  Future<void> _pickDates() async {
    final p = await showDateRangePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 730)),
      initialDateRange: _dates ?? DateTimeRange(start: DateTime.now().add(const Duration(days: 1)), end: DateTime.now().add(const Duration(days: 4))),
      builder: (ctx, child) => Theme(data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: Color(0xFF009688), onPrimary: Colors.white, surface: Color(0xFF101827))), child: child!));
    if (p != null) setState(() => _dates = p);
  }

  void _submit() {
    if (_locCtrl.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Enter a destination"), backgroundColor: Color(0xFF009688))); return; }
    widget.onStart(loc: _locCtrl.text.trim(), dates: _dates != null ? _datesText : "flexible dates", pax: _pax, budget: _budget, interests: _sel.toList(), extra: _extraCtrl.text.trim());
  }

  @override Widget build(BuildContext context) {
    const Color brand = Color(0xFF009688);
    const Color bg = Color(0xFF0B1220);
    const Color card = Color(0xFF101827);
    return Dialog(backgroundColor: Colors.transparent, insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      child: Container(constraints: const BoxConstraints(maxWidth: 500), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.withOpacity(0.07))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(padding: const EdgeInsets.fromLTRB(20, 18, 14, 18), decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF004D40), Color(0xFF009688)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
            child: Row(children: [const Icon(Icons.map_rounded, color: Colors.white, size: 20), const SizedBox(width: 8), const Expanded(child: Text("Plan Your Trip", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700))),
              GestureDetector(onTap: () => Navigator.pop(context), child: Container(width: 28, height: 28, decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(7)), child: const Icon(Icons.close, color: Colors.white, size: 14)))])),
          Flexible(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _lbl("📍 Destination"), const SizedBox(height: 7),
            Container(decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.07))), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: TextField(controller: _locCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: const InputDecoration(border: InputBorder.none, hintText: "e.g. Ooty, Kodaikanal, Munnar...", hintStyle: TextStyle(color: Colors.white30, fontSize: 13), isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 12)))),
            const SizedBox(height: 14),
            _lbl("📅 Dates"), const SizedBox(height: 7),
            GestureDetector(onTap: _pickDates, child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13), decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12), border: Border.all(color: _dates != null ? brand.withOpacity(0.5) : Colors.white.withOpacity(0.07))),
              child: Row(children: [Icon(Icons.calendar_today_rounded, color: _dates != null ? brand : Colors.white30, size: 15), const SizedBox(width: 8), Text(_datesText, style: TextStyle(color: _dates != null ? Colors.white : Colors.white38, fontSize: 13))]))),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl("👥 Travelers"), const SizedBox(height: 7),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.07))),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    GestureDetector(onTap: () { if (_pax > 1) setState(() => _pax--); }, child: Container(width: 28, height: 28, decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), borderRadius: BorderRadius.circular(7)), child: const Icon(Icons.remove, color: Colors.white60, size: 14))),
                    Text("$_pax", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    GestureDetector(onTap: () => setState(() => _pax++), child: Container(width: 28, height: 28, decoration: BoxDecoration(color: brand.withOpacity(0.2), borderRadius: BorderRadius.circular(7)), child: const Icon(Icons.add, color: brand, size: 14))),
                  ]))])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl("💰 Budget"), const SizedBox(height: 7),
                Container(padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.07))),
                  child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: _budget, dropdownColor: card, iconEnabledColor: Colors.white38, style: const TextStyle(color: Colors.white, fontSize: 13), isExpanded: true, items: _budgets.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(), onChanged: (v) => setState(() => _budget = v!))))])),
            ]),
            const SizedBox(height: 14),
            _lbl("✨ Interests"), const SizedBox(height: 8),
            Wrap(spacing: 7, runSpacing: 7, children: _interests.map((item) {
              final l = item["l"]!; final sel = _sel.contains(l);
              return GestureDetector(onTap: () => setState(() { if (sel) _sel.remove(l); else _sel.add(l); }),
                child: AnimatedContainer(duration: const Duration(milliseconds: 150), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: sel ? brand.withOpacity(0.2) : card, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? brand : Colors.white.withOpacity(0.08), width: sel ? 1.5 : 1)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [Text(item["e"]!, style: const TextStyle(fontSize: 13)), const SizedBox(width: 5), Text(l, style: TextStyle(color: sel ? brand : Colors.white60, fontSize: 11, fontWeight: sel ? FontWeight.w600 : FontWeight.w400))])));
            }).toList()),
            const SizedBox(height: 14),
            _lbl("💬 Anything else? (optional)"), const SizedBox(height: 7),
            Container(decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.07))), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: TextField(controller: _extraCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: const InputDecoration(border: InputBorder.none, hintText: "e.g. honeymoon, photography, first time...", hintStyle: TextStyle(color: Colors.white30, fontSize: 12), isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 11)))),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: brand, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0), onPressed: _submit,
              icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 17), label: const Text("Start Planning", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)))),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, height: 42, child: TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.white38, fontSize: 13)))),
          ]))),
        ]),
      ),
    );
  }
  Widget _lbl(String t) => Text(t, style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.w500));
}

// ─────────────────────────────────────────────
//  Typing dots
// ─────────────────────────────────────────────
class _TypingDots extends StatefulWidget { @override State<_TypingDots> createState() => _TypingDotsState(); }
class _TypingDotsState extends State<_TypingDots> with TickerProviderStateMixin {
  late List<AnimationController> _c;
  late List<Animation<double>> _a;
  @override void initState() { super.initState(); _c = List.generate(3, (i) => AnimationController(vsync: this, duration: const Duration(milliseconds: 500))); _a = _c.map((c) => Tween<double>(begin: 0, end: -5).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut))).toList(); for (var i = 0; i < 3; i++) { Future.delayed(Duration(milliseconds: i * 160), () { if (mounted) _c[i].repeat(reverse: true); }); } }
  @override void dispose() { for (final c in _c) c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: List.generate(3, (i) => AnimatedBuilder(animation: _a[i], builder: (_, child) => Transform.translate(offset: Offset(0, _a[i].value), child: child), child: Container(width: 6, height: 6, margin: const EdgeInsets.symmetric(horizontal: 3), decoration: const BoxDecoration(color: Color(0xFF009688), shape: BoxShape.circle)))));
}