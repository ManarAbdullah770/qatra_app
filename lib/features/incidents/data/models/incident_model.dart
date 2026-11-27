class IncidentModel {
  final int id;
  final int neighborhoodId;
  final String neighborhoodNameAr;
  final int issueType;
  final int status;
  final int reportsCount;
  final int maxDurationDays;
  final bool isRepeat;
  final bool urgentHealth;
  final DateTime lastUpdatedAt;
  final DateTime createdAt;
  final double score;
  final int rank;
  final String explanation;

  const IncidentModel({
    required this.id,
    required this.neighborhoodId,
    required this.neighborhoodNameAr,
    required this.issueType,
    required this.status,
    required this.reportsCount,
    required this.maxDurationDays,
    required this.isRepeat,
    required this.urgentHealth,
    required this.lastUpdatedAt,
    required this.createdAt,
    required this.score,
    required this.rank,
    required this.explanation,
  });

  /// Defensive parsing: reads multiple possible field names from API
  factory IncidentModel.fromJson(Map<String, dynamic> json) {
    // neighborhoodId - flexible
    final neighborhoodId =
        (json['neighborhoodId'] ?? json['NeighborhoodId'] as dynamic)
            as int? ??
        0;

    // reportsCount - flexible
    final reportsCount = ((json['reportsCount'] ??
            json['distinctDevices'] ??
            json['devicesCount'] ??
            json['totalReports']) as num?)
        ?.toInt() ??
        0;

    // status/stage - flexible
    final rawStatus =
        json['status'] ?? json['state'] ?? json['stage'] ?? 0;
    final int status;
    if (rawStatus is int) {
      status = rawStatus;
    } else if (rawStatus is String) {
      status = _parseStage(rawStatus);
    } else {
      status = (rawStatus as num?)?.toInt() ?? 0;
    }

    // lastUpdatedAt - flexible
    final rawDate = json['lastUpdatedAt'] ??
        json['updatedAt'] ??
        json['lastReportAt'] ??
        json['createdAt'];
    DateTime lastUpdatedAt;
    try {
      lastUpdatedAt =
          rawDate != null ? DateTime.parse(rawDate as String) : DateTime.now();
    } catch (_) {
      lastUpdatedAt = DateTime.now();
    }

    DateTime createdAt;
    try {
      createdAt = json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now();
    } catch (_) {
      createdAt = DateTime.now();
    }

    return IncidentModel(
      id: (json['incidentId'] ?? json['id'] as dynamic) as int? ?? 0,
      neighborhoodId: neighborhoodId,
      neighborhoodNameAr:
          (json['neighborhoodNameAr'] as String?) ?? '',
      issueType: (json['issueType'] as num?)?.toInt() ?? 0,
      status: status,
      reportsCount: reportsCount,
      maxDurationDays: (json['maxDurationDays'] as num?)?.toInt() ?? 0,
      isRepeat: (json['isRepeat'] as bool?) ?? false,
      urgentHealth: (json['urgentHealth'] as bool?) ?? false,
      lastUpdatedAt: lastUpdatedAt,
      createdAt: createdAt,
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      explanation: (json['explanation'] as String?) ?? '',
    );
  }

  static int _parseStage(String s) {
    switch (s.toLowerCase()) {
      case 'new':
        return 0;
      case 'confirmed':
        return 1;
      case 'inprogress':
      case 'in_progress':
        return 2;
      case 'resolved':
        return 3;
      default:
        return 0;
    }
  }

  String get stageName {
    switch (status) {
      case 0:
        return 'New';
      case 1:
        return 'Confirmed';
      case 2:
        return 'InProgress';
      case 3:
        return 'Resolved';
      default:
        return 'New';
    }
  }

  String get stageNameAr {
    switch (status) {
      case 0:
        return 'جديدة';
      case 1:
        return 'مؤكدة';
      case 2:
        return 'قيد المتابعة';
      case 3:
        return 'تم الحل';
      default:
        return 'جديدة';
    }
  }

  String get stageDescription {
    switch (status) {
      case 0:
        return 'تم استلام بلاغات جديدة من حيّك وننتظر مزيداً من التأكيدات.';
      case 1:
        return 'وصلت بلاغات من 3 أجهزة مختلفة فأكثر، وننتظر متابعة الجهة المسؤولة.';
      case 2:
        return 'الجهة المسؤولة على علم بالمشكلة وتعمل على معالجتها.';
      case 3:
        return 'تم حل المشكلة وعودة الخدمة بشكل طبيعي.';
      default:
        return 'تم استلام بلاغات جديدة من حيّك.';
    }
  }
}
