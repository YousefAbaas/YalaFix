import '../l10n/l10n.dart';
import 'models.dart';

/// Read-side seam for the screens. Replace [SampleData] with an
/// API-backed implementation (Django/OpenAPI) without touching the UI.
abstract class TechnicianRepository {
  List<Technician> get technicians;
  Technician get bestLeakPlumber;
}

/// Mock content, localised through the ARB files. Server data (names, bios,
/// reviews) will arrive already translated by the backend.
class SampleData implements TechnicianRepository {
  SampleData(this.l);
  final AppLocalizations l;

  List<ReviewItem> get _reviews => [
    ReviewItem(l.sampleReviewerName, 5.0, l.sampleReviewText),
    ReviewItem(l.sampleReviewerName, 5.0, l.sampleReviewText),
  ];

  /// Mock requests (the rows of the Figma "Requests" frame).
  late final List<OrderSummary> orders = [
    OrderSummary('1239', l.sampleOrderMicrowave, _orderDate, OrderStatus.done),
    OrderSummary('4567', l.sampleOrderWaterHeater, _orderDate, OrderStatus.inProgress),
    OrderSummary('4578', l.sampleOrderPhone, _orderDate, OrderStatus.awaitingApproval),
    OrderSummary('5678', l.sampleOrderTv, _orderDate, OrderStatus.cancelled),
    OrderSummary('0987', l.sampleOrderHairDryer, _orderDate, OrderStatus.diagnosing),
    OrderSummary('1240', l.sampleOrderGasLeak, _orderDate, OrderStatus.dispute),
  ];

  static final _orderDate = DateTime(2026, 5, 30);

  @override
  late final List<Technician> technicians = [
    Technician(
      id: 'khaled',
      name: l.sampleTechKhaledName,
      specialty: l.sampleTechKhaledSpecialty,
      bio: l.sampleTechKhaledBio,
      category: TechCategory.ac,
      rating: 4.9,
      km: 1.4,
      reviews: 128,
      years: 7,
      etaMinutes: 0,
      availableNow: true,
      tags: [l.tagSplit, l.tagCentral, l.tagLeakDetection],
      services: [
        ServiceItem(l.serviceInspectDiagnose, 75, l.serviceInspectDiagnoseNote),
        ServiceItem(l.serviceCleaningMaintenance, 150, l.serviceCleaningMaintenanceNote),
        ServiceItem(l.serviceRefrigerantRefill, 220, l.serviceRefrigerantRefillNote),
      ],
      reviewList: _reviews,
    ),
    Technician(
      id: 'ahmed',
      name: l.sampleTechAhmedName,
      specialty: l.sampleTechAhmedSpecialty,
      bio: l.sampleTechAhmedBio,
      category: TechCategory.plumbing,
      rating: 4.9,
      km: 1.2,
      reviews: 128,
      years: 9,
      etaMinutes: 0,
      availableNow: true,
      tags: [l.tagLeakDetection, l.tagPipework, l.tagHeaters],
      services: [
        ServiceItem(l.serviceLeakInspect, 75),
        ServiceItem(l.servicePipeRepair, 180),
        ServiceItem(l.serviceHeaterInstall, 200),
      ],
      reviewList: _reviews,
    ),
    Technician(
      id: 'saeed',
      name: l.sampleTechSaeedName,
      specialty: l.sampleTechSaeedSpecialty,
      bio: l.sampleTechSaeedBio,
      category: TechCategory.electrical,
      rating: 4.9,
      km: 1.4,
      reviews: 128,
      years: 6,
      etaMinutes: 20,
      availableNow: false,
      tags: [l.tagPanels, l.tagLighting, l.tagBreakers],
      services: [
        ServiceItem(l.serviceElectricalInspect, 75),
        ServiceItem(l.serviceBreakerReplace, 160),
        ServiceItem(l.serviceWiringPoint, 120),
      ],
      reviewList: _reviews,
    ),
  ];

  @override
  Technician get bestLeakPlumber => technicians[1];

  late final List<Conversation> conversations = [
    Conversation(bestLeakPlumber, l.sampleChatMsg3, l.sampleTime1146, true),
    Conversation(bestLeakPlumber, l.sampleChatMsg3, l.sampleTime1146, false),
    Conversation(bestLeakPlumber, l.sampleChatMsg3, l.sampleTime1146, false),
    Conversation(bestLeakPlumber, l.sampleChatMsg3, l.sampleYesterday, false),
    Conversation(bestLeakPlumber, l.sampleChatMsg3, l.sampleDateNov14, false),
  ];

  late final List<HistoryGroup> history = [
    HistoryGroup(l.historyToday, [
      HistoryItem(l.historyFaucetRepair, '12:40'),
      HistoryItem(l.historyFaucetRepair, '09:15'),
    ]),
    HistoryGroup(l.historyYesterday, [
      HistoryItem(l.historyFaucetRepair, l.sampleYesterday),
      HistoryItem(l.historyFaucetRepair, l.sampleYesterday),
    ]),
    HistoryGroup(l.historyLastWeek, [
      HistoryItem(l.historyFaucetRepair, '22/11'),
      HistoryItem(l.historyFaucetRepair, '22/11'),
    ]),
  ];

  bool _matches(String keywords, String text) {
    final t = text.toLowerCase();
    return keywords.split('|').any((k) => k.isNotEmpty && t.contains(k));
  }

  /// Keyword-based stand-in for the real diagnosis endpoint.
  Diagnosis diagnose(String text) {
    if (_matches(l.dangerKeywords, text)) {
      return Diagnosis(Severity.danger, l.dangerHeading, [
        l.dangerStep1,
        l.dangerStep2,
        l.dangerStep3,
      ], l.dangerNote);
    }
    if (_matches(l.complexKeywords, text)) {
      return Diagnosis(Severity.complex, l.safetyHeadingColon, [
        l.safetyStep1,
        l.safetyStep2,
        l.safetyStep3,
      ], l.safetyNoteFull);
    }
    return Diagnosis(Severity.simple, l.simpleHeading, [
      l.simpleStep1,
      l.simpleStep2,
      l.simpleStep3,
    ], l.simpleNote);
  }
}

extension TechCategoryLabel on TechCategory {
  String label(AppLocalizations l) => switch (this) {
    TechCategory.ac => l.categoryAc,
    TechCategory.plumbing => l.categoryPlumbing,
    TechCategory.electrical => l.categoryElectrical,
    TechCategory.electronics => l.categoryElectronics,
  };
}
