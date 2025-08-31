class EventSettings {
  final bool allowComments;
  final bool guestListVisible;
  final bool rsvpRequired;
  final bool qrCodeEnabled;
  final bool disableBannerAds;
  final bool showCountdownTimer;

  EventSettings({
    this.allowComments = true,
    this.guestListVisible = true,
    this.rsvpRequired = true,
    this.qrCodeEnabled = false,
    this.disableBannerAds = false,
    this.showCountdownTimer = true,
  });

  EventSettings copyWith({
    bool? allowComments,
    bool? guestListVisible,
    bool? rsvpRequired,
    bool? qrCodeEnabled,
    bool? disableBannerAds,
    bool? showCountdownTimer,
  }) {
    return EventSettings(
      allowComments: allowComments ?? this.allowComments,
      guestListVisible: guestListVisible ?? this.guestListVisible,
      rsvpRequired: rsvpRequired ?? this.rsvpRequired,
      qrCodeEnabled: qrCodeEnabled ?? this.qrCodeEnabled,
      disableBannerAds: disableBannerAds ?? this.disableBannerAds,
      showCountdownTimer: showCountdownTimer ?? this.showCountdownTimer,
    );
  }

  factory EventSettings.fromMap(Map<String, dynamic> map) {
    return EventSettings(
      allowComments: map['allowComments'] ?? true,
      guestListVisible: map['guestListVisible'] ?? true,
      rsvpRequired: map['rsvpRequired'] ?? true,
      qrCodeEnabled: map['qrCodeEnabled'] ?? false,
      disableBannerAds: map['disableBannerAds'] ?? false,
      showCountdownTimer: map['showCountdownTimer'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'allowComments': allowComments,
      'guestListVisible': guestListVisible,
      'rsvpRequired': rsvpRequired,
      'qrCodeEnabled': qrCodeEnabled,
      'disableBannerAds': disableBannerAds,
      'showCountdownTimer': showCountdownTimer,
    };
  }
}
