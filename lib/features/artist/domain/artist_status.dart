class ArtistStatus {
  const ArtistStatus({
    required this.hasApplied,
    required this.applicationStatus,
  });

  final bool hasApplied;
  final String applicationStatus;

  bool get isApproved => applicationStatus == 'approved';

  factory ArtistStatus.notApplied() {
    return const ArtistStatus(
      hasApplied: false,
      applicationStatus: 'not_applied',
    );
  }

  factory ArtistStatus.fromMap(Map<String, dynamic> data) {
    final hasApplied = data['has_applied'] == true ||
        data['has_applied']?.toString() == '1';
    final status = (data['application_status'] ??
            (hasApplied ? 'pending' : 'not_applied'))
        .toString()
        .toLowerCase();

    return ArtistStatus(
      hasApplied: hasApplied,
      applicationStatus: status,
    );
  }
}
