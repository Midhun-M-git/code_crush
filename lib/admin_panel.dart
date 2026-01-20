import 'package:flutter/material.dart';
import 'competition_data.dart';
import 'udp_service.dart';

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});

  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage> {
  final Map<int, Map<String, String?>> codeFiles = {};
  final Map<int, Map<String, String?>> clues = {};
  int selectedLevel = 1;
  int numLevels = CompetitionData.instance.numLevels;
  List<Map<String, dynamic>> leaderboard = [];
  
  late UdpService udpService;

  @override
  void initState() {
    super.initState();

    // Initialize maps for all levels and langs
    for (int i = 1; i <= numLevels; i++) {
      codeFiles[i] = {'C': null, 'Python': null, 'Java': null};
      clues[i] = {'C': '', 'Python': '', 'Java': ''};
      CompetitionData.instance.corruptedCode[i] = {'C': '', 'Python': '', 'Java': ''};
      CompetitionData.instance.clues[i] = {'C': '', 'Python': '', 'Java': ''};
      CompetitionData.instance.correctCode[i] = {'C': '', 'Python': '', 'Java': ''};
    }

    // Initialize UDP Service with callbacks for scores and messages
    udpService = UdpService();

    udpService.initSocket(
      listen: true,
      onScoreReceived: (name, score) {
        setState(() {
          final idx = leaderboard.indexWhere((e) => e['name'] == name);
          if (idx >= 0) {
            leaderboard[idx]['score'] = score;
          } else {
            leaderboard.add({'name': name, 'score': score});
          }
          leaderboard.sort((a, b) => b['score'].compareTo(a['score']));
        });
      },
      onMessageReceived: (msg) {
        // Handle other messages if needed
        print('AdminPanel received message: $msg');
      },
    );
  }

  void _uploadFile(String lang) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Paste Corrupted $lang Code for Level $selectedLevel'),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: const InputDecoration(hintText: 'Paste code here...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(controller.text), child: const Text('Save')),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      setState(() {
        codeFiles[selectedLevel]![lang] = 'uploaded';
        CompetitionData.instance.corruptedCode[selectedLevel]![lang] = result.trim();
      });
      // Send corrupted code update via UDP
      udpService.sendCorruptedCodeUpdate(selectedLevel, lang);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$lang corrupted code uploaded and update sent for Level $selectedLevel')),
      );
    }
  }

  void _uploadCorrectFile(String lang) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Paste Correct $lang Code for Level $selectedLevel'),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: const InputDecoration(hintText: 'Paste correct code here...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(controller.text), child: const Text('Save')),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      setState(() {
        CompetitionData.instance.correctCode[selectedLevel]![lang] = result.trim();
      });
      // Send correct code update via UDP
      udpService.sendCorrectCodeUpdate(selectedLevel, lang);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$lang correct code uploaded and update sent for Level $selectedLevel')),
      );
    }
  }

  void _saveClues() {
    setState(() {
      for (var lang in ['C', 'Python', 'Java']) {
        CompetitionData.instance.clues[selectedLevel]![lang] = clues[selectedLevel]![lang] ?? '';
      }
    });
    // Send clues update via UDP
    udpService.sendCluesUpdate(selectedLevel);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Clues saved and update sent for Level $selectedLevel')),
    );
  }

  @override
  void dispose() {
    for (var c in clues.values) {
      c.clear();
    }
    udpService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Your existing build method, unchanged.
    // Just use your original code here.
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Leaderboard', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            DataTable(
              columns: const [
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Score')),
              ],
              rows: leaderboard.map((entry) => DataRow(cells: [
                DataCell(Text(entry['name'])),
                DataCell(Text(entry['score'].toString())),
              ])).toList(),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                const Text('Select Level:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(width: 16),
                DropdownButton<int>(
                  value: selectedLevel,
                  items: List.generate(numLevels, (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('Level ${i + 1}'),
                  )),
                  onChanged: (val) {
                    if (val != null) setState(() => selectedLevel = val);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Upload Corrupted & Correct Code for Each Language', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _uploadFile('C'),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload C'),
                ),
                const SizedBox(width: 4),
                ElevatedButton.icon(
                  onPressed: () => _uploadCorrectFile('C'),
                  icon: const Icon(Icons.check),
                  label: const Text('Correct C'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                ),
                const SizedBox(width: 8),
                Text(codeFiles[selectedLevel]!['C'] ?? '', style: const TextStyle(color: Colors.grey)),
                const SizedBox(width: 24),
                ElevatedButton.icon(
                  onPressed: () => _uploadFile('Python'),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload Python'),
                ),
                const SizedBox(width: 4),
                ElevatedButton.icon(
                  onPressed: () => _uploadCorrectFile('Python'),
                  icon: const Icon(Icons.check),
                  label: const Text('Correct Python'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                ),
                const SizedBox(width: 8),
                Text(codeFiles[selectedLevel]!['Python'] ?? '', style: const TextStyle(color: Colors.grey)),
                const SizedBox(width: 24),
                ElevatedButton.icon(
                  onPressed: () => _uploadFile('Java'),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload Java'),
                ),
                const SizedBox(width: 4),
                ElevatedButton.icon(
                  onPressed: () => _uploadCorrectFile('Java'),
                  icon: const Icon(Icons.check),
                  label: const Text('Correct Java'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                ),
                const SizedBox(width: 8),
                Text(codeFiles[selectedLevel]!['Java'] ?? '', style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 32),
            const Text('Upload Clues for Each Language', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Column(
              children: ['C', 'Python', 'Java'].map((lang) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextField(
                  controller: TextEditingController(text: clues[selectedLevel]![lang]),
                  onChanged: (val) => clues[selectedLevel]![lang] = val,
                  decoration: InputDecoration(
                    labelText: 'Clue for $lang (Level $selectedLevel)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _saveClues,
              child: const Text('Save Clues'),
            ),
          ],
        ),
      ),
    );
  }
}

