/// How the person typically travels; helps tune guidance prompts.
enum MobilityAidType { none, whiteCane, guideDog, other }

extension MobilityAidTypeLabel on MobilityAidType {
  String get label => switch (this) {
    MobilityAidType.none => 'No mobility aid',
    MobilityAidType.whiteCane => 'White cane',
    MobilityAidType.guideDog => 'Guide dog',
    MobilityAidType.other => 'Other aid',
  };
}
