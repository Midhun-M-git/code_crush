import 'package:flutter/material.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:highlight/languages/python.dart';
import 'package:flutter_highlight/themes/monokai-sublime.dart';

typedef ScoreUpdateCallback = void Function(int score);

class LeftPanel extends StatefulWidget {
  final ScoreUpdateCallback? onScoreUpdate;
  final String corruptedCode;
  final String clue;
  final VoidCallback onLevelComplete;
  final int level;
  final String language;
  final String? correctCode;
  const LeftPanel({super.key, this.onScoreUpdate, required this.corruptedCode, required this.clue, required this.onLevelComplete, required this.level, required this.language, this.correctCode});

  @override
  State<LeftPanel> createState() => _LeftPanelState();
}

class _LeftPanelState extends State<LeftPanel> {
  late CodeController _codeController;

  @override
  void initState() {
    super.initState();
    _initializeCodeController();
  }

  @override
  void didUpdateWidget(LeftPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reinitialize code controller if corrupted code changes
    if (oldWidget.corruptedCode != widget.corruptedCode) {
      _initializeCodeController();
    }
  }

  void _initializeCodeController() {
    _codeController = CodeController(
      text: widget.corruptedCode,
      language: python,
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF23232A),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Level ${widget.level} - ${widget.language}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          const Text('Corrupted Code:', style: TextStyle(fontSize: 16, color: Colors.white70)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Text(widget.corruptedCode, style: const TextStyle(fontFamily: 'FiraMono', fontSize: 15, color: Colors.redAccent)),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Clue:', style: TextStyle(fontSize: 16, color: Colors.white70)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(widget.clue, style: const TextStyle(fontSize: 15, color: Colors.yellowAccent)),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              '02:15:03',
              style: TextStyle(
                fontFamily: 'Digital',
                fontSize: 64,
                color: const Color(0xFF3DF6FF),
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                shadows: [
                  Shadow(
                    blurRadius: 10,
                    color: Colors.blueAccent.withOpacity(0.7),
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(0),
              child: CodeTheme(
                data: CodeThemeData(styles: monokaiSublimeTheme),
                child: CodeField(
                  controller: _codeController,
                  textStyle: const TextStyle(
                    fontFamily: 'FiraMono',
                    fontSize: 16,
                    color: Colors.black,
                  ),
                  expands: true,
                  minLines: null,
                  maxLines: null,
                  cursorColor: Colors.black,
                  decoration: BoxDecoration(),
                  lineNumberStyle: LineNumberStyle(
                    textStyle: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                    ),
                  ),
                  gutterStyle: GutterStyle(
                    showLineNumbers: true,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: ElevatedButton(
              onPressed: () {
                final userCode = _codeController.text.trim();
                final correct = widget.correctCode?.trim() ?? '';
                if (correct.isNotEmpty && userCode != correct) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Incorrect!'),
                      content: const Text('Your debugged code does not match the correct code. Please try again.'),
                      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
                    ),
                  );
                  return;
                }
                if (widget.onScoreUpdate != null) widget.onScoreUpdate!(100);
                widget.onLevelComplete();
              },
              child: const Text('Complete Level'),
            ),
          ),
        ],
      ),
    );
  }
}
