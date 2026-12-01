enum MeaningLanguage {
  both('বাংলা ও English'),
  bangla('শুধু বাংলা'),
  english('শুধু English');

  const MeaningLanguage(this.label);
  final String label;

  bool get showBangla => this != MeaningLanguage.english;
  bool get showEnglish => this != MeaningLanguage.bangla;
}

class AppSettings {
  const AppSettings({this.meaningLanguage = MeaningLanguage.both});

  final MeaningLanguage meaningLanguage;

  AppSettings copyWith({MeaningLanguage? meaningLanguage}) =>
      AppSettings(meaningLanguage: meaningLanguage ?? this.meaningLanguage);
}
