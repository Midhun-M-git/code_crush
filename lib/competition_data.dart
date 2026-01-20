class CompetitionData {
  static final CompetitionData instance = CompetitionData._();
  CompetitionData._();

  final Map<int, Map<String, String>> corruptedCode = {};
  final Map<int, Map<String, String>> clues = {};
  final Map<int, Map<String, String>> correctCode = {};
  int numLevels = 3;
  List<String> languages = ['C', 'Python', 'Java'];
}
