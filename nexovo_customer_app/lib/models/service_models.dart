import 'package:flutter/material.dart';

class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.title,
    required this.icon,
    this.startingPrice = 299,
  });

  final String id;
  final String title;
  final IconData icon;
  final int startingPrice;
}

class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.title,
    required this.iconAsset,
    required this.fallbackIcon,
    required this.services,
  });

  final String id;
  final String title;
  final String iconAsset;
  final IconData fallbackIcon;
  final List<ServiceItem> services;
}

class TaskerReview {
  const TaskerReview({
    required this.id,
    required this.reviewerName,
    required this.avatarAsset,
    required this.rating,
    required this.comment,
  });

  final String id;
  final String reviewerName;
  final String avatarAsset;
  final double rating;
  final String comment;
}

class TaskerProfile {
  TaskerProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.rating,
    required this.reviewCount,
    required this.hourlyRate,
    required this.avatarAsset,
    this.isVerified = true,
    this.location = 'MG Road, Kochi',
    this.jobsCompleted = 520,
    this.experienceYears = 6,
    this.about =
        'Experienced in home and deep cleaning for residential and commercial spaces. Committed to providing thorough cleaning, high quality workmanship, and reliable on-time service.',
    this.isSaved = false,
    this.portfolioAssets = const [
      'assets/images/portfolio_wood_1.png',
      'assets/images/portfolio_wood_2.png',
      'assets/images/portfolio_wood_3.png',
      'assets/images/portfolio_wood_4.png',
    ],
    this.reviews = defaultReviews,
    this.ratingBreakdown = const {5: 198, 4: 38, 3: 8, 2: 2, 1: 2},
  });

  static const List<TaskerReview> defaultReviews = [
    TaskerReview(
      id: 'rev_1',
      reviewerName: 'Sarah',
      avatarAsset: 'assets/images/reviewer_1.png',
      rating: 5.0,
      comment: 'Very Professional and arrived on time.',
    ),
    TaskerReview(
      id: 'rev_2',
      reviewerName: 'John',
      avatarAsset: 'assets/images/reviewer_2.png',
      rating: 5.0,
      comment: 'Affordable price and excellent service.',
    ),
    TaskerReview(
      id: 'rev_3',
      reviewerName: 'Sarah',
      avatarAsset: 'assets/images/reviewer_3.png',
      rating: 5.0,
      comment: 'Very Professional and arrived on time.',
    ),
    TaskerReview(
      id: 'rev_4',
      reviewerName: 'John',
      avatarAsset: 'assets/images/reviewer_4.png',
      rating: 5.0,
      comment: 'Affordable price and excellent service.',
    ),
  ];

  final String id;
  final String name;
  final String role;
  final double rating;
  final int reviewCount;
  final int hourlyRate;
  final String avatarAsset;
  final bool isVerified;
  final String location;
  final int jobsCompleted;
  final int experienceYears;
  final String about;
  bool isSaved;
  final List<String> portfolioAssets;
  final List<TaskerReview> reviews;
  final Map<int, int> ratingBreakdown;

  TaskerProfile copyWith({
    String? id,
    String? name,
    String? role,
    double? rating,
    int? reviewCount,
    int? hourlyRate,
    String? avatarAsset,
    bool? isVerified,
    String? location,
    int? jobsCompleted,
    int? experienceYears,
    String? about,
    bool? isSaved,
    List<String>? portfolioAssets,
    List<TaskerReview>? reviews,
    Map<int, int>? ratingBreakdown,
  }) {
    return TaskerProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      isVerified: isVerified ?? this.isVerified,
      location: location ?? this.location,
      jobsCompleted: jobsCompleted ?? this.jobsCompleted,
      experienceYears: experienceYears ?? this.experienceYears,
      about: about ?? this.about,
      isSaved: isSaved ?? this.isSaved,
      portfolioAssets: portfolioAssets ?? this.portfolioAssets,
      reviews: reviews ?? this.reviews,
      ratingBreakdown: ratingBreakdown ?? this.ratingBreakdown,
    );
  }
}

