import 'package:flutter/foundation.dart';

import 'booking_draft.dart';
import 'service_models.dart';

enum BookingStatus {
  confirmed,
  taskerAssigned,
  onTheWay,
  serviceStarted,
  completed,
  pending,
  cancelled,
}

class BookingTimelineStep {
  const BookingTimelineStep({
    required this.title,
    required this.date,
    required this.time,
  });

  final String title;
  final String date;
  final String time;
}

class BookingRecord {
  BookingRecord({
    required this.id,
    required this.serviceId,
    required this.draft,
    required this.paymentMethod,
    required this.amountPaid,
    this.status = BookingStatus.confirmed,
    this.currentStepIndex = 2,
    required this.timelineSteps,
    this.cancellationReason,
    this.cancellationNote,
    this.userRating,
    this.userReview,
  });

  final String id;
  final String serviceId;
  final BookingDraft draft;
  final String paymentMethod;
  final int amountPaid;
  BookingStatus status;
  int currentStepIndex;
  final List<BookingTimelineStep> timelineSteps;
  String? cancellationReason;
  String? cancellationNote;
  int? userRating;
  String? userReview;

  bool get isCancelled => status == BookingStatus.cancelled;
  bool get isCompleted => status == BookingStatus.completed;
  bool get isScheduled => status == BookingStatus.pending;
  bool get isActive =>
      status == BookingStatus.confirmed ||
      status == BookingStatus.taskerAssigned ||
      status == BookingStatus.onTheWay ||
      status == BookingStatus.serviceStarted;

