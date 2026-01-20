import 'udp_service.dart';

void main() async {
  final udpService = UdpService(
    broadcastAddress: '172.40.255.255',
    udpPort: 8889,
  );

  await udpService.initSocket(
    listen: true,
    onScoreReceived: (name, score) {
      print('Received score from $name: $score');
    },
  );

  // Keep the app running indefinitely
  // (You can stop it manually)
}

