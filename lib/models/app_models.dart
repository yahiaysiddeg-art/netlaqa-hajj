/// Core immutable domain models for Netlaqa fi Al-Hajj.
/// All models expose JSON serialization so they can be persisted in offline
/// storage (Hive / SQLite / SharedPreferences) and synced over weak links.
class GeoPoint {
  const GeoPoint({required this.lat, required this.lng});

  final double lat;
  final double lng;

  Map<String, Object?> toJson() => {'lat': lat, 'lng': lng};

  factory GeoPoint.fromJson(Map<String, Object?> json) => GeoPoint(
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
  );
}

enum ConnectionChannel { network, bluetoothMesh, smsFallback, cachedOffline }

extension ConnectionChannelLabel on ConnectionChannel {
  String get labelAr => switch (this) {
    ConnectionChannel.network => 'شبكة خفيفة',
    ConnectionChannel.bluetoothMesh => 'بلوتوث قريب',
    ConnectionChannel.smsFallback => 'SMS احتياطي',
    ConnectionChannel.cachedOffline => 'آخر موقع محفوظ',
  };
}

class MeetingPoint {
  const MeetingPoint({
    required this.id,
    required this.title,
    required this.landmark,
    required this.scheduledTime,
    required this.photoHint,
    required this.note,
    required this.location,
    required this.createdBy,
    this.localPhotoPath,
    this.pendingSync = false,
  });

  final String id;
  final String title;
  final String landmark;
  final String scheduledTime;
  final String photoHint;
  final String note;
  final GeoPoint location;
  final String createdBy;
  final String? localPhotoPath;
  final bool pendingSync;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'landmark': landmark,
    'scheduledTime': scheduledTime,
    'photoHint': photoHint,
    'note': note,
    'location': location.toJson(),
    'createdBy': createdBy,
    'localPhotoPath': localPhotoPath,
    'pendingSync': pendingSync,
  };

  factory MeetingPoint.fromJson(Map<String, Object?> json) => MeetingPoint(
    id: json['id'] as String,
    title: json['title'] as String,
    landmark: json['landmark'] as String,
    scheduledTime: json['scheduledTime'] as String,
    photoHint: json['photoHint'] as String,
    note: json['note'] as String,
    location: GeoPoint.fromJson(json['location']! as Map<String, Object?>),
    createdBy: json['createdBy'] as String,
    localPhotoPath: json['localPhotoPath'] as String?,
    pendingSync: (json['pendingSync'] as bool?) ?? false,
  );
}

enum ShelterType { tent, hotel }

class SavedShelter {
  const SavedShelter({
    required this.id,
    required this.type,
    required this.name,
    required this.campOrDistrict,
    required this.doorOrRoom,
    required this.photoHint,
    required this.location,
    this.localPhotoPath,
  });

  final String id;
  final ShelterType type;
  final String name;
  final String campOrDistrict;
  final String doorOrRoom;
  final String photoHint;
  final GeoPoint location;
  final String? localPhotoPath;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'name': name,
    'campOrDistrict': campOrDistrict,
    'doorOrRoom': doorOrRoom,
    'photoHint': photoHint,
    'location': location.toJson(),
    'localPhotoPath': localPhotoPath,
  };

  factory SavedShelter.fromJson(Map<String, Object?> json) => SavedShelter(
    id: json['id'] as String,
    type: ShelterType.values.byName(json['type'] as String),
    name: json['name'] as String,
    campOrDistrict: json['campOrDistrict'] as String,
    doorOrRoom: json['doorOrRoom'] as String,
    photoHint: json['photoHint'] as String,
    location: GeoPoint.fromJson(json['location']! as Map<String, Object?>),
    localPhotoPath: json['localPhotoPath'] as String?,
  );
}

class CompanionMember {
  const CompanionMember({
    required this.id,
    required this.name,
    required this.statusLabel,
    required this.location,
    required this.batteryPercent,
    required this.lastSeenLabel,
    required this.channel,
  });

  final String id;
  final String name;
  final String statusLabel;
  final GeoPoint location;
  final int batteryPercent;
  final String lastSeenLabel;
  final ConnectionChannel channel;

  CompanionMember copyWith({
    String? statusLabel,
    String? lastSeenLabel,
    ConnectionChannel? channel,
  }) {
    return CompanionMember(
      id: id,
      name: name,
      statusLabel: statusLabel ?? this.statusLabel,
      location: location,
      batteryPercent: batteryPercent,
      lastSeenLabel: lastSeenLabel ?? this.lastSeenLabel,
      channel: channel ?? this.channel,
    );
  }
}

enum AlertKind { prayer, campaignMovement, checkIn, emergency }

class HajjAlert {
  const HajjAlert({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.timeLabel,
    this.queuedOffline = false,
  });

  final String id;
  final AlertKind kind;
  final String title;
  final String body;
  final String timeLabel;
  final bool queuedOffline;
}

class RadarTarget {
  const RadarTarget({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.location,
    required this.categoryLabel,
  });

  final String id;
  final String label;
  final String subtitle;
  final GeoPoint location;
  final String categoryLabel;
}

