import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_panel.dart';
import 'competitor_page.dart';

void main() {
  runApp(const CodeCrushApp());
}

class CodeCrushApp extends StatelessWidget {
  const CodeCrushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Code Crush',
      theme: ThemeData.dark(),
      home: const LandingPage(),
    );
  }
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heartScale;
  bool showPassword = false;
  final TextEditingController _passwordController = TextEditingController();
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _heartScale = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onCompetitor() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainGamePage()),
    );
  }

  void _onAdmin() {
    setState(() {
      showPassword = true;
      _passwordError = null;
    });
  }

  void _checkPassword() {
    if (_passwordController.text == 'midhun123') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AdminPanelPage()),
      );
    } else {
      setState(() {
        _passwordError = 'Incorrect password';
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _heartScale,
                child: Icon(Icons.favorite, color: Colors.pinkAccent, size: 80),
              ),
              const SizedBox(height: 32),
              Text(
                'Code Crush',
                style: GoogleFonts.pacifico(
                  fontSize: 48,
                  color: Colors.pinkAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),
              if (!showPassword) ...[
                ElevatedButton(
                  onPressed: _onCompetitor,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                    elevation: 8,
                    shadowColor: Colors.blueAccent.withOpacity(0.3),
                  ),
                  child: const Text('Competitor', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _onAdmin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                    elevation: 8,
                    shadowColor: Colors.redAccent.withOpacity(0.3),
                  ),
                  child: const Text('Admin', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                ),
              ] else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Enter Admin Password',
                          errorText: _passwordError,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onSubmitted: (_) => _checkPassword(),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _checkPassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                          elevation: 8,
                          shadowColor: Colors.redAccent.withOpacity(0.3),
                        ),
                        child: const Text('Login', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            showPassword = false;
                            _passwordError = null;
                            _passwordController.clear();
                          });
                        },
                        child: const Text('Back', style: TextStyle(color: Colors.white70)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ...existing code...
}
