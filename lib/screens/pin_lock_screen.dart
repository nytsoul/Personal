import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

class PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;
  const PinLockScreen({super.key, required this.onUnlocked});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final TextEditingController _pinController = TextEditingController();
  String? _savedPin;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedPin = prefs.getString('app_pin');
    });
  }

  void _verifyPin() async {
    if (_pinController.text == _savedPin) {
      widget.onUnlocked();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Incorrect PIN')));
      _pinController.clear();
    }
  }

  void _setupPin() async {
    if (_pinController.text.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN must be at least 4 digits')));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_pin', _pinController.text);
    widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) {
    bool isSetup = _savedPin == null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_person_rounded, size: 80, color: AppTheme.primaryColor),
              const SizedBox(height: 24),
              Text(
                isSetup ? 'Setup Private PIN' : 'Enter PIN to Unlock',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 32),
              GlassContainer(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  style: const TextStyle(fontSize: 32, letterSpacing: 10, color: Colors.white),
                  decoration: const InputDecoration(border: InputBorder.none, counterText: ""),
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: isSetup ? _setupPin : _verifyPin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  minimumSize: const Size(double.infinity, 56),
                ),
                child: Text(isSetup ? 'Set PIN' : 'Unlock'),
              ),
            ],
          ),
        ).animate().fadeIn(),
      ),
    );
  }
}
