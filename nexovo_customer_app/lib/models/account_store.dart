import 'package:flutter/foundation.dart';

class UserProfileData {
  const UserProfileData({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.addressLine1,
    required this.addressLine2,
    required this.locationLabel,
    required this.avatarAsset,
  });

  final String fullName;
  final String email;
  final String phone;
  final String addressLine1;
  final String addressLine2;
  final String locationLabel;
  final String avatarAsset;

  UserProfileData copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? addressLine1,
    String? addressLine2,
    String? locationLabel,
    String? avatarAsset,
  }) {
    return UserProfileData(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      locationLabel: locationLabel ?? this.locationLabel,
      avatarAsset: avatarAsset ?? this.avatarAsset,
    );
  }
}

class ProfileStore extends ChangeNotifier {
  ProfileStore._();

  static final ProfileStore instance = ProfileStore._();

  UserProfileData _profile = const UserProfileData(
    fullName: 'John Mathew',
    email: 'johnmathew@gmail.com',
    phone: '+91 9876543219',
    addressLine1: 'MG Road, Near South Indian Bank',
    addressLine2: 'Panampilly Nagar, Kochi, Kerala - 682036',
    locationLabel: 'Kannur, Kerala',
    avatarAsset: 'assets/images/tasker_thomas.png',
  );

  UserProfileData get profile => _profile;

  void updateProfile({
    required String fullName,
    required String email,
    required String phone,
    required String addressLine1,
    required String addressLine2,
    String? avatarAsset,
  }) {
    _profile = _profile.copyWith(
      fullName: fullName.trim().isEmpty ? _profile.fullName : fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      addressLine1: addressLine1.trim(),
      addressLine2: addressLine2.trim(),
      avatarAsset: avatarAsset ?? _profile.avatarAsset,
    );
    notifyListeners();
  }

  void updateAvatar(String avatarAsset) {
    _profile = _profile.copyWith(avatarAsset: avatarAsset);
    notifyListeners();
  }
}

class SavedAddressItem {
  const SavedAddressItem({
    required this.id,
    required this.label,
    required this.addressLine1,
    required this.addressLine2,
    required this.phone,
    this.isDefault = false,
    this.latitude = 9.9312,
    this.longitude = 76.2673,
  });

  final String id;
  final String label;
  final String addressLine1;
  final String addressLine2;
  final String phone;
  final bool isDefault;
  final double latitude;
  final double longitude;

  String get fullAddress {
    if (addressLine1.isEmpty) return addressLine2;
    if (addressLine2.isEmpty) return addressLine1;
    return '$addressLine1,\n$addressLine2';
  }

