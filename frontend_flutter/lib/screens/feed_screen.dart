import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class FeedScreen extends StatefulWidget {
  final String email;
  const FeedScreen({super.key, required this.email});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  List<dynamic> allData = [];
  List<dynamic> filteredData = [];
  bool isLoading = true;
  String error = "";

  // Filter States
  String? filterCategory;
  String? filterReward;
  String? filterSource;
  String? filterSkill;
  DateTime? filterDeadline;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      isLoading = true;
      error = "";
    });
    try {
      final res = await ApiService.fetchRecommendations(widget.email);
      setState(() {
        allData = res;
        _applyFilters();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  void _applyFilters() {
    setState(() {
      filteredData = allData.where((item) {
        final categoryMatch = filterCategory == null || item['category'] == filterCategory;
        final rewardMatch = filterReward == null || 
            (item['reward']?.toString().toLowerCase().contains(filterReward!.toLowerCase()) ?? false);
        final sourceMatch = filterSource == null || item['source'] == filterSource;
        
        // Key Skills / Tags match
        final tags = (item['tags'] as List? ?? []).map((t) => t.toString().toLowerCase()).toList();
        final skillMatch = filterSkill == null || 
            tags.any((t) => t.contains(filterSkill!.toLowerCase()));

        // Deadline match (Show items with deadline >= selected date)
        bool deadlineMatch = true;
        if (filterDeadline != null && item['deadline'] != null) {
          try {
            final itemDate = DateTime.parse(item['deadline']);
            deadlineMatch = itemDate.isAfter(filterDeadline!) || itemDate.isAtSameMomentAs(filterDeadline!);
          } catch (_) {}
        }

        // Search match
        final search = _searchController.text.toLowerCase();
        final searchMatch = search.isEmpty || 
            (item['event_name']?.toString().toLowerCase().contains(search) ?? false);

        return categoryMatch && rewardMatch && sourceMatch && skillMatch && deadlineMatch && searchMatch;
      }).toList();
    });
  }

  void _resetFilters() {
    setState(() {
      filterCategory = null;
      filterReward = null;
      filterSource = null;
      filterSkill = null;
      filterDeadline = null;
      _searchController.clear();
      _applyFilters();
    });
  }

  Future<void> _launchURL(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint("Launch error: $e");
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Advanced Filters", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      TextButton(onPressed: () { _resetFilters(); Navigator.pop(context); }, child: const Text("Reset All"))
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Category Filter
                  _buildDropdown("Category", filterCategory, ["Hackathon", "Internship", "Job"], (val) {
                    setModalState(() => filterCategory = val);
                  }),
                  
                  // Reward Keyword
                  _buildTextField("Reward Type (e.g. Cash, Stipend)", (val) => filterReward = val, initial: filterReward),
                  
                  // Skill Keyword
                  _buildTextField("Key Skills / Tags", (val) => filterSkill = val, initial: filterSkill),

                  // Source Filter
                  _buildDropdown("Source", filterSource, ["Unstop", "Internshala", "Indeed"], (val) {
                    setModalState(() => filterSource = val);
                  }),

                  // Deadline Filter
                  ListTile(
                    title: Text(filterDeadline == null ? "Select Deadline After" : "Deadline After: ${DateFormat('yyyy-MM-dd').format(filterDeadline!)}"),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2027),
                      );
                      if (picked != null) {
                        setModalState(() => filterDeadline = picked);
                      }
                    },
                  ),

                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () { _applyFilters(); Navigator.pop(context); },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A11CB), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: const Text("APPLY FILTERS", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDropdown(String label, String? current, List<String> options, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: current,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTextField(String label, Function(String) onChanged, {String? initial}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        onChanged: (val) {
          onChanged(val);
          setState(() {}); // Ensure parent state knows about the change
        },
        controller: TextEditingController(text: initial)..selection = TextSelection.collapsed(offset: initial?.length ?? 0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Discovery Feed", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF6A11CB), Color(0xFF2575FC)]))),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.filter_list_rounded), onPressed: _showFilterSheet),
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: load),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by event name...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              ),
              onChanged: (_) => _applyFilters(),
            ),
          ),
          
          // Active Filter Chips (if any)
          if (filterCategory != null || filterSource != null || filterDeadline != null)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (filterCategory != null) _activeFilterChip(filterCategory!, () => setState(() { filterCategory = null; _applyFilters(); })),
                  if (filterSource != null) _activeFilterChip(filterSource!, () => setState(() { filterSource = null; _applyFilters(); })),
                  if (filterDeadline != null) _activeFilterChip("Date: ${DateFormat('MM/dd').format(filterDeadline!)}", () => setState(() { filterDeadline = null; _applyFilters(); })),
                ],
              ),
            ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredData.isEmpty
                    ? const Center(child: Text("No matching opportunities found."))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredData.length,
                        itemBuilder: (_, i) {
                          final item = filteredData[i];
                          return _buildOpportunityCard(item);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _activeFilterChip(String label, VoidCallback onDeleted) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 8),
      child: Chip(
        label: Text(label, style: const TextStyle(fontSize: 12, color: Colors.white)),
        backgroundColor: const Color(0xFF2575FC),
        deleteIcon: const Icon(Icons.close, size: 14, color: Colors.white),
        onDeleted: onDeleted,
      ),
    );
  }

  Widget _buildOpportunityCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(item['event_name'] ?? 'No Name', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF1A237E))),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text("${item['category']} • ${item['source']}", style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.emoji_events_outlined, size: 14, color: Colors.green),
                const SizedBox(width: 4),
                Expanded(child: Text(item['reward'] ?? "Certificate", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12))),
              ],
            ),
            const SizedBox(height: 4),
            Text("Deadline: ${item['deadline']}", style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF2575FC)),
        onTap: () => _showEventDetails(item),
      ),
    );
  }

  void _showEventDetails(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 24),
              Text(item['event_name'] ?? 'Details', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text("Reward: ${item['reward']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              Text("Deadline: ${item['deadline']}", style: const TextStyle(color: Colors.redAccent)),
              const SizedBox(height: 16),
              const Text("Tags:", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: (item['tags'] as List? ?? []).map((t) => Chip(label: Text(t.toString()))).toList()),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => _launchURL(item['apply_link']),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: const Color(0xFF6A11CB), foregroundColor: Colors.white),
                child: const Text("APPLY ON WEBSITE"),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}
