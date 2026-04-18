import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  final String email;
  const ProfileScreen({super.key, required this.email});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _passionController = TextEditingController();
  final _degreeController = TextEditingController();
  final _deptController = TextEditingController();
  int _studyYear = 1;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ApiService.fetchProfile(widget.email);
      setState(() {
        _nameController.text = profile['name'] ?? "";
        _passionController.text = profile['passion'] ?? "";
        _degreeController.text = profile['degree'] ?? "";
        _deptController.text = profile['department'] ?? "";
        _studyYear = profile['study_year'] ?? 1;
      });
    } catch (e) {
      debugPrint("New user or error loading profile: $e");
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        await ApiService.saveProfile({
          "email": widget.email,
          "name": _nameController.text,
          "passion": _passionController.text,
          "study_year": _studyYear,
          "degree": _degreeController.text,
          "department": _deptController.text,
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile saved successfully!")),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error saving profile: $e")),
          );
        }
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Profile"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Customize Your Preferences",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
              const SizedBox(height: 8),
              const Text("We'll show you opportunities based on your profile."),
              const SizedBox(height: 32),
              
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter your name" : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _passionController,
                decoration: const InputDecoration(
                  labelText: "Passion (e.g. UI/UX, AI, Web Dev)",
                  border: OutlineInputBorder(),
                  helperText: "We'll prioritize keywords in your passion.",
                ),
                validator: (v) => v!.isEmpty ? "What are you passionate about?" : null,
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<int>(
                value: _studyYear,
                decoration: const InputDecoration(labelText: "Year of Study", border: OutlineInputBorder()),
                items: [1, 2, 3, 4].map((y) => DropdownMenuItem(value: y, child: Text("Year $y"))).toList(),
                onChanged: (val) => setState(() => _studyYear = val!),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _degreeController,
                decoration: const InputDecoration(labelText: "Degree (e.g. B.Tech, MBA)", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter your degree" : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _deptController,
                decoration: const InputDecoration(labelText: "Department (e.g. CSE, Finance)", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter your department" : null,
              ),
              const SizedBox(height: 32),
              
              ElevatedButton(
                onPressed: _isSaving ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: _isSaving 
                  ? const CircularProgressIndicator(color: Colors.white) 
                  : const Text("SAVE PROFILE", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
