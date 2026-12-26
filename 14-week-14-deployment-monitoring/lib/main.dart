import 'package:flutter/material.dart';

void main() {
  runApp(const MonitoringApp());
}

class MonitoringApp extends StatelessWidget {
  const MonitoringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Clean Notes Release Monitor',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff087f73)),
        useMaterial3: true,
      ),
      home: const MonitoringPage(),
    );
  }
}

class MonitoringPage extends StatelessWidget {
  const MonitoringPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f8f8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.insights_outlined),
            SizedBox(width: 10),
            Text('Release Monitor'),
          ],
        ),
        actions: [const _LiveBadge(), const SizedBox(width: 16)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: ListView(
            padding: const EdgeInsets.all(28),
            children: const [
              _ReleaseHeader(),
              SizedBox(height: 22),
              _MetricGrid(),
              SizedBox(height: 18),
              _HealthCard(),
              SizedBox(height: 18),
              _TriageCard(),
              SizedBox(height: 18),
              _PrivacyCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReleaseHeader extends StatelessWidget {
  const _ReleaseHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 14,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Beta release center',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  'Clean Notes · kandidat build 1.2.0+15',
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xffe0f3ef),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Text(
                'INTERNAL TESTING',
                style: TextStyle(
                  color: Color(0xff087f73),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return const Chip(
      avatar: Icon(Icons.circle, size: 10, color: Colors.green),
      label: Text('Telemetry demo'),
      backgroundColor: Color(0xffe7f7ed),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _MetricCard(
            label: 'Crash-free sessions',
            value: '99.4%',
            change: '+0.8%',
            icon: Icons.health_and_safety_outlined,
            color: Color(0xff087f73),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _MetricCard(
            label: 'Beta testers',
            value: '24',
            change: '+6 minggu ini',
            icon: Icons.people_outline,
            color: Color(0xff3157d5),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _MetricCard(
            label: 'New issues',
            value: '1',
            change: 'needs triage',
            icon: Icons.bug_report_outlined,
            color: Color(0xffb56b00),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.change,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final String change;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 10),
            Text(
              change,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthCard extends StatelessWidget {
  const _HealthCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Release health',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                Text(
                  'last 7 days',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _HealthRow(
              label: 'App launches',
              value: '1,284',
              progress: .82,
              color: Color(0xff087f73),
            ),
            SizedBox(height: 18),
            _HealthRow(
              label: 'Notes created',
              value: '438',
              progress: .65,
              color: Color(0xff3157d5),
            ),
            SizedBox(height: 18),
            _HealthRow(
              label: 'Sync success',
              value: '97.8%',
              progress: .978,
              color: Color(0xff6c49b8),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthRow extends StatelessWidget {
  const _HealthRow({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });
  final String label;
  final String value;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          color: color,
          backgroundColor: color.withValues(alpha: .12),
        ),
      ],
    );
  }
}

class _TriageCard extends StatelessWidget {
  const _TriageCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.rule_folder_outlined, color: Color(0xffb56b00)),
                SizedBox(width: 10),
                Text(
                  'Triage queue',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xfffff8e6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: Color(0xffb56b00)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Non-fatal sync timeout',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '2 affected sessions · version 1.2.0+15 · status: investigate',
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Keputusan sementara: tahan perluasan beta sampai reproduksi dan perbaikan diverifikasi.',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xffe8f3ff),
      elevation: 0,
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.privacy_tip_outlined, color: Color(0xff3157d5)),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Data demo disamarkan. Event hanya mencatat nama aksi dan screen, bukan isi catatan, email, token, atau pengenal pribadi.',
                style: TextStyle(color: Color(0xff214b86)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