class ServiceRepository {
  static const List<ServiceCategory> allCategories = [
    ServiceCategory(
      id: 'cleaning',
      title: 'Cleaning',
      iconAsset: 'assets/icons/cat_cleaning.png',
      fallbackIcon: Icons.cleaning_services_outlined,
      services: [
        ServiceItem(id: 'cl_1', title: 'Cleaning', icon: Icons.cleaning_services_outlined, startingPrice: 399),
        ServiceItem(id: 'cl_2', title: 'Spring Cleaning', icon: Icons.cyclone_outlined, startingPrice: 499),
        ServiceItem(id: 'cl_3', title: 'Closet Organization', icon: Icons.checkroom_outlined, startingPrice: 299),
      ],
    ),
    ServiceCategory(
      id: 'appliance',
      title: 'Appliance Repair',
      iconAsset: 'assets/icons/cat_appliance.png',
      fallbackIcon: Icons.local_laundry_service_outlined,
      services: [
        ServiceItem(id: 'ap_1', title: 'Air Conditioner Repair', icon: Icons.ac_unit_outlined, startingPrice: 399),
        ServiceItem(id: 'ap_2', title: 'Washing Machine Repair', icon: Icons.local_laundry_service_outlined, startingPrice: 349),
        ServiceItem(id: 'ap_3', title: 'CCTV Installation, Repair & Troubleshooting', icon: Icons.videocam_outlined, startingPrice: 499),
        ServiceItem(id: 'ap_4', title: 'Refrigerator Repair', icon: Icons.kitchen_outlined, startingPrice: 399),
        ServiceItem(id: 'ap_5', title: 'Dishwasher Repair', icon: Icons.microwave_outlined, startingPrice: 349),
        ServiceItem(id: 'ap_6', title: 'Microwave Repair', icon: Icons.microwave_outlined, startingPrice: 299),
        ServiceItem(id: 'ap_7', title: 'Water Heater (Geyser) Repair', icon: Icons.water_drop_outlined, startingPrice: 349),
      ],
    ),
    ServiceCategory(
      id: 'electrical',
      title: 'Electrical, Plumbing & Painting',
      iconAsset: 'assets/icons/cat_electrical.png',
      fallbackIcon: Icons.bolt_outlined,
      services: [
        ServiceItem(id: 'ep_1', title: 'Electrical Help', icon: Icons.bolt_outlined, startingPrice: 399),
        ServiceItem(id: 'ep_2', title: 'Plumbing Help', icon: Icons.plumbing_outlined, startingPrice: 199),
        ServiceItem(id: 'ep_3', title: 'Indoor Painting', icon: Icons.format_paint_outlined, startingPrice: 499),
        ServiceItem(id: 'ep_4', title: 'Outdoor Painting', icon: Icons.brush_outlined, startingPrice: 599),
        ServiceItem(id: 'ep_5', title: 'Wallpapering', icon: Icons.wallpaper_outlined, startingPrice: 399),
      ],
    ),
    ServiceCategory(
      id: 'carpentry',
      title: 'Carpentry',
      iconAsset: 'assets/icons/cat_carpentry.png',
      fallbackIcon: Icons.carpenter_outlined,
      services: [
        ServiceItem(id: 'cp_1', title: 'Light Carpentry', icon: Icons.handyman_outlined, startingPrice: 299),
        ServiceItem(id: 'cp_2', title: 'Furniture Assembly', icon: Icons.bed_outlined, startingPrice: 399),
      ],
    ),
    ServiceCategory(
      id: 'house',
      title: 'House Improvements',
      iconAsset: 'assets/icons/cat_house.png',
      fallbackIcon: Icons.home_outlined,
      services: [
        ServiceItem(id: 'hi_1', title: 'Flooring & Tile Help', icon: Icons.grid_view_outlined, startingPrice: 499),
        ServiceItem(id: 'hi_2', title: 'Sealing & Caulking', icon: Icons.ac_unit_outlined, startingPrice: 299),
        ServiceItem(id: 'hi_3', title: 'Wall Repair', icon: Icons.crop_square_outlined, startingPrice: 399),
        ServiceItem(id: 'hi_4', title: 'Door & Cabinet Repairs', icon: Icons.door_front_door_outlined, startingPrice: 349),
        ServiceItem(id: 'hi_5', title: 'Window & Blinds Repairs', icon: Icons.window_outlined, startingPrice: 299),
      ],
    ),
    ServiceCategory(
      id: 'installations',
      title: 'Installations',
      iconAsset: 'assets/icons/cat_installations.png',
      fallbackIcon: Icons.build_outlined,
      services: [
        ServiceItem(id: 'in_1', title: 'TV Installation & Mounting', icon: Icons.tv_outlined, startingPrice: 300),
        ServiceItem(id: 'in_2', title: 'Cabinet Installation', icon: Icons.kitchen_outlined, startingPrice: 450),
        ServiceItem(id: 'in_3', title: 'Home Theatre Installation', icon: Icons.speaker_outlined, startingPrice: 599),
        ServiceItem(id: 'in_4', title: 'Air Conditioning Installation', icon: Icons.ac_unit_outlined, startingPrice: 699),
        ServiceItem(id: 'in_5', title: 'Appliance Installation', icon: Icons.local_laundry_service_outlined, startingPrice: 399),
        ServiceItem(id: 'in_6', title: 'Window & Blinds Installation', icon: Icons.window_outlined, startingPrice: 349),
        ServiceItem(id: 'in_7', title: 'Ceiling Fan Installation', icon: Icons.mode_fan_off_outlined, startingPrice: 249),
        ServiceItem(id: 'in_8', title: 'Light Installation', icon: Icons.lightbulb_outlined, startingPrice: 199),
        ServiceItem(id: 'in_9', title: 'Smart Home Installation', icon: Icons.home_mini_outlined, startingPrice: 499),
      ],
    ),
    ServiceCategory(
      id: 'outdoor',
      title: 'Outdoor Maintenance',
      iconAsset: 'assets/icons/cat_outdoor.png',
      fallbackIcon: Icons.terrain_outlined,
      services: [
        ServiceItem(id: 'om_1', title: 'Outdoor Painting', icon: Icons.format_paint_outlined, startingPrice: 499),
        ServiceItem(id: 'om_2', title: 'Branch & Hedge Trimming', icon: Icons.park_outlined, startingPrice: 399),
        ServiceItem(id: 'om_3', title: 'Landscaping & Fencing', icon: Icons.fence_outlined, startingPrice: 599),
        ServiceItem(id: 'om_4', title: 'Gardening', icon: Icons.local_florist_outlined, startingPrice: 399),
        ServiceItem(id: 'om_5', title: 'Outdoor Tiling', icon: Icons.grid_4x4_outlined, startingPrice: 499),
      ],
    ),
    ServiceCategory(
      id: 'moving',
      title: 'Moving & Removal',
      iconAsset: 'assets/icons/cat_moving.png',
      fallbackIcon: Icons.local_shipping_outlined,
      services: [
        ServiceItem(id: 'mv_1', title: 'Trash & Furniture Removal', icon: Icons.delete_outline_rounded, startingPrice: 499),
        ServiceItem(id: 'mv_2', title: 'Appliance Removal', icon: Icons.kitchen_outlined, startingPrice: 399),
        ServiceItem(id: 'mv_3', title: 'Heavy Lifting, Loading & Moving', icon: Icons.front_loader, startingPrice: 599),
        ServiceItem(id: 'mv_4', title: 'Help Moving', icon: Icons.move_to_inbox_outlined, startingPrice: 499),
        ServiceItem(id: 'mv_5', title: 'Pack Your Things', icon: Icons.inventory_2_outlined, startingPrice: 399),
        ServiceItem(id: 'mv_6', title: 'Giving a Hand', icon: Icons.pan_tool_outlined, startingPrice: 299),
      ],
    ),
    ServiceCategory(
      id: 'vehicle',
      title: 'Vehicle Services',
      iconAsset: 'assets/icons/cat_vehicle.png',
      fallbackIcon: Icons.directions_car_outlined,
      services: [
        ServiceItem(id: 'vs_1', title: 'Mechanic to Home', icon: Icons.directions_car_outlined, startingPrice: 499),
        ServiceItem(id: 'vs_2', title: 'On-Road Assistance', icon: Icons.emergency_outlined, startingPrice: 599),
        ServiceItem(id: 'vs_3', title: 'Driver', icon: Icons.badge_outlined, startingPrice: 399),
      ],
    ),
    ServiceCategory(
      id: 'personal',
      title: 'Personal Assistance',
      iconAsset: 'assets/icons/cat_personal.png',
      fallbackIcon: Icons.person_outline_rounded,
      services: [
        ServiceItem(id: 'pa_1', title: 'Bystander', icon: Icons.person_outline_rounded, startingPrice: 349),
        ServiceItem(id: 'pa_2', title: 'Home Nurse', icon: Icons.medical_services_outlined, startingPrice: 599),
      ],
    ),
    ServiceCategory(
      id: 'specialized',
      title: 'Specialized Services',
      iconAsset: 'assets/icons/cat_specialized.png',
      fallbackIcon: Icons.badge_outlined,
      services: [
        ServiceItem(id: 'sp_1', title: 'Coconut Tree Climber', icon: Icons.park_outlined, startingPrice: 399),
      ],
    ),
  ];