  String get statusLabel {
    switch (status) {
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.taskerAssigned:
        return 'Assigned';
      case BookingStatus.onTheWay:
        return 'On the Way';
      case BookingStatus.serviceStarted:
        return 'In Progress';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class BookingStore extends ChangeNotifier {
  BookingStore._() {
    _seedInitialBookings();
  }

  static final BookingStore instance = BookingStore._();

  final List<BookingRecord> _bookings = [];
  int _sequence = 234567;

  List<BookingRecord> get allBookings => List.unmodifiable(_bookings);

  List<BookingRecord> get activeBookings =>
      _bookings.where((b) => b.isActive).toList();

  List<BookingRecord> get scheduledBookings =>
      _bookings.where((b) => b.isScheduled).toList();

  List<BookingRecord> get completedBookings =>
      _bookings.where((b) => b.isCompleted).toList();

  BookingRecord? getById(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  static String formatShortSlashDate(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    return '$dd/$mm/${date.year}';
  }

  static String formatCommaDate(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    return '$dd,$mm,${date.year}';
  }

  static String formatFullDisplayDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}, ${weekdays[date.weekday - 1]}';
  }

  List<BookingTimelineStep> _buildTimelineForDate(
    DateTime date,
    String timeSlot,
  ) {
    final slashDate = formatShortSlashDate(date);
    return [
      BookingTimelineStep(
        title: 'Booking Confirmed',
        date: slashDate,
        time: '10:00 AM',
      ),
      BookingTimelineStep(
        title: 'Tasker Assigned',
        date: slashDate,
        time: '11:00 AM',
      ),
      BookingTimelineStep(
        title: 'On the Way',
        date: slashDate,
        time: timeSlot,
      ),
      BookingTimelineStep(
        title: 'Service Started',
        date: slashDate,
        time: '02:00 PM',
      ),
      BookingTimelineStep(
        title: 'Service Completed',
        date: slashDate,
        time: '03:00 PM',
      ),
    ];
  }

  BookingRecord createBooking({
    required BookingDraft draft,
    required String paymentMethod,
    required int amountPaid,
  }) {
    _sequence += 1;
    final id = 'BK$_sequence';
    final serviceId = '#SRV${12345 + (_sequence - 234567)}';

    final record = BookingRecord(
      id: id,
      serviceId: serviceId,
      draft: draft,
      paymentMethod: paymentMethod,
      amountPaid: amountPaid,
      status: BookingStatus.confirmed,
      currentStepIndex: 2,
      timelineSteps: _buildTimelineForDate(draft.scheduledDate, draft.timeSlot),
    );

    _bookings.insert(0, record);
    notifyListeners();
    return record;
  }

  void cancelBooking(
    String bookingId, {
    required String reason,
    String? note,
  }) {
    final record = getById(bookingId);
    if (record == null) return;
    record.status = BookingStatus.cancelled;
    record.cancellationReason = reason;
    record.cancellationNote = note;
    notifyListeners();
  }

  void submitReview(
    String bookingId, {
    required int rating,
    required String review,
  }) {
    final record = getById(bookingId);
    if (record == null) return;
    record.userRating = rating;
    record.userReview = review;
    notifyListeners();
  }

  void _seedInitialBookings() {
    final vimal = TaskerProfile(
      id: 'tasker_3',
      name: 'Vimal Kumar',
      role: 'AC Repair Expert',
      rating: 4.9,
      reviewCount: 175,
      hourlyRate: 499,
      avatarAsset: 'assets/images/tasker_vimal.png',
      jobsCompleted: 380,
      experienceYears: 4,
    );

    final hareesh = TaskerProfile(
      id: 'tasker_ram',
      name: 'Hareesh Kumar',
      role: 'AC Repair Expert',
      rating: 4.9,
      reviewCount: 140,
      hourlyRate: 499,
      avatarAsset: 'assets/images/tasker_ram.png',
      jobsCompleted: 290,
      experienceYears: 4,
    );

    final arun = TaskerProfile(
      id: 'tasker_1',
      name: 'Arun Kumar',
      role: 'Home Cleaning Expert',
      rating: 4.9,
      reviewCount: 248,
      hourlyRate: 499,
      avatarAsset: 'assets/images/tasker_arun.png',
      jobsCompleted: 520,
      experienceYears: 6,
    );

    _bookings.addAll([
      // Active tab (Confirmed / On the Way)
      BookingRecord(
        id: 'BK234567',
        serviceId: '#SRV12345',
        draft: BookingDraft(
          serviceName: 'AC Repair',
          categoryTitle: 'Appliance Repair',
          tasker: vimal,
          serviceAddress: BookingDraft.defaultServiceAddress,
          scheduledDate: DateTime(2026, 11, 11),
          timeSlot: '10:00 AM',
        ),
        paymentMethod: 'UPI (Google Pay)',
        amountPaid: 568,
        status: BookingStatus.confirmed,
        currentStepIndex: 2,
        timelineSteps: _buildTimelineForDate(
          DateTime(2026, 2, 22),
          '01:00 PM',
        ),
      ),
      BookingRecord(
        id: 'BK234566',
        serviceId: '#SRV12344',
        draft: BookingDraft(
          serviceName: 'Cleaning',
          categoryTitle: 'Cleaning',
          tasker: arun,
          serviceAddress: BookingDraft.defaultServiceAddress,
          scheduledDate: DateTime(2026, 2, 22),
          timeSlot: '01:00 PM',
        ),
        paymentMethod: 'UPI (PhonePe)',
        amountPaid: 968,
        status: BookingStatus.onTheWay,
        currentStepIndex: 2,
        timelineSteps: _buildTimelineForDate(
          DateTime(2026, 2, 22),
          '01:00 PM',
        ),
      ),
      // Scheduled tab (Pending / Upcoming)
      BookingRecord(
        id: 'BK234565',
        serviceId: '#SRV12345',
        draft: BookingDraft(
          serviceName: 'AC Repair',
          categoryTitle: 'Appliance Repair',
          tasker: hareesh,
          serviceAddress: BookingDraft.defaultServiceAddress,
          scheduledDate: DateTime(2026, 11, 12),
          timeSlot: '11:00 AM',
        ),
        paymentMethod: 'UPI (Paytm)',
        amountPaid: 568,
        status: BookingStatus.pending,
        currentStepIndex: 1,
        timelineSteps: _buildTimelineForDate(
          DateTime(2026, 11, 12),
          '11:00 AM',
        ),
      ),
      // Completed tab
      BookingRecord(
        id: 'BK234560',
        serviceId: '#SRV12345',
        draft: BookingDraft(
          serviceName: 'AC Repair',
          categoryTitle: 'Appliance Repair',
          tasker: vimal,
          serviceAddress: BookingDraft.defaultServiceAddress,
          scheduledDate: DateTime(2026, 10, 11),
          timeSlot: '10:00 AM',
          estimatedHours: 3,
        ),
        paymentMethod: 'UPI (Google Pay)',
        amountPaid: 1500,
        status: BookingStatus.completed,
        currentStepIndex: 4,
        timelineSteps: _buildTimelineForDate(
          DateTime(2026, 10, 11),
          '10:00 AM',
        ),
      ),
      BookingRecord(
        id: 'BK234559',
        serviceId: '#SRV12345',
        draft: BookingDraft(
          serviceName: 'AC Repair',
          categoryTitle: 'Appliance Repair',
          tasker: hareesh,
          serviceAddress: BookingDraft.defaultServiceAddress,
          scheduledDate: DateTime(2026, 10, 18),
          timeSlot: '10:00 AM',
          estimatedHours: 2,
        ),
        paymentMethod: 'Credit / Debit Card',
        amountPaid: 1250,
        status: BookingStatus.completed,
        currentStepIndex: 4,
        timelineSteps: _buildTimelineForDate(
          DateTime(2026, 10, 18),
          '10:00 AM',
        ),
      ),
    ]);
  }
}

class SavedTaskersStore extends ChangeNotifier {
  SavedTaskersStore._() {
    _seedDefaults();
  }

  static final SavedTaskersStore instance = SavedTaskersStore._();

  final List<TaskerProfile> _savedTaskers = [];

  List<TaskerProfile> get savedTaskers => List.unmodifiable(_savedTaskers);

  bool isSaved(String id) => _savedTaskers.any((t) => t.id == id);

  void toggleSaved(TaskerProfile tasker) {
    final index = _savedTaskers.indexWhere((t) => t.id == tasker.id);
    if (index >= 0) {
      _savedTaskers.removeAt(index);
      tasker.isSaved = false;
    } else {
      tasker.isSaved = true;
      _savedTaskers.insert(0, tasker);
    }
    notifyListeners();
  }

  void addSaved(TaskerProfile tasker) {
    if (!isSaved(tasker.id)) {
      tasker.isSaved = true;
      _savedTaskers.insert(0, tasker);
      notifyListeners();
    }
  }

  void removeSaved(String id) {
    _savedTaskers.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void _seedDefaults() {
    _savedTaskers.addAll([
      TaskerProfile(
        id: 'tasker_2',
        name: 'John KJ',
        role: 'AC Repair Expert',
        rating: 4.9,
        reviewCount: 192,
        hourlyRate: 499,
        avatarAsset: 'assets/images/tasker_john.png',
        jobsCompleted: 430,
        experienceYears: 5,
        isSaved: true,
      ),
      TaskerProfile(
        id: 'tasker_5',
        name: 'Mathew',
        role: 'AC Repair Expert',
        rating: 4.9,
        reviewCount: 310,
        hourlyRate: 499,
        avatarAsset: 'assets/images/tasker_thomas.png',
        jobsCompleted: 610,
        experienceYears: 7,
        isSaved: true,
      ),
      TaskerProfile(
        id: 'tasker_3',
        name: 'Vimal K M',
        role: 'AC Repair Expert',
        rating: 4.9,
        reviewCount: 175,
        hourlyRate: 499,
        avatarAsset: 'assets/images/tasker_vimal.png',
        jobsCompleted: 380,
        experienceYears: 4,
        isSaved: true,
      ),
    ]);
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isFromCustomer,
    required this.timeLabel,
    this.isRead = true,
  });

  final String id;
  final String text;
  final bool isFromCustomer;
  final String timeLabel;
  final bool isRead;
}

class ChatStore extends ChangeNotifier {
  ChatStore._();

  static final ChatStore instance = ChatStore._();

  final Map<String, List<ChatMessage>> _threads = {};

  List<ChatMessage> messagesForTasker(String taskerId, {String? serviceName}) {
    return List.unmodifiable(
      _threads.putIfAbsent(
        taskerId,
        () => _defaultSeedMessages(serviceName ?? 'deep cleaning'),
      ),
    );
  }

  void sendMessage(String taskerId, String text, {bool isFromCustomer = true}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final list = _threads.putIfAbsent(
      taskerId,
      () => _defaultSeedMessages('service'),
    );
    final now = DateTime.now();
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final timeStr = '$hour12:$minute $period';

    list.add(
      ChatMessage(
        id: '${now.microsecondsSinceEpoch}',
        text: trimmed,
        isFromCustomer: isFromCustomer,
        timeLabel: timeStr,
        isRead: true,
      ),
    );
    notifyListeners();
  }

  void clearThread(String taskerId) {
    _threads[taskerId] = [];
    notifyListeners();
  }

  List<ChatMessage> _defaultSeedMessages(String serviceName) {
    return const [
      ChatMessage(
        id: 'm1',
        text:
            "Hi, I'm looking for a deep cleaning service for my 2BHK apartment this weekend. Are you available?",
        isFromCustomer: true,
        timeLabel: '10:20 AM',
      ),
      ChatMessage(
        id: 'm2',
        text:
            'Hello! yes, I have a slot open this Saturday morning at 9:00Am. Could you let me know if you have any pets.',
        isFromCustomer: false,
        timeLabel: '10:20 AM',
      ),
      ChatMessage(
        id: 'm3',
        text:
            'No pets, but I definitely need the balcony cleaned. Also, do you bring your own cleaning materials?',
        isFromCustomer: true,
        timeLabel: '10:20 AM',
      ),
      ChatMessage(
        id: 'm4',
        text: "I bring my own equipment. You don't need to provide anything.",
        isFromCustomer: false,
        timeLabel: '10:20 AM',
      ),
      ChatMessage(
        id: 'm5',
        text: 'Thanks for the details.',
        isFromCustomer: true,
        timeLabel: '10:20 AM',
      ),
      ChatMessage(
        id: 'm6',
        text: 'Okay, see you then!',
        isFromCustomer: false,
        timeLabel: '10:20 AM',
      ),
      ChatMessage(
        id: 'm7',
        text: 'See you!',
        isFromCustomer: true,
        timeLabel: '10:20 AM',
      ),
    ];
  }
}
