
import 'dart:async';
import 'package:flutter/material.dart';
import 'services/api_service.dart';

void main() {
  runApp(const OfficeSaveApp());
}

class OfficeSaveApp extends StatelessWidget {
  const OfficeSaveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OfficeSave',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087F65),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

// Compatibility wrapper for the default Flutter widget test.
class MyApp extends OfficeSaveApp {
  const MyApp({super.key});
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color primaryColor = Color(0xFF087F65);
  static const Color darkColor = Color(0xFF172B27);

  Map<String, dynamic> dashboard = {};
  Map<String, dynamic> energy = {};
  Map<String, dynamic> settings = {};

  bool isLoading = true;
  bool isUpdating = false;
  String? errorMessage;

  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();
    loadData();

    // Refresh dashboard data every 5 seconds.
    refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => loadData(),
    );
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> loadData() async {
    try {
      final results = await Future.wait([
        ApiService.getDashboard(),
        ApiService.getEnergy(),
        ApiService.getSettings(),
      ]);

      if (!mounted) return;

      setState(() {
        dashboard = Map<String, dynamic>.from(
          results[0]['data'] ?? {},
        );
        energy = Map<String, dynamic>.from(
          results[1]['data'] ?? {},
        );
        settings = Map<String, dynamic>.from(
          results[2]['data'] ?? {},
        );

        isLoading = false;
        errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = error.toString();
      });
    }
  }

  Future<void> updateSetting(Map<String, dynamic> body) async {
    if (isUpdating) return;

    setState(() {
      isUpdating = true;
    });

    try {
      await ApiService.updateSettings(body);
      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings updated successfully'),
          backgroundColor: primaryColor,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && dashboard.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: primaryColor,
          ),
        ),
      );
    }

    final lightOn = dashboard['lightStatus'] == true;
    final motionDetected = dashboard['motionDetected'] == true;
    final mode = dashboard['mode']?.toString() ?? 'AUTO';

    final intensity = dashboard['lightIntensity'];
    final wattage = settings['lightWattage'] ?? 20;
    final threshold = settings['darknessThreshold'] ?? 2000;
    final delay = settings['autoOffDelaySeconds'] ?? 60;
    final rate = settings['electricityRate'] ?? 8;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.lightbulb_outline,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'OfficeSave',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: darkColor,
                            ),
                          ),
                          Text(
                            'Smart Office Lighting',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
IconButton(
  onPressed: loadData,
  icon: const Icon(Icons.refresh),
  tooltip: 'Refresh',
),
IconButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    ).then((_) => loadData());
  },
  icon: const Icon(Icons.settings_outlined),
  tooltip: 'Settings',
),
IconButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SensorSimulatorScreen(),
      ),
    ).then((_) => loadData());
  },
  icon: const Icon(Icons.science_outlined),
  tooltip: 'Sensor Simulator',
),
                  ],
                ),

                const SizedBox(height: 28),

                const Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Monitor and manage your office lighting.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),

                if (errorMessage != null) ...[
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Connection issue: $errorMessage',
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 22),

                // Light status
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF087F65),
                        Color(0xFF075B4B),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'CURRENT LIGHT STATUS',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _StatusPill(text: mode),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Container(
                            height: 65,
                            width: 65,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              lightOn
                                  ? Icons.lightbulb
                                  : Icons.lightbulb_outline,
                              size: 36,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 17),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lightOn ? 'LIGHT ON' : 'LIGHT OFF',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lightOn
                                    ? 'Lighting is active'
                                    : 'Lighting is inactive',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Divider(color: Colors.white30),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.sensors,
                            color: Colors.white70,
                            size: 17,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            motionDetected
                                ? 'Motion detected'
                                : 'No motion detected',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Controls
                const Text(
                  'Light Controls',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 13),

                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Operating Mode',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _ModeButton(
                              label: 'AUTO',
                              selected: mode == 'AUTO',
                              onPressed: isUpdating
                                  ? null
                                  : () => updateSetting({
                                        'mode': 'AUTO',
                                      }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ModeButton(
                              label: 'MANUAL',
                              selected: mode == 'MANUAL',
                              onPressed: isUpdating
                                  ? null
                                  : () => updateSetting({
                                        'mode': 'MANUAL',
                                      }),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 17),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Manual Light Switch',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Switch(
                            value: dashboard['manualLightStatus'] == true,
                            activeThumbColor: primaryColor,
                            onChanged: isUpdating
                                ? null
                                : (value) {
                                    if (mode != 'MANUAL') {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Switch to MANUAL mode first',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    updateSetting({
                                      'manualLightStatus': value,
                                    });
                                  },
                          ),
                        ],
                      ),
                      if (isUpdating)
                        const LinearProgressIndicator(
                          color: primaryColor,
                        ),
                      const SizedBox(height: 5),
                      const Text(
                        'Manual switch works only in MANUAL mode.',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Sensor readings
                const Text(
                  'Live Sensor Readings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 13),

                Row(
                  children: [
                    Expanded(
                      child: _SensorCard(
                        icon: Icons.directions_walk,
                        title: 'Motion',
                        value: motionDetected ? 'Detected' : 'No Motion',
                        subtitle: 'PIR sensor',
                        iconColor: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SensorCard(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Light Intensity',
                        value: intensity?.toString() ?? '--',
                        subtitle: 'LDR reading',
                        iconColor: Colors.amber,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // Energy overview
                const Text(
                  'Energy Overview',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 13),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.bolt,
                            color: primaryColor,
                            size: 25,
                          ),
                          SizedBox(width: 9),
                          Text(
                            'Total Energy Consumed',
                            style: TextStyle(
                              color: darkColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 17),
                      Text(
                        '${energy['totalEnergyConsumedKWh'] ?? 0} kWh',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: darkColor,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Today: ${energy['todayEnergyConsumedKWh'] ?? 0} kWh',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Divider(),
                      const SizedBox(height: 10),
                      _EnergyRow(
                        label: 'Total Estimated Cost',
                        value: '₹${energy['totalEstimatedCost'] ?? 0}',
                      ),
                      const SizedBox(height: 10),
                      _EnergyRow(
                        label: "Today's Estimated Cost",
                        value: '₹${energy['todayEstimatedCost'] ?? 0}',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Configuration
                const Text(
                  'Current Configuration',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 13),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _ConfigRow(
                        label: 'Light Wattage',
                        value: '$wattage W',
                      ),
                      _ConfigRow(
                        label: 'Darkness Threshold',
                        value: '$threshold',
                      ),
                      _ConfigRow(
                        label: 'Auto Off Delay',
                        value: '$delay seconds',
                      ),
                      _ConfigRow(
                        label: 'Electricity Rate',
                        value: '₹$rate / kWh',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    'OfficeSave IoT • Smart Energy Management',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String text;

  const _StatusPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  const _ModeButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor:
            selected ? const Color(0xFF087F65) : Colors.white,
        foregroundColor: selected ? Colors.white : const Color(0xFF087F65),
        side: const BorderSide(color: Color(0xFF087F65)),
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(label),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color iconColor;

  const _SensorCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 27),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: _DashboardScreenState.darkColor,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class _EnergyRow extends StatelessWidget {
  final String label;
  final String value;

  const _EnergyRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: _DashboardScreenState.darkColor,
          ),
        ),
      ],
    );
  }
}

class _ConfigRow extends StatelessWidget {
  final String label;
  final String value;

  const _ConfigRow({
    required this.label,
    required this.value,
  });

@override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _DashboardScreenState.darkColor,
            ),
          ),
        ],
      ),
    );
  }
}