class EmergencyProfile {
  const EmergencyProfile({
    required this.fullName,
    required this.ageYears,
    required this.bloodType,
    required this.campaignName,
    required this.tentNumber,
    required this.hotelName,
    required this.companionPhone,
    required this.medicalNote,
  });

  final String fullName;
  final int ageYears;
  final String bloodType;
  final String campaignName;
  final String tentNumber;
  final String hotelName;
  final String companionPhone;
  final String medicalNote;
}

enum HelpCardLanguage { ar, en, ur, id, fr, tr }

class HelpCardCopy {
  const HelpCardCopy({
    required this.chipLabel,
    required this.isRtl,
    required this.title,
    required this.subtitle,
    required this.nameLabel,
    required this.bloodLabel,
    required this.campaignLabel,
    required this.hotelLabel,
    required this.phoneLabel,
    required this.medicalLabel,
    required this.callButton,
  });

  final String chipLabel;
  final bool isRtl;
  final String title;
  final String subtitle;
  final String nameLabel;
  final String bloodLabel;
  final String campaignLabel;
  final String hotelLabel;
  final String phoneLabel;
  final String medicalLabel;
  final String callButton;
}

const Map<HelpCardLanguage, HelpCardCopy> kHelpCardTranslations = {
  HelpCardLanguage.ar: HelpCardCopy(
    chipLabel: 'العربية',
    isRtl: true,
    title: 'أحتاج مساعدة — حاج تائه',
    subtitle: 'أرجو مساعدتي للوصول إلى حملتي أو الاتصال بمرافقي:',
    nameLabel: 'الاسم الكامل',
    bloodLabel: 'فصيلة الدم',
    campaignLabel: 'الحملة والخيمة',
    hotelLabel: 'الفندق والغرفة',
    phoneLabel: 'هاتف المرافق',
    medicalLabel: 'ملاحظة طبية',
    callButton: 'اتصال فوري بالمرافق',
  ),
  HelpCardLanguage.en: HelpCardCopy(
    chipLabel: 'English',
    isRtl: false,
    title: 'I Need Help — Lost Pilgrim',
    subtitle: 'Please help me reach my camp or call my companion:',
    nameLabel: 'Full Name',
    bloodLabel: 'Blood Type',
    campaignLabel: 'Campaign & Tent',
    hotelLabel: 'Hotel & Room',
    phoneLabel: 'Companion Phone',
    medicalLabel: 'Medical Note',
    callButton: 'Call Companion Now',
  ),
  HelpCardLanguage.ur: HelpCardCopy(
    chipLabel: 'اردو',
    isRtl: true,
    title: 'مجھے مدد چاہیے — گمشدہ حاجی',
    subtitle: 'براہ کرم میرے کیمپ تک پہنچنے یا ساتھی سے رابطہ کرنے میں مدد کریں:',
    nameLabel: 'مکمل نام',
    bloodLabel: 'بلڈ گروپ',
    campaignLabel: 'کیمپ اور خیمہ',
    hotelLabel: 'ہوٹل اور کمرہ',
    phoneLabel: 'ساتھی کا نمبر',
    medicalLabel: 'طبی نوٹ',
    callButton: 'فوری کال کریں',
  ),
  HelpCardLanguage.id: HelpCardCopy(
    chipLabel: 'Indonesia',
    isRtl: false,
    title: 'Saya Butuh Bantuan — Jamaah Tersesat',
    subtitle: 'Mohon bantu saya ke tenda atau hubungi pendamping saya:',
    nameLabel: 'Nama Lengkap',
    bloodLabel: 'Golongan Darah',
    campaignLabel: 'Kafilah & Tenda',
    hotelLabel: 'Hotel & Kamar',
    phoneLabel: 'Telepon Pendamping',
    medicalLabel: 'Catatan Medis',
    callButton: 'Hubungi Pendamping',
  ),
  HelpCardLanguage.fr: HelpCardCopy(
    chipLabel: 'Français',
    isRtl: false,
    title: 'J’ai besoin d’aide — Pèlerin égaré',
    subtitle: 'Veuillez m’aider à rejoindre mon camp ou appeler mon proche :',
    nameLabel: 'Nom complet',
    bloodLabel: 'Groupe sanguin',
    campaignLabel: 'Groupe et tente',
    hotelLabel: 'Hôtel et chambre',
    phoneLabel: 'Téléphone',
    medicalLabel: 'Note médicale',
    callButton: 'Appeler le proche',
  ),
  HelpCardLanguage.tr: HelpCardCopy(
    chipLabel: 'Türkçe',
    isRtl: false,
    title: 'Yardıma İhtiyacım Var — Kayıp Hacı',
    subtitle: 'Lütfen çadırıma ulaşmama veya refakatçimi aramama yardım edin:',
    nameLabel: 'Ad Soyad',
    bloodLabel: 'Kan Grubu',
    campaignLabel: 'Kafile ve Çadır',
    hotelLabel: 'Otel ve Oda',
    phoneLabel: 'Refakatçi Telefonu',
    medicalLabel: 'Tıbbi Not',
    callButton: 'Refakatçiyi Ara',
  ),
};
