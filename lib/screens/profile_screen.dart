import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../providers/app_providers.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? localizedStrings;

  const ProfileScreen({Key? key, this.localizedStrings}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String _name = "User";
  String _bio = "Writing my story, one day at a time.";
  String _contact = "";
  bool _isEditing = false;
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('profile_name') ?? "DayZero User";
      _bio = prefs.getString('profile_bio') ?? "Reflecting on the journey.";
      _contact = prefs.getString('profile_contact') ?? "";
      
      _nameController.text = _name;
      _bioController.text = _bio;
      _contactController.text = _contact;
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', _nameController.text);
    await prefs.setString('profile_bio', _bioController.text);
    await prefs.setString('profile_contact', _contactController.text);

    setState(() {
      _name = _nameController.text;
      _bio = _bioController.text;
      _contact = _contactController.text;
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final streakAsync = ref.watch(streakProvider);
    final notesAsync = ref.watch(notesProvider);
    int totalEntries = notesAsync.value?.length ?? 0;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section (Avatar + Stats)
              Row(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [AppTheme.primaryColor, AppTheme.secondaryColor]),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        _name.isNotEmpty ? _name[0].toUpperCase() : 'U',
                        style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ).animate().scale(),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                         _buildStatItem('Streak', streakAsync.asData?.value.toString() ?? '0'),
                         _buildStatItem('Entries', totalEntries.toString()),
                         _buildStatItem('Level', '1'), // Placeholder gamification
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Name & Bio Section
              _isEditing 
                ? _buildEditFields()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(_contact, style: TextStyle(color: AppTheme.primaryColor.withOpacity(0.8), fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text(_bio, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                    ],
                  ),
              
              const SizedBox(height: 24),
              
              // Action Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_isEditing) {
                      _saveProfile();
                    } else {
                      setState(() => _isEditing = true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isEditing ? AppTheme.primaryColor : Colors.white.withOpacity(0.1),
                    foregroundColor: Colors.white,
                    side: _isEditing ? null : const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(_isEditing ? 'Save Profile' : 'Edit Profile'),
                ),
              ),

              const SizedBox(height: 30),
              const Divider(color: Colors.white10),
              
              // "Highlights" / Recent Grid (Instagram style placeholder)
              const SizedBox(height: 10),
              const Text("Recent Reflections", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),
              notesAsync.when(
                data: (notes) => GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: notes.take(9).length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(child: Text(note.mood, style: const TextStyle(fontSize: 24))),
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditFields() {
    return Column(
      children: [
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Display Name', labelStyle: TextStyle(color: Colors.white54)),
          style: const TextStyle(color: Colors.white),
        ),
        TextField(
          controller: _contactController,
          decoration: const InputDecoration(labelText: 'Contact (Email/Handle)', labelStyle: TextStyle(color: Colors.white54)),
          style: const TextStyle(color: Colors.white),
        ),
        TextField(
          controller: _bioController,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Bio', labelStyle: TextStyle(color: Colors.white54)),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    ).animate().fadeIn();
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.white60)),
      ],
    );
  }
}
