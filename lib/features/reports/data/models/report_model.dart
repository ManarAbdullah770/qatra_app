class ReportResponseModel {
  final int id;
  final bool needsFollowup;

  const ReportResponseModel({
    required this.id,
    required this.needsFollowup,
  });

  factory ReportResponseModel.fromJson(Map<String, dynamic> json) {
    return ReportResponseModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      needsFollowup: (json['needsFollowup'] as bool?) ?? false,
    );
  }
}

class SubmitReportRequest {
  final String deviceKey;
  final int neighborhoodId;
  final String text;
  final String quickButton;

  const SubmitReportRequest({
    required this.deviceKey,
    required this.neighborhoodId,
    required this.text,
    required this.quickButton,
  });

  Map<String, dynamic> toJson() => {
        'deviceKey': deviceKey,
        'neighborhoodId': neighborhoodId,
        'text': text,
        'quickButton': quickButton,
      };
}

class FollowupRequest {
  final String deviceKey;
  final int durationDays;

  const FollowupRequest({
    required this.deviceKey,
    required this.durationDays,
  });

  Map<String, dynamic> toJson() => {
        'deviceKey': deviceKey,
        'durationDays': durationDays,
      };
}
