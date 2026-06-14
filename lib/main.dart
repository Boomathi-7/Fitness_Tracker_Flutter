import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
          primary: const Color(0xFF6366F1),
          surface: const Color(0xFF0F172A),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        cardTheme: const CardThemeData(
          color: Color(0xFF1E293B),
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// Data Model
class Activity {
  final String id;
  final String type;
  final int duration; // in minutes
  final double weight; // in kg
  final double calories; // calculated value
  final DateTime timestamp;

  Activity({
    required this.id,
    required this.type,
    required this.duration,
    required this.weight,
    required this.calories,
    required this.timestamp,
  });

  Activity copyWith({
    String? type,
    int? duration,
    double? weight,
    double? calories,
    DateTime? timestamp,
  }) {
    return Activity(
      id: id,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      weight: weight ?? this.weight,
      calories: calories ?? this.calories,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

// Activity Metadata Mapping
class ActivityMeta {
  final String type;
  final double met;
  final IconData icon;
  final Color primaryColor;
  final List<Color> gradientColors;

  const ActivityMeta({
    required this.type,
    required this.met,
    required this.icon,
    required this.primaryColor,
    required this.gradientColors,
  });
}

const Map<String, ActivityMeta> activityTypes = {
  'Walking': ActivityMeta(
    type: 'Walking',
    met: 3.5,
    icon: Icons.directions_walk,
    primaryColor: Color(0xFF10B981),
    gradientColors: [Color(0xFF10B981), Color(0xFF059669)],
  ),
  'Running': ActivityMeta(
    type: 'Running',
    met: 8.0,
    icon: Icons.directions_run,
    primaryColor: Color(0xFFF43F5E),
    gradientColors: [Color(0xFFF43F5E), Color(0xFFE11D48)],
  ),
  'Cycling': ActivityMeta(
    type: 'Cycling',
    met: 6.0,
    icon: Icons.directions_bike,
    primaryColor: Color(0xFF06B6D4),
    gradientColors: [Color(0xFF06B6D4), Color(0xFF0891B2)],
  ),
  'Swimming': ActivityMeta(
    type: 'Swimming',
    met: 6.0,
    icon: Icons.pool,
    primaryColor: Color(0xFF3B82F6),
    gradientColors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
  ),
  'Yoga': ActivityMeta(
    type: 'Yoga',
    met: 2.5,
    icon: Icons.self_improvement,
    primaryColor: Color(0xFF8B5CF6),
    gradientColors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
  ),
};

// Calorie Calculator Helper
double calculateCaloriesBurned(String type, int duration, double weight) {
  final meta = activityTypes[type];
  if (meta == null) return 0.0;
  return meta.met * weight * (duration / 60.0);
}

// Date formatter helper (Relative time format)
String _formatTimestamp(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final dateToCheck = DateTime(dt.year, dt.month, dt.day);

  final hour = dt.hour.toString().padLeft(2, '0');
  final minute = dt.minute.toString().padLeft(2, '0');
  final timeStr = "$hour:$minute";

  if (dateToCheck == today) {
    return "Today, $timeStr";
  } else if (dateToCheck == yesterday) {
    return "Yesterday, $timeStr";
  } else {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${months[dt.month - 1]} ${dt.day}, $timeStr";
  }
}

// Duration Formatter Helper
String _formatTotalDuration(int totalMins) {
  final hours = totalMins ~/ 60;
  final mins = totalMins % 60;
  return '${hours}h ${mins}m';
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Activity> _activities = [];
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  double _userWeight = 70.0;
  int _calorieGoal = 2000;

  // Calculate Aggregates
  double get _totalCalories => _activities.fold(0.0, (sum, item) => sum + item.calories);
  int get _totalDuration => _activities.fold(0, (sum, item) => sum + item.duration);
  int get _totalActivitiesCount => _activities.length;

  // Load Seed Mock Data
  void _loadSampleData() {
    _clearAll(); // Clear existing first

    final samples = [
      Activity(
        id: '1',
        type: 'Running',
        duration: 30,
        weight: _userWeight,
        calories: calculateCaloriesBurned('Running', 30, _userWeight),
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      Activity(
        id: '2',
        type: 'Cycling',
        duration: 45,
        weight: _userWeight,
        calories: calculateCaloriesBurned('Cycling', 45, _userWeight),
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      Activity(
        id: '3',
        type: 'Yoga',
        duration: 60,
        weight: _userWeight,
        calories: calculateCaloriesBurned('Yoga', 60, _userWeight),
        timestamp: DateTime.now().subtract(const Duration(hours: 24)),
      ),
    ];

    // Cascade entry slide-in
    Future.microtask(() async {
      for (int i = 0; i < samples.length; i++) {
        await Future.delayed(const Duration(milliseconds: 150));
        if (!mounted) return;
        setState(() {
          _activities.add(samples[i]);
        });
        _listKey.currentState?.insertItem(
          _activities.length - 1,
          duration: const Duration(milliseconds: 300),
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sample activities loaded successfully'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Clear All Entries
  void _clearAll() {
    if (_activities.isEmpty) return;

    final count = _activities.length;
    for (int i = count - 1; i >= 0; i--) {
      final removedItem = _activities[i];
      _listKey.currentState?.removeItem(
        i,
        (context, animation) => _buildActivityTile(removedItem, animation, isRemoving: true),
        duration: const Duration(milliseconds: 200),
      );
    }
    setState(() {
      _activities.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cleared all activities'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Delete Individual Entry
  void _deleteActivity(int index) {
    if (index < 0 || index >= _activities.length) return;
    
    final removedItem = _activities[index];
    _listKey.currentState?.removeItem(
      index,
      (context, animation) => _buildActivityTile(removedItem, animation, isRemoving: true),
      duration: const Duration(milliseconds: 300),
    );
    setState(() {
      _activities.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${removedItem.type} (${removedItem.calories.round()} kcal)'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          textColor: const Color(0xFF8B5CF6),
          onPressed: () {
            // Undo insert back at same index if list hasn't cleared
            setState(() {
              _activities.insert(index, removedItem);
            });
            _listKey.currentState?.insertItem(
              index,
              duration: const Duration(milliseconds: 300),
            );
          },
        ),
      ),
    );
  }

  // Open Dialog to Add/Edit Activity
  void _showActivityDialog({Activity? activityToEdit}) {
    final isEditMode = activityToEdit != null;
    final formKey = GlobalKey<FormState>();

    String selectedType = activityToEdit?.type ?? 'Walking';
    final durationController = TextEditingController(
      text: activityToEdit?.duration.toString() ?? '',
    );
    final weightController = TextEditingController(
      text: activityToEdit?.weight.toString() ?? _userWeight.round().toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E293B),
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(
                    isEditMode ? Icons.edit_note : Icons.add_box_outlined,
                    color: const Color(0xFF6366F1),
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isEditMode ? 'Edit Activity' : 'Add Activity',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
                  ),
                ],
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Type Dropdown
                      DropdownButtonFormField<String>(
                        dropdownColor: const Color(0xFF1E293B),
                        initialValue: selectedType,
                        items: activityTypes.keys.map((type) {
                          final meta = activityTypes[type]!;
                          return DropdownMenuItem(
                            value: type,
                            child: Row(
                              children: [
                                Icon(meta.icon, color: meta.primaryColor, size: 20),
                                const SizedBox(width: 12),
                                Text(type, style: const TextStyle(color: Colors.white)),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedType = val;
                            });
                          }
                        },
                        decoration: InputDecoration(
                          labelText: 'Activity Type',
                          labelStyle: TextStyle(color: Colors.grey[400]),
                          filled: true,
                          fillColor: const Color(0xFF0F172A),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[800]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Duration TextFormField
                      TextFormField(
                        controller: durationController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Duration (minutes)',
                          labelStyle: TextStyle(color: Colors.grey[400]),
                          filled: true,
                          fillColor: const Color(0xFF0F172A),
                          prefixIcon: Icon(Icons.access_time, color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[800]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.redAccent),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter duration';
                          }
                          final duration = int.tryParse(value);
                          if (duration == null || duration <= 0) {
                            return 'Must be a positive number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Weight TextFormField
                      TextFormField(
                        controller: weightController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Weight (kg)',
                          labelStyle: TextStyle(color: Colors.grey[400]),
                          filled: true,
                          fillColor: const Color(0xFF0F172A),
                          prefixIcon: Icon(Icons.scale_outlined, color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[800]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.redAccent),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter weight';
                          }
                          final weight = double.tryParse(value);
                          if (weight == null || weight <= 0) {
                            return 'Must be a positive number';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel', style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w500)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final duration = int.parse(durationController.text);
                      final weight = double.parse(weightController.text);
                      final calories = calculateCaloriesBurned(selectedType, duration, weight);

                      if (isEditMode) {
                        final updated = activityToEdit.copyWith(
                          type: selectedType,
                          duration: duration,
                          weight: weight,
                          calories: calories,
                        );
                        final index = _activities.indexWhere((e) => e.id == activityToEdit.id);
                        if (index != -1) {
                          setState(() {
                            _activities[index] = updated;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Activity updated successfully'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      } else {
                        final newActivity = Activity(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          type: selectedType,
                          duration: duration,
                          weight: weight,
                          calories: calories,
                          timestamp: DateTime.now(),
                        );
                        setState(() {
                          _activities.add(newActivity);
                        });
                        _listKey.currentState?.insertItem(
                          _activities.length - 1,
                          duration: const Duration(milliseconds: 300),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Activity added successfully'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text(isEditMode ? 'Save' : 'Add', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Dynamic list builder helper
  Widget _buildActivityTile(Activity activity, Animation<double> animation, {bool isRemoving = false}) {
    final offsetAnimation = animation.drive(
      Tween<Offset>(
        begin: isRemoving ? const Offset(-1.0, 0.0) : const Offset(1.0, 0.0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
    );

    return SlideTransition(
      position: offsetAnimation,
      child: FadeTransition(
        opacity: animation,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: _ActivityListTile(
            activity: activity,
            onDelete: isRemoving
                ? null
                : () {
                    final idx = _activities.indexOf(activity);
                    if (idx != -1) _deleteActivity(idx);
                  },
            onTap: isRemoving ? null : () => _showActivityDialog(activityToEdit: activity),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.fitness_center, color: Color(0xFF6366F1)),
            SizedBox(width: 8),
            Text(
              'Fitness Tracker',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_add, color: Color(0xFF10B981)),
            tooltip: 'Load Sample Data',
            onPressed: _loadSampleData,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Color(0xFFF43F5E)),
            tooltip: 'Clear All',
            onPressed: _clearAll,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              // Daily progress card
              _DailyProgressCard(
                caloriesBurned: _totalCalories,
                calorieGoal: _calorieGoal,
              ),
              const SizedBox(height: 12),
              // Stats Row
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Total Calories',
                      value: '${_totalCalories.round()} kcal',
                      icon: Icons.local_fire_department_rounded,
                      iconColor: const Color(0xFFF59E0B),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatCard(
                      title: 'Total Duration',
                      value: _formatTotalDuration(_totalDuration),
                      icon: Icons.access_time_filled_rounded,
                      iconColor: const Color(0xFF06B6D4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatCard(
                      title: 'Activities',
                      value: '$_totalActivitiesCount log${_totalActivitiesCount == 1 ? '' : 's'}',
                      icon: Icons.event_note_rounded,
                      iconColor: const Color(0xFF8B5CF6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Profile Controls Quick Bar
              _ProfileQuickBar(
                currentWeight: _userWeight,
                currentGoal: _calorieGoal,
                onWeightChanged: (newWeight) {
                  setState(() {
                    _userWeight = newWeight;
                  });
                },
                onGoalChanged: (newGoal) {
                  setState(() {
                    _calorieGoal = newGoal;
                  });
                },
              ),
              const Divider(color: Color(0xFF1E293B), height: 24, thickness: 1),
              // History Section Title
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Activity History',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (_activities.isNotEmpty)
                      Text(
                        'Long-press tile to edit',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              // History Log List
              Expanded(
                child: _activities.isEmpty
                    ? _EmptyStateCard(onLoadSampleData: _loadSampleData)
                    : AnimatedList(
                        key: _listKey,
                        initialItemCount: _activities.length,
                        itemBuilder: (context, index, animation) {
                          // Boundary protection
                          if (index >= _activities.length) return const SizedBox.shrink();
                          return _buildActivityTile(_activities[index], animation);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showActivityDialog(),
        backgroundColor: const Color(0xFF6366F1),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}

// Stats Card Component
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Daily Progress Card Component
class _DailyProgressCard extends StatelessWidget {
  final double caloriesBurned;
  final int calorieGoal;

  const _DailyProgressCard({
    required this.caloriesBurned,
    required this.calorieGoal,
  });

  @override
  Widget build(BuildContext context) {
    final double percent = calorieGoal > 0 ? (caloriesBurned / calorieGoal) : 0.0;
    final displayPercent = (percent * 100).toStringAsFixed(0);
    final isGoalAchieved = percent >= 1.0;

    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1E293B),
              const Color(0xD91E293B),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: isGoalAchieved ? const Color(0x6610B981) : Colors.grey[850]!,
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: CircularProgressIndicator(
                    value: percent.clamp(0.0, 1.0),
                    strokeWidth: 7,
                    backgroundColor: const Color(0xFF0F172A),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isGoalAchieved ? const Color(0xFF10B981) : const Color(0xFF6366F1),
                    ),
                  ),
                ),
                Text(
                  "$displayPercent%",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isGoalAchieved ? const Color(0xFF10B981) : Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isGoalAchieved ? "Goal Achieved! 🎉" : "Daily Progress",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isGoalAchieved ? const Color(0xFF10B981) : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${caloriesBurned.round()} / $calorieGoal kcal",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isGoalAchieved
                        ? "Great work pushing your limits!"
                        : "${(calorieGoal - caloriesBurned).round()} kcal remaining",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Profile Adjustments Controller Component
class _ProfileQuickBar extends StatelessWidget {
  final double currentWeight;
  final int currentGoal;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<int> onGoalChanged;

  const _ProfileQuickBar({
    required this.currentWeight,
    required this.currentGoal,
    required this.onWeightChanged,
    required this.onGoalChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Card(
              color: const Color(0xFF0F172A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[850]!, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Weight",
                      style: TextStyle(fontSize: 11, color: Colors.grey[400], fontWeight: FontWeight.w500),
                    ),
                    Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.remove_circle_outline, size: 18, color: Color(0xFF6366F1)),
                          onPressed: () {
                            if (currentWeight > 15) onWeightChanged(currentWeight - 1);
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: Text(
                            "${currentWeight.round()} kg",
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.add_circle_outline, size: 18, color: Color(0xFF6366F1)),
                          onPressed: () {
                            if (currentWeight < 250) onWeightChanged(currentWeight + 1);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Card(
              color: const Color(0xFF0F172A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[850]!, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Goal",
                      style: TextStyle(fontSize: 11, color: Colors.grey[400], fontWeight: FontWeight.w500),
                    ),
                    Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.remove_circle_outline, size: 18, color: Color(0xFF6366F1)),
                          onPressed: () {
                            if (currentGoal > 500) onGoalChanged(currentGoal - 100);
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: Text(
                            "$currentGoal kcal",
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.add_circle_outline, size: 18, color: Color(0xFF6366F1)),
                          onPressed: () {
                            if (currentGoal < 10000) onGoalChanged(currentGoal + 100);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// List Tile Component
class _ActivityListTile extends StatelessWidget {
  final Activity activity;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const _ActivityListTile({
    required this.activity,
    this.onDelete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final meta = activityTypes[activity.type] ?? activityTypes['Walking']!;
    final formattedTime = _formatTimestamp(activity.timestamp);

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey[850]!, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: meta.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(
                  meta.icon,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          activity.type,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "• $formattedTime",
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 3),
                        Text(
                          "${activity.duration} min",
                          style: TextStyle(fontSize: 11, color: Colors.grey[300]),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.scale_outlined, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 3),
                        Text(
                          "${activity.weight.round()} kg",
                          style: TextStyle(fontSize: 11, color: Colors.grey[300]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department,
                        color: Color(0xFFF59E0B),
                        size: 14,
                      ),
                      const SizedBox(width: 1),
                      Text(
                        "${activity.calories.round()} kcal",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFEF4444)),
                      onPressed: onDelete,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Empty State Card Component
class _EmptyStateCard extends StatelessWidget {
  final VoidCallback onLoadSampleData;

  const _EmptyStateCard({required this.onLoadSampleData});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(8.0),
          padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[850]!, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12.0),
                decoration: const BoxDecoration(
                  color: Color(0x1A6366F1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.fitness_center_outlined,
                  size: 36,
                  color: Color(0xFF6366F1),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "No Activities Logged Yet",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Start tracking your fitness journey today. Add your activities using the '+' button below or load sample data to see how calculations work.",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[400],
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                icon: const Icon(Icons.playlist_add, size: 16),
                label: const Text("Load Sample Data", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: onLoadSampleData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
