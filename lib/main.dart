import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const HealthFitnessApp());
}

class HealthFitnessApp extends StatelessWidget {
  const HealthFitnessApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Health & Fitness Tracker',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int steps = 0;
  double waterIntake = 0.0;
  int calories = 0;
  int dailyStepGoal = 5000;
  int dailyCalorieGoal = 2000;
  List<String> logs = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      steps = prefs.getInt('steps') ?? 0;
      waterIntake = prefs.getDouble('waterIntake') ?? 0.0;
      calories = prefs.getInt('calories') ?? 0;
      logs = List<String>.from(jsonDecode(prefs.getString('logs') ?? '[]'));
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('steps', steps);
    prefs.setDouble('waterIntake', waterIntake);
    prefs.setInt('calories', calories);
    prefs.setString('logs', jsonEncode(logs));
  }

  String getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : now.hour;
    final suffix = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    return "$hour:$minute $suffix";
  }

  void addStep() {
    setState(() {
      steps++;
      logs.add("${getCurrentTime()}: Step taken");
    });
    _saveData();
  }

  void addWater() {
    setState(() {
      waterIntake += 0.25;
      logs.add("${getCurrentTime()}: 250ml water drunk");
    });
    _saveData();
  }

  void addCalories(int amount) {
    setState(() {
      calories += amount;
      logs.add("${getCurrentTime()}: $amount kcal added");
    });
    _saveData();
  }

  void resetDay() {
    setState(() {
      steps = 0;
      waterIntake = 0.0;
      calories = 0;
      logs.add("${getCurrentTime()}: Day reset");
    });
    _saveData();
  }

  void navigateToBMIScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BmiScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Steps: $steps / $dailyStepGoal', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: addStep,
              child: const Text('Add Step'),
            ),
            const SizedBox(height: 20),
            Text('Water Intake: ${waterIntake.toStringAsFixed(2)} L', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: addWater,
              child: const Text('Drink 250ml Water'),
            ),
            const SizedBox(height: 20),
            Text('Calories: $calories / $dailyCalorieGoal', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => addCalories(100),
                  child: const Text('+100 kcal'),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => addCalories(250),
                  child: const Text('+250 kcal'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: resetDay,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Reset Day'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: navigateToBMIScreen,
              child: const Text('Go to BMI Calculator'),
            ),
            const SizedBox(height: 30),
            const Text('Activity Log:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: logs.length,
                itemBuilder: (context, index) => ListTile(
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(logs[index]),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class BmiScreen extends StatefulWidget {
  const BmiScreen({Key? key}) : super(key: key);

  @override
  _BmiScreenState createState() => _BmiScreenState();
}

class _BmiScreenState extends State<BmiScreen> {
  double height = 0.0;
  double weight = 0.0;
  String result = '';

  void calculateBMI() {
    if (height > 0 && weight > 0) {
      final bmi = weight / ((height / 100) * (height / 100));
      setState(() {
        result = 'Your BMI is ${bmi.toStringAsFixed(2)}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BMI Calculator')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Height (cm)'),
            onChanged: (val) => height = double.tryParse(val) ?? 0.0,
          ),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Weight (kg)'),
            onChanged: (val) => weight = double.tryParse(val) ?? 0.0,
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: calculateBMI, child: const Text('Calculate')),
          const SizedBox(height: 20),
          Text(result, style: const TextStyle(fontSize: 18)),
        ]),
      ),
    );
  }
}