  static ServiceCategory getCategoryById(String id) {
    return allCategories.firstWhere(
      (cat) => cat.id == id,
      orElse: () => allCategories.first,
    );
  }

  static List<String> _portfolioForService(String lower) {
    if (lower.contains('clean')) {
      return const [
        'assets/images/portfolio_clean_1.png',
        'assets/images/portfolio_clean_2.png',
        'assets/images/portfolio_clean_3.png',
        'assets/images/portfolio_clean_4.png',
      ];
    } else if (lower.contains('ac') || lower.contains('air cond')) {
      return const [
        'assets/images/portfolio_ac_1.png',
        'assets/images/portfolio_ac_2.png',
        'assets/images/portfolio_ac_3.png',
        'assets/images/portfolio_ac_4.png',
      ];
    } else if (lower.contains('garden') || lower.contains('trim') || lower.contains('outdoor')) {
      return const [
        'assets/images/portfolio_garden_1.png',
        'assets/images/portfolio_garden_2.png',
        'assets/images/portfolio_garden_3.png',
        'assets/images/portfolio_garden_4.png',
      ];
    } else if (lower.contains('mechanic') || lower.contains('car') || lower.contains('vehicle')) {
      return const [
        'assets/images/portfolio_vehicle_1.png',
        'assets/images/portfolio_vehicle_2.png',
        'assets/images/portfolio_vehicle_3.png',
        'assets/images/portfolio_vehicle_4.png',
      ];
    } else if (lower.contains('tv') || lower.contains('appliance') || lower.contains('electr')) {
      return const [
        'assets/images/portfolio_tech_1.png',
        'assets/images/portfolio_tech_2.png',
        'assets/images/portfolio_tech_3.png',
        'assets/images/portfolio_tech_4.png',
      ];
    }
    return const [
      'assets/images/portfolio_wood_1.png',
      'assets/images/portfolio_wood_2.png',
      'assets/images/portfolio_wood_3.png',
      'assets/images/portfolio_wood_4.png',
    ];
  }

