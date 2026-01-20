import 'dart:io';
import 'dart:convert';
import 'competition_data.dart';

class UdpService {
  RawDatagramSocket? _socket;
  final int udpPort;
  final String broadcastAddress;

  UdpService({
    this.udpPort = 8889,
    this.broadcastAddress = '255.255.255.255', // Typical broadcast address; update as needed
  });

  Future<void> initSocket({
    bool listen = false,
    void Function(String name, int score)? onScoreReceived,
    void Function(String msg)? onMessageReceived,
    void Function()? onDataUpdated,
  }) async {
    _socket = await RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      listen ? udpPort : 0,
      reuseAddress: true,
      reusePort: true,
    );

    _socket!.broadcastEnabled = true;

    if (listen) {
      print('Listening on UDP port $udpPort...');
      _socket!.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = _socket!.receive();
          if (datagram != null) {
            final msg = String.fromCharCodes(datagram.data);
            print('Received from ${datagram.address.address}:${datagram.port} -> $msg');

            // Handle different message types
            if (msg.startsWith('CORRUPTED_CODE|')) {
              _handleCorruptedCodeUpdate(msg);
              if (onDataUpdated != null) onDataUpdated();
            } else if (msg.startsWith('CORRECT_CODE|')) {
              _handleCorrectCodeUpdate(msg);
              if (onDataUpdated != null) onDataUpdated();
            } else if (msg.startsWith('CLUES_UPDATE|')) {
              _handleCluesUpdate(msg);
              if (onDataUpdated != null) onDataUpdated();
            } else if (msg.contains(':')) {
              // Try to parse score messages formatted as "name:score"
              final parts = msg.split(':');
              if (parts.length == 2) {
                final name = parts[0];
                final score = int.tryParse(parts[1]) ?? 0;
                if (onScoreReceived != null) {
                  onScoreReceived(name, score);
                }
              } else {
                if (onMessageReceived != null) {
                  onMessageReceived(msg);
                }
              }
            } else {
              if (onMessageReceived != null) {
                onMessageReceived(msg);
              }
            }
          }
        }
      });
    }
  }

  void _handleCorruptedCodeUpdate(String msg) {
    try {
      final parts = msg.split('|');
      if (parts.length >= 4) {
        final level = int.parse(parts[1]);
        final lang = parts[2];
        final code = parts[3];
        
        if (CompetitionData.instance.corruptedCode[level] == null) {
          CompetitionData.instance.corruptedCode[level] = {};
        }
        CompetitionData.instance.corruptedCode[level]![lang] = code;
        print('Updated corrupted code for Level $level, $lang');
      }
    } catch (e) {
      print('Error parsing corrupted code update: $e');
    }
  }

  void _handleCorrectCodeUpdate(String msg) {
    try {
      final parts = msg.split('|');
      if (parts.length >= 4) {
        final level = int.parse(parts[1]);
        final lang = parts[2];
        final code = parts[3];
        
        if (CompetitionData.instance.correctCode[level] == null) {
          CompetitionData.instance.correctCode[level] = {};
        }
        CompetitionData.instance.correctCode[level]![lang] = code;
        print('Updated correct code for Level $level, $lang');
      }
    } catch (e) {
      print('Error parsing correct code update: $e');
    }
  }

  void _handleCluesUpdate(String msg) {
    try {
      final parts = msg.split('|');
      if (parts.length >= 5) {
        final level = int.parse(parts[1]);
        final cClue = parts[2];
        final pythonClue = parts[3];
        final javaClue = parts[4];
        
        if (CompetitionData.instance.clues[level] == null) {
          CompetitionData.instance.clues[level] = {};
        }
        CompetitionData.instance.clues[level]!['C'] = cClue;
        CompetitionData.instance.clues[level]!['Python'] = pythonClue;
        CompetitionData.instance.clues[level]!['Java'] = javaClue;
        print('Updated clues for Level $level');
      }
    } catch (e) {
      print('Error parsing clues update: $e');
    }
  }

  /// Sends a score update broadcast message
  void sendScoreUpdate(String name, int score) {
    if (_socket != null) {
      final msg = '$name:$score';
      final address = InternetAddress(broadcastAddress);
      print('Sending score update to $broadcastAddress:$udpPort -> $msg');
      _socket!.send(msg.codeUnits, address, udpPort);
    } else {
      print('Socket not initialized.');
    }
  }

  /// Sends corrupted code update with actual code content
  void sendCorruptedCodeUpdate(int level, String lang) {
    if (_socket != null) {
      final code = CompetitionData.instance.corruptedCode[level]?[lang] ?? '';
      final msg = 'CORRUPTED_CODE|$level|$lang|$code';
      final address = InternetAddress(broadcastAddress);
      print('Sending corrupted code update: $msg');
      _socket!.send(msg.codeUnits, address, udpPort);
    }
  }

  /// Sends correct code update with actual code content
  void sendCorrectCodeUpdate(int level, String lang) {
    if (_socket != null) {
      final code = CompetitionData.instance.correctCode[level]?[lang] ?? '';
      final msg = 'CORRECT_CODE|$level|$lang|$code';
      final address = InternetAddress(broadcastAddress);
      print('Sending correct code update: $msg');
      _socket!.send(msg.codeUnits, address, udpPort);
    }
  }

  /// Sends clues update with actual clue content for all languages
  void sendCluesUpdate(int level) {
    if (_socket != null) {
      final cClue = CompetitionData.instance.clues[level]?['C'] ?? '';
      final pythonClue = CompetitionData.instance.clues[level]?['Python'] ?? '';
      final javaClue = CompetitionData.instance.clues[level]?['Java'] ?? '';
      final msg = 'CLUES_UPDATE|$level|$cClue|$pythonClue|$javaClue';
      final address = InternetAddress(broadcastAddress);
      print('Sending clues update: $msg');
      _socket!.send(msg.codeUnits, address, udpPort);
    }
  }

  void dispose() {
    _socket?.close();
    print('Socket closed.');
  }
}