  SavedAddressItem copyWith({
    String? id,
    String? label,
    String? addressLine1,
    String? addressLine2,
    String? phone,
    bool? isDefault,
    double? latitude,
    double? longitude,
  }) {
    return SavedAddressItem(
      id: id ?? this.id,
      label: label ?? this.label,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      phone: phone ?? this.phone,
      isDefault: isDefault ?? this.isDefault,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

class SavedAddressesStore extends ChangeNotifier {
  SavedAddressesStore._() {
    _addresses.addAll(const [
      SavedAddressItem(
        id: 'addr_1',
        label: 'Home',
        addressLine1: 'MG Road, Near South Indian Bank',
        addressLine2: 'Panampilly Nagar, Kochi, Kerala - 682036',
        phone: '+91 9876543219',
        isDefault: true,
      ),
      SavedAddressItem(
        id: 'addr_2',
        label: 'Work',
        addressLine1: 'MG Road, Near South Indian Bank',
        addressLine2: 'Panampilly Nagar, Kochi, Kerala - 682036',
        phone: '+91 9876543219',
        isDefault: false,
      ),
    ]);
  }

  static final SavedAddressesStore instance = SavedAddressesStore._();

  final List<SavedAddressItem> _addresses = [];
  int _seq = 2;

  List<SavedAddressItem> get addresses => List.unmodifiable(_addresses);

  void setDefault(String id) {
    for (var i = 0; i < _addresses.length; i++) {
      _addresses[i] = _addresses[i].copyWith(isDefault: _addresses[i].id == id);
    }
    notifyListeners();
  }

  void addAddress({
    required String label,
    required String addressLine1,
    required String addressLine2,
    required String phone,
    double latitude = 9.9312,
    double longitude = 76.2673,
  }) {
    _seq += 1;
    _addresses.add(
      SavedAddressItem(
        id: 'addr_$_seq',
        label: label,
        addressLine1: addressLine1.trim(),
        addressLine2: addressLine2.trim(),
        phone: phone.trim(),
        isDefault: _addresses.isEmpty,
        latitude: latitude,
        longitude: longitude,
      ),
    );
    notifyListeners();
  }

  void updateAddress(SavedAddressItem updated) {
    final index = _addresses.indexWhere((a) => a.id == updated.id);
    if (index >= 0) {
      _addresses[index] = updated;
      notifyListeners();
    }
  }

  void deleteAddress(String id) {
    final wasDefault = _addresses.any((a) => a.id == id && a.isDefault);
    _addresses.removeWhere((a) => a.id == id);
    if (wasDefault && _addresses.isNotEmpty) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
    notifyListeners();
  }
}

class CustomerReviewItem {
  const CustomerReviewItem({
    required this.id,
    this.bookingId,
    required this.taskerName,
    required this.taskerRole,
    required this.avatarAsset,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });

  final String id;
  final String? bookingId;
  final String taskerName;
  final String taskerRole;
  final String avatarAsset;
  final int rating;
  final String comment;
  final String dateLabel;

  CustomerReviewItem copyWith({
    int? rating,
    String? comment,
  }) {
    return CustomerReviewItem(
      id: id,
      bookingId: bookingId,
      taskerName: taskerName,
      taskerRole: taskerRole,
      avatarAsset: avatarAsset,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      dateLabel: dateLabel,
    );
  }
}

class ReviewStore extends ChangeNotifier {
  ReviewStore._() {
    _reviews.addAll(const [
      CustomerReviewItem(
        id: 'crev_1',
        taskerName: 'John Thomas',
        taskerRole: 'AC Repair Expert',
        avatarAsset: 'assets/images/tasker_thomas.png',
        rating: 5,
        comment:
            'Excellent service! John arrived on time, quickly identified the issue, and repaired my AC perfectly. Highly professional and polite.',
        dateLabel: '21 July 2026 Tuesday',
      ),
      CustomerReviewItem(
        id: 'crev_2',
        taskerName: 'Jacob Jose',
        taskerRole: 'TV Repair Expert',
        avatarAsset: 'assets/images/tasker_john.png',
        rating: 5,
        comment:
            'Great experience! He explained the problem clearly and fixed my TV within a short time. Highly recommended.',
        dateLabel: '18 July 2026 Saturday',
      ),
    ]);
  }

  static final ReviewStore instance = ReviewStore._();

  final List<CustomerReviewItem> _reviews = [];
  int _seq = 2;

  List<CustomerReviewItem> get reviews => List.unmodifiable(_reviews);

  CustomerReviewItem? findByBookingId(String bookingId) {
    for (final r in _reviews) {
      if (r.bookingId == bookingId) return r;
    }
    return null;
  }

  void saveReview({
    String? existingReviewId,
    String? bookingId,
    required String taskerName,
    required String taskerRole,
    required String avatarAsset,
    required int rating,
    required String comment,
    required String dateLabel,
  }) {
    if (existingReviewId != null) {
      final index = _reviews.indexWhere((r) => r.id == existingReviewId);
      if (index >= 0) {
        _reviews[index] = _reviews[index].copyWith(
          rating: rating,
          comment: comment.trim(),
        );
        notifyListeners();
        return;
      }
    }

    if (bookingId != null) {
      final existingIdx = _reviews.indexWhere((r) => r.bookingId == bookingId);
      if (existingIdx >= 0) {
        _reviews[existingIdx] = _reviews[existingIdx].copyWith(
          rating: rating,
          comment: comment.trim(),
        );
        notifyListeners();
        return;
      }
    }

    _seq += 1;
    _reviews.insert(
      0,
      CustomerReviewItem(
        id: 'crev_$_seq',
        bookingId: bookingId,
        taskerName: taskerName,
        taskerRole: taskerRole,
        avatarAsset: avatarAsset,
        rating: rating,
        comment: comment.trim(),
        dateLabel: dateLabel,
      ),
    );
    notifyListeners();
  }

  void deleteReview(String id) {
    _reviews.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}

enum AppNotificationType { offer, confirmed, reminder }

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.type,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final AppNotificationType type;
  final bool isRead;

  AppNotificationItem copyWith({bool? isRead}) {
    return AppNotificationItem(
      id: id,
      title: title,
      body: body,
      timeAgo: timeAgo,
      type: type,
      isRead: isRead ?? this.isRead,
    );
  }
}

class NotificationStore extends ChangeNotifier {
  NotificationStore._() {
    _items.addAll(const [
      AppNotificationItem(
        id: 'not_1',
        title: 'Special Offer!',
        body: 'Get up to 30% OFF on Home Cleaning this weekend.',
        timeAgo: '2 min ago',
        type: AppNotificationType.offer,
        isRead: false,
      ),
      AppNotificationItem(
        id: 'not_2',
        title: 'Booking Confirmed',
        body:
            "Booking Confirmed! We'll notify you when the tasker accepts your request.",
        timeAgo: '12 min ago',
        type: AppNotificationType.confirmed,
        isRead: false,
      ),
      AppNotificationItem(
        id: 'not_3',
        title: 'Booking Reminder',
        body: 'AC servicing is scheduled for tomorrow at 10:00 AM.',
        timeAgo: '30 min ago',
        type: AppNotificationType.reminder,
        isRead: true,
      ),
    ]);
  }

  static final NotificationStore instance = NotificationStore._();

  final List<AppNotificationItem> _items = [];

  bool pushNotifications = true;
  bool bookingUpdates = false;
  bool offersPromotions = true;
  bool messages = false;
  bool taskReminders = true;
  bool newServices = false;

  List<AppNotificationItem> get items => List.unmodifiable(_items);

  void markAsRead(String id) {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx >= 0 && !_items[idx].isRead) {
      _items[idx] = _items[idx].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void setSetting(String key, bool value) {
    switch (key) {
      case 'push':
        pushNotifications = value;
        break;
      case 'booking':
        bookingUpdates = value;
        break;
      case 'offers':
        offersPromotions = value;
        break;
      case 'messages':
        messages = value;
        break;
      case 'reminders':
        taskReminders = value;
        break;
      case 'services':
        newServices = value;
        break;
    }
    notifyListeners();
  }
}