class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color primaryColor = Color(0xFF087F65);

  final _formKey = GlobalKey<FormState>();
  final _wattageController = TextEditingController();
  final _thresholdController = TextEditingController();
  final _delayController = TextEditingController();
  final _rateController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _wattageController.dispose();
    _thresholdController.dispose();
    _delayController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final response = await ApiService.getSettings();
      final data = Map<String, dynamic>.from(response['data'] ?? {});

      if (!mounted) return;
      setState(() {
        _wattageController.text =
            (data['lightWattage'] ?? 30).toString();
        _thresholdController.text =
            (data['darknessThreshold'] ?? 2000).toString();
        _delayController.text =
            (data['autoOffDelaySeconds'] ?? 60).toString();
        _rateController.text =
            (data['electricityRate'] ?? 8).toString();
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load settings: $error';
      });
    }
  }

  String? _validateNumber(
    String? value, {
    required String label,
    required double minimum,
    required double maximum,
    bool allowDecimal = false,
  }) {
    final parsed = allowDecimal
        ? double.tryParse(value?.trim() ?? '')
        : int.tryParse(value?.trim() ?? '')?.toDouble();

    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid ${allowDecimal ? 'number' : 'whole number'}';
    }
    if (parsed < minimum || parsed > maximum) {
      return '$label must be between $minimum and $maximum';
    }
    return null;
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await ApiService.updateSettings({
        'lightWattage': double.parse(_wattageController.text.trim()),
        'darknessThreshold': int.parse(_thresholdController.text.trim()),
        'autoOffDelaySeconds': int.parse(_delayController.text.trim()),
        'electricityRate': double.parse(_rateController.text.trim()),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved successfully'),
          backgroundColor: primaryColor,
        ),
      );
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to save settings: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String suffix,
    required double minimum,
    required double maximum,
    bool allowDecimal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(
          decimal: allowDecimal,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixText: suffix,
          filled: true,
          fillColor: const Color(0xFFF5F7F6),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE2E8E5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: primaryColor, width: 1.5),
          ),
        ),
        validator: (value) => _validateNumber(
          value,
          label: label,
          minimum: minimum,
          maximum: maximum,
          allowDecimal: allowDecimal,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: primaryColor),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Lighting Configuration',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF172B27),
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Adjust how the automatic lighting system behaves.',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 22),
                    _numberField(
                      controller: _wattageController,
                      label: 'Light Wattage',
                      hint: '30',
                      suffix: 'W',
                      minimum: 1,
                      maximum: 1000,
                      allowDecimal: true,
                    ),
                    _numberField(
                      controller: _thresholdController,
                      label: 'Darkness Threshold',
                      hint: '2000',
                      suffix: '(0–4095)',
                      minimum: 0,
                      maximum: 4095,
                    ),
                    _numberField(
                      controller: _delayController,
                      label: 'Auto-OFF Delay',
                      hint: '60',
                      suffix: 'seconds',
                      minimum: 1,
                      maximum: 86400,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Electricity Configuration',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF172B27),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _numberField(
                      controller: _rateController,
                      label: 'Electricity Rate',
                      hint: '8',
                      suffix: '₹ / kWh',
                      minimum: 0,
                      maximum: 100000,
                      allowDecimal: true,
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveSettings,
                        icon: _isSaving
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _isSaving ? 'Saving...' : 'Save Settings',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Changes are saved to the backend and used by the '
                      'lighting and energy calculations.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class SensorSimulatorScreen extends StatefulWidget {
  const SensorSimulatorScreen({super.key});

  @override
  State<SensorSimulatorScreen> createState() =>
      _SensorSimulatorScreenState();
}

