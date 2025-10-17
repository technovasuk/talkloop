import 'campaign_entity.dart';
import 'lead_entity.dart';

class DialerSessionEntity {
  final String id;
  final String campaignId;
  final CampaignEntity campaign;
  final int currentLeadIndex;
  final List<LeadEntity> leads;
  final bool isActive;
  final DateTime startTime;
  final DateTime? endTime;
  final int totalCalls;
  final int connectedCalls;
  final int successfulCalls;

  const DialerSessionEntity({
    required this.id,
    required this.campaignId,
    required this.campaign,
    required this.currentLeadIndex,
    required this.leads,
    this.isActive = false,
    required this.startTime,
    this.endTime,
    this.totalCalls = 0,
    this.connectedCalls = 0,
    this.successfulCalls = 0,
  });

  LeadEntity? get currentLead {
    if (currentLeadIndex >= 0 && currentLeadIndex < leads.length) {
      return leads[currentLeadIndex];
    }
    return null;
  }

  bool get isCompleted => currentLeadIndex >= leads.length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'campaignId': campaignId,
      'campaign': campaign.toJson(),
      'currentLeadIndex': currentLeadIndex,
      'leads': leads.map((lead) => lead.toJson()).toList(),
      'isActive': isActive,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'totalCalls': totalCalls,
      'connectedCalls': connectedCalls,
      'successfulCalls': successfulCalls,
    };
  }

  factory DialerSessionEntity.fromJson(Map<String, dynamic> json) {
    return DialerSessionEntity(
      id: json['id'],
      campaignId: json['campaignId'],
      campaign: CampaignEntity.fromJson(json['campaign']),
      currentLeadIndex: json['currentLeadIndex'],
      leads: (json['leads'] as List).map((lead) => LeadEntity.fromJson(lead)).toList(),
      isActive: json['isActive'] ?? false,
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      totalCalls: json['totalCalls'] ?? 0,
      connectedCalls: json['connectedCalls'] ?? 0,
      successfulCalls: json['successfulCalls'] ?? 0,
    );
  }
}
