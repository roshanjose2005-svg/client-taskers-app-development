import 'selected_location.dart';
import 'service_models.dart';

class BookingDraft {
  const BookingDraft({
    required this.serviceName,
    this.categoryTitle = 'Service',
    required this.tasker,
    required this.serviceAddress,
    this.addressLabel = 'Home',
    required this.scheduledDate,
    required this.timeSlot,
    this.phoneNumber = '',
    this.notes = '',
    this.attachedPhotos = const [],
    this.estimatedHours = 1,
    this.convenienceFee = 49,
    this.platformFee = 20,
    this.discount = 0,
  });

  final String serviceName;
  final String categoryTitle;
  final TaskerProfile tasker;
  final SelectedLocation serviceAddress;
  final String addressLabel;
  final DateTime scheduledDate;
  final String timeSlot;
  final String phoneNumber;
  final String notes;
  final List<String> attachedPhotos;
  final int estimatedHours;
  final int convenienceFee;
  final int platformFee;
  final int discount;

  int get serviceCharge => tasker.hourlyRate * estimatedHours;

  int get estimatedTotal {
    final total = serviceCharge + convenienceFee + platformFee - discount;
    return total < 0 ? 0 : total;
  }

  static const SelectedLocation defaultServiceAddress = SelectedLocation(
    latitude: 9.9312,
    longitude: 76.2673,
    title: 'MG Road, Kochi',
    address: 'Near South Indian Bank, Panampilly Nagar, Kochi, Kerala - 682036',
  );

  BookingDraft copyWith({
    String? serviceName,
    String? categoryTitle,
    TaskerProfile? tasker,
    SelectedLocation? serviceAddress,
    String? addressLabel,
    DateTime? scheduledDate,
    String? timeSlot,
    String? phoneNumber,
    String? notes,
    List<String>? attachedPhotos,
    int? estimatedHours,
    int? convenienceFee,
    int? platformFee,
    int? discount,
  }) {
    return BookingDraft(
      serviceName: serviceName ?? this.serviceName,
      categoryTitle: categoryTitle ?? this.categoryTitle,
      tasker: tasker ?? this.tasker,
      serviceAddress: serviceAddress ?? this.serviceAddress,
      addressLabel: addressLabel ?? this.addressLabel,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      timeSlot: timeSlot ?? this.timeSlot,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      notes: notes ?? this.notes,
      attachedPhotos: attachedPhotos ?? this.attachedPhotos,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      convenienceFee: convenienceFee ?? this.convenienceFee,
      platformFee: platformFee ?? this.platformFee,
      discount: discount ?? this.discount,
    );
  }
}
