/// Domain models. Plain immutable values with no UI or localisation logic;
/// every user-visible string is already resolved by whoever builds them
/// (today `SampleData`, later the API client).
library;

enum TechCategory { ac, plumbing, electrical, electronics }

class ServiceItem {
  final String title;
  final int priceSar;
  final String? note;
  const ServiceItem(this.title, this.priceSar, [this.note]);
}

class ReviewItem {
  final String author, text;
  final double rating;
  const ReviewItem(this.author, this.rating, this.text);
}

class Technician {
  final String id, name, specialty, bio;
  final TechCategory category;
  final double rating, km;
  final int reviews, years, etaMinutes;
  final bool availableNow;
  final List<String> tags;
  final List<ServiceItem> services;
  final List<ReviewItem> reviewList;
  const Technician({
    required this.id,
    required this.name,
    required this.specialty,
    required this.bio,
    required this.category,
    required this.rating,
    required this.km,
    required this.reviews,
    required this.years,
    required this.etaMinutes,
    required this.availableNow,
    required this.tags,
    required this.services,
    required this.reviewList,
  });
}

class Conversation {
  final Technician tech;
  final String last, time;
  final bool unread;
  const Conversation(this.tech, this.last, this.time, this.unread);
}

enum Severity { simple, complex, danger }

class Diagnosis {
  final Severity severity;
  final String heading, note;
  final List<String> steps;
  const Diagnosis(this.severity, this.heading, this.steps, this.note);
}

class HistoryItem {
  final String title, time;
  const HistoryItem(this.title, this.time);
}

class HistoryGroup {
  final String title;
  final List<HistoryItem> items;
  const HistoryGroup(this.title, this.items);
}

/// Lifecycle of a maintenance request.
enum OrderStatus {
  inProgress,
  done,
  awaitingApproval,
  cancelled,
  diagnosing,
  dispute,
}

/// Filter chips of the requests list.
enum OrderFilter {
  all,
  inProgress,
  awaiting,
  done,
  cancelled;

  bool matches(OrderStatus s) => switch (this) {
    OrderFilter.all => true,
    OrderFilter.inProgress =>
      s == OrderStatus.inProgress || s == OrderStatus.diagnosing,
    OrderFilter.awaiting => s == OrderStatus.awaitingApproval,
    OrderFilter.done => s == OrderStatus.done,
    OrderFilter.cancelled => s == OrderStatus.cancelled,
  };
}

class OrderSummary {
  final String number, device;
  final DateTime date;
  final OrderStatus status;
  const OrderSummary(this.number, this.device, this.date, this.status);
}