class _SensorSimulatorScreenState
    extends State<SensorSimulatorScreen> {
  bool motionDetected = false;
  double lightIntensity = 1000;

  bool isSending = false;
  String resultMessage = 'No readings submitted yet.';
  bool? resultingLightStatus;

  Future<void> sendReading() async {
    setState(() {
      isSending = true;
      resultMessage = 'Sending sensor reading...';
    });

    try {
      final response = await ApiService.sendSensorReading(
        motionDetected: motionDetected,
        lightIntensity: lightIntensity,
      );

      final data = response['data'] as Map<String, dynamic>;
      final lightStatus = data['lightStatus'] == true;

      if (!mounted) return;

      setState(() {
        resultingLightStatus = lightStatus;
        resultMessage = lightStatus
            ? 'Reading received. Light is ON.'
            : 'Reading received. Light is OFF.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        resultMessage = 'Failed to send reading: $error';
        resultingLightStatus = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sensor Simulator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Test your IoT sensors',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B27),
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Simulate PIR and LDR readings without physical hardware.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 25),

            // Motion sensor
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.directions_walk,
                        color: Colors.orange,
                        size: 27,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'PIR Motion Sensor',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Motion Detected'),
                    subtitle: Text(
                      motionDetected
                          ? 'Someone is present'
                          : 'No movement detected',
                    ),
                    value: motionDetected,
                    activeThumbColor: const Color(0xFF087F65),
                    onChanged: (value) {
                      setState(() {
                        motionDetected = value;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // LDR sensor
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.wb_sunny_outlined,
                        color: Colors.amber,
                        size: 27,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'LDR Light Sensor',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Light Intensity',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      lightIntensity.round().toString(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF087F65),
                      ),
                    ),
                  ),
                  Slider(
                    value: lightIntensity,
                    min: 0,
                    max: 4095,
                    divisions: 4095,
                    activeColor: const Color(0xFF087F65),
                    label: lightIntensity.round().toString(),
                    onChanged: (value) {
                      setState(() {
                        lightIntensity = value;
                      });
                    },
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '0 - Dark',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        '4095 - Bright',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Send reading button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: isSending ? null : sendReading,
                icon: isSending
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  isSending
                      ? 'Sending...'
                      : 'Send Sensor Reading',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF087F65),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            // Result
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Backend Response',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    resultMessage,
                    style: TextStyle(
                      fontSize: 14,
                      color: resultingLightStatus == null
                          ? Colors.grey
                          : resultingLightStatus!
                              ? const Color(0xFF087F65)
                              : Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Note: Sensor readings are simulated. The backend '
              'still applies your configured AUTO/MANUAL logic.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
