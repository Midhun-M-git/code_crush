import 'package:flutter/material.dart';
import 'competition_data.dart';
import 'left_panel.dart';
import 'right_panel.dart';
import 'udp_service.dart';

class MainGamePage extends StatefulWidget {
  const MainGamePage({super.key});

  @override
  State<MainGamePage> createState() => _MainGamePageState();
}

class _MainGamePageState extends State<MainGamePage> {
  String? competitorName;
  int currentLevel = 1;
  String? selectedLanguage;
  int score = 0;

  late UdpService udpService;
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _askName();
    // Initialize UDP service with listening enabled to receive broadcasts
    udpService = UdpService();
    udpService.initSocket(
      listen: true,
      onDataUpdated: () {
        // Refresh the UI when data is updated from broadcasts
        if (mounted) {
          setState(() {
            // This will trigger a rebuild with updated data
          });
        }
      },
    );
  }

  @override
  void dispose() {
    udpService.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _askName() async {
    await Future.delayed(Duration.zero);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter team name'),
          content: TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (_nameController.text.trim().isNotEmpty) {
                  setState(() {
                    competitorName = _nameController.text.trim();
                  });
                  Navigator.of(context).pop();
                  _selectLevelAndLanguage();
                }
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _sendScore(int newScore) {
    if (competitorName != null) {
      udpService.sendScoreUpdate(competitorName!, newScore);
    }
  }

  void _selectLevelAndLanguage() async {
    await Future.delayed(Duration.zero);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        String? lang = selectedLanguage;
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text('Level $currentLevel: Select Language'),
            content: DropdownButton<String>(
              value: lang,
              items: CompetitionData.instance.languages
                  .map((l) => DropdownMenuItem(
                        value: l,
                        child: Text(l),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => lang = v),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (lang != null) {
                    this.setState(() => selectedLanguage = lang);
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onLevelComplete() {
    if (currentLevel < CompetitionData.instance.numLevels) {
      setState(() {
        currentLevel++;
        selectedLanguage = null;
      });
      _selectLevelAndLanguage();
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Congratulations!'),
          content: const Text('You have completed all levels.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'))
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (competitorName == null || selectedLanguage == null) {
      return const SizedBox.shrink();
    }
    final codeMap = CompetitionData.instance.corruptedCode[currentLevel];
    final clueMap = CompetitionData.instance.clues[currentLevel];
    final correctMap = CompetitionData.instance.correctCode[currentLevel];
    final code = codeMap != null ? (codeMap[selectedLanguage!] ?? '') : '';
    final clue = clueMap != null ? (clueMap[selectedLanguage!] ?? '') : '';
    final correct = correctMap != null ? (correctMap[selectedLanguage!] ?? '') : '';

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: LeftPanel(
                key: ValueKey('${currentLevel}_${selectedLanguage}_${code.hashCode}_${clue.hashCode}'),
                onScoreUpdate: (int newScore) {
                  score = newScore;
                  _sendScore(score);
                },
                corruptedCode: code,
                clue: clue,
                onLevelComplete: _onLevelComplete,
                level: currentLevel,
                language: selectedLanguage!,
                correctCode: correct,
              ),
            ),
            Expanded(flex: 3, child: RightPanel(level: currentLevel)),
          ],
        ),
      ),
    );
  }
}