  static List<TaskerProfile> getTaskersForService(String serviceName) {
    final lower = serviceName.toLowerCase();
    final portfolio = _portfolioForService(lower);
    String roleName = 'Expert';

    if (lower.contains('clean')) {
      roleName = 'Home Cleaning Expert';
    } else if (lower.contains('carpent') || lower.contains('furniture') || lower.contains('wood')) {
      roleName = 'Furniture Repair Expert';
    } else if (lower.contains('tv') || lower.contains('appliance')) {
      roleName = 'LED TV Repair Expert';
    } else if (lower.contains('mechanic') || lower.contains('car') || lower.contains('vehicle')) {
      roleName = 'Car Mechanic Expert';
    } else if (lower.contains('plumb')) {
      roleName = 'Plumbing Expert';
    } else if (lower.contains('electr')) {
      roleName = 'Electrical Expert';
    } else if (lower.contains('paint')) {
      roleName = 'Painting Expert';
    } else {
      roleName = '$serviceName Expert';
    }

    return [
      TaskerProfile(
        id: 'tasker_1',
        name: 'Arun Kumar',
        role: roleName,
        rating: 4.9,
        reviewCount: 248,
        hourlyRate: 499,
        avatarAsset: 'assets/images/tasker_arun.png',
        jobsCompleted: 520,
        experienceYears: 6,
        portfolioAssets: portfolio,
      ),
      TaskerProfile(
        id: 'tasker_2',
        name: 'John KJ',
        role: roleName == 'Home Cleaning Expert'
            ? 'Deep Cleaning Expert'
            : (roleName == 'Furniture Repair Expert' ? 'Furniture Assembly Expert' : roleName),
        rating: 4.9,
        reviewCount: 192,
        hourlyRate: 499,
        avatarAsset: 'assets/images/tasker_john.png',
        jobsCompleted: 430,
        experienceYears: 5,
        portfolioAssets: portfolio,
      ),
      TaskerProfile(
        id: 'tasker_3',
        name: 'Vimal Kumar',
        role: roleName == 'Furniture Repair Expert'
            ? 'Custom Woodwork Expert'
            : roleName,
        rating: 4.9,
        reviewCount: 175,
        hourlyRate: 499,
        avatarAsset: 'assets/images/tasker_vimal.png',
        jobsCompleted: 380,
        experienceYears: 4,
        portfolioAssets: portfolio,
      ),
      TaskerProfile(
        id: 'tasker_4',
        name: 'Ram KJ',
        role: roleName,
        rating: 4.9,
        reviewCount: 140,
        hourlyRate: 499,
        avatarAsset: 'assets/images/tasker_ram.png',
        jobsCompleted: 290,
        experienceYears: 4,
        portfolioAssets: portfolio,
      ),
      TaskerProfile(
        id: 'tasker_5',
        name: 'Thomas KJ',
        role: roleName,
        rating: 4.9,
        reviewCount: 310,
        hourlyRate: 499,
        avatarAsset: 'assets/images/tasker_thomas.png',
        jobsCompleted: 610,
        experienceYears: 7,
        portfolioAssets: portfolio,
      ),
    ];
  }
}
