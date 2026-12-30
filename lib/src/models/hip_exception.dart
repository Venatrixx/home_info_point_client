enum HipErrorLocation {
  connectivity,
  hipWebsite,
  parsing,
  interpretation,
  hipConfig,
}

class HipException {
  final HipErrorLocation errorLocation;

  final String? message;

  HipException({required this.errorLocation, this.message});
}
