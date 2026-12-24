import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../services/astrology_service.dart';
import '../state/app_state.dart';
import '../widgets/north_indian_chart.dart';

class KundliScreen extends StatefulWidget {
  const KundliScreen({super.key});

  @override
  State<KundliScreen> createState() => _KundliScreenState();
}

class _KundliScreenState extends State<KundliScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Free Kundli form state
  final _nameCtrl = TextEditingController(text: 'Aarav Verma');
  DateTime _birthDate = DateTime(1999, 9, 7);
  TimeOfDay _birthTime = const TimeOfDay(hour: 8, minute: 30);
  CityLocation _selectedCity = MockData.indianCities.first;
  String _gender = 'Male';
  KundliReport? _report;
  bool _loading = false;

  // Kundli Matching form state
  final _boyNameCtrl = TextEditingController(text: 'Rohan');
  final _girlNameCtrl = TextEditingController(text: 'Ananya');
  DateTime _boyDob = DateTime(1998, 5, 14);
  DateTime _girlDob = DateTime(2000, 11, 22);
  MatchResult? _matchResult;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _nameCtrl.dispose();
    _boyNameCtrl.dispose();
    _girlNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _generateKundli() async {
    setState(() => _loading = true);
    final profile = BirthProfile(
      id: 'bp_${DateTime.now().millisecondsSinceEpoch}',
      fullName: _nameCtrl.text.trim().isEmpty ? 'User' : _nameCtrl.text.trim(),
      gender: _gender,
      birthDate: _birthDate,
      birthTime:
          '${_birthTime.hour.toString().padLeft(2, '0')}:${_birthTime.minute.toString().padLeft(2, '0')}',
      birthPlace: _selectedCity.label,
      latitude: _selectedCity.lat,
      longitude: _selectedCity.lng,
    );

    AppStateScope.of(context).addBirthProfile(profile);
    final report = await AstrologyService.generateKundli(profile);
    if (!mounted) return;
    setState(() {
      _report = report;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: const Color(0xFF1A1A2E),
          child: TabBar(
            controller: _tabCtrl,
            labelColor: const Color(0xFFF4B400),
            unselectedLabelColor: Colors.white70,
            indicatorColor: const Color(0xFFF4B400),
            tabs: const [
              Tab(text: 'Free Kundli'),
              Tab(text: 'Matching'),
              Tab(text: 'Horoscope'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              _buildFreeKundliTab(),
              _buildMatchingTab(),
              _buildHoroscopeTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFreeKundliTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Enter Birth Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(DateFormat('dd MMM yyyy').format(_birthDate)),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _birthDate,
                            firstDate: DateTime(1940),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) setState(() => _birthDate = picked);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.access_time, size: 16),
                        label: Text(_birthTime.format(context)),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _birthTime,
                          );
                          if (picked != null) setState(() => _birthTime = picked);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<CityLocation>(
                  initialValue: _selectedCity,
                  decoration: const InputDecoration(
                    labelText: 'Birth City (Built-in GeoNames DB)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: MockData.indianCities
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                      .toList(),
                  onChanged: (c) {
                    if (c != null) setState(() => _selectedCity = c);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: ['Male', 'Female', 'Other'].map((g) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ChoiceChip(
                          label: Center(child: Text(g)),
                          selected: _gender == g,
                          selectedColor: const Color(0xFFF4B400),
                          onSelected: (_) => setState(() => _gender = g),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _loading ? null : _generateKundli,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1A1A2E),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Generate Free Kundli'),
                ),
              ],
            ),
          ),
        ),
        if (_report != null) ...[
          const SizedBox(height: 16),
          const Text(
            'Lagna Chart (North Indian Style)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: NorthIndianChart(
                ascendantSignNumber: _report!.ascendantSignNumber,
                housePlanets: _report!.housePlanets,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Key Vedic Insights',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const Divider(),
                  _kvRow('Ascendant (Lagna)', _report!.ascendant),
                  _kvRow('Moon Sign (Rashi)', _report!.moonSign),
                  _kvRow('Nakshatra', _report!.nakshatra),
                  _kvRow('Mangal Dosha', _report!.mangalDosha),
                  _kvRow('Sade Sati', _report!.sadeSatiStatus),
                  _kvRow('Current Dasha', _report!.currentDasha),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 18,
                columns: const [
                  DataColumn(label: Text('Planet')),
                  DataColumn(label: Text('Sign')),
                  DataColumn(label: Text('House')),
                  DataColumn(label: Text('Degree')),
                  DataColumn(label: Text('Nakshatra')),
                ],
                rows: _report!.planets
                    .map(
                      (p) => DataRow(cells: [
                        DataCell(Text(p.planet,
                            style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(Text(p.sign)),
                        DataCell(Text('${p.house}')),
                        DataCell(Text(p.degree)),
                        DataCell(Text(p.nakshatra)),
                      ]),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMatchingTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Ashta Kuta Kundli Matching (36 Gunas)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _boyNameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Boy's Name",
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _boyDob,
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setState(() => _boyDob = d);
                  },
                  child: Text('Boy DOB: ${DateFormat('dd MMM yyyy').format(_boyDob)}'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _girlNameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Girl's Name",
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _girlDob,
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setState(() => _girlDob = d);
                  },
                  child: Text('Girl DOB: ${DateFormat('dd MMM yyyy').format(_girlDob)}'),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _matchResult = AstrologyService.computeAshtaKuta(
                        boyName: _boyNameCtrl.text.trim(),
                        boyDob: _boyDob,
                        girlName: _girlNameCtrl.text.trim(),
                        girlDob: _girlDob,
                      );
                    });
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF4B400),
                    foregroundColor: const Color(0xFF1A1A2E),
                  ),
                  child: const Text('Check Compatibility Score',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
        if (_matchResult != null) ...[
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFFFFF8E1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    '${_matchResult!.score.toStringAsFixed(1)} / 36 Gunas',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _matchResult!.verdict,
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(height: 24),
                  ..._matchResult!.kutaBreakdown.entries
                      .map((e) => _kvRow(e.key, e.value)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHoroscopeTab() {
    final today = DateFormat('EEEE, dd MMM yyyy').format(DateTime.now());
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF1A1A2E),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's Panchang • $today",
                  style: const TextStyle(
                    color: Color(0xFFF4B400),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tithi: Shukla Paksha Trayodashi  •  Nakshatra: Rohini\nRahu Kaal: 03:00 PM – 04:30 PM  •  Abhijit Muhurat: 11:58 AM – 12:40 PM',
                  style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Daily Horoscope',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...MockData.dailyHoroscopes.entries.map(
          (e) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFFFF8E1),
                child: Text(
                  e.key.substring(0, 2).toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
              title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(e.value, style: const TextStyle(fontSize: 13)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _kvRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
