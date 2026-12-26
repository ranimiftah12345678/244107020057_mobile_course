import 'package:flutter/material.dart';

void main() {
  runApp(const CiCdApp());
}

class CiCdApp extends StatelessWidget {
  const CiCdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Clean Notes CI/CD',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff3157d5)),
        useMaterial3: true,
      ),
      home: const PipelinePage(),
    );
  }
}

class PipelinePage extends StatelessWidget {
  const PipelinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.rocket_launch_outlined),
            SizedBox(width: 10),
            Text('Clean Notes CI/CD'),
          ],
        ),
        actions: [
          Chip(
            avatar: const Icon(
              Icons.check_circle,
              size: 18,
              color: Colors.green,
            ),
            label: const Text('main'),
            backgroundColor: const Color(0xffe7f7ed),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: ListView(
            padding: const EdgeInsets.all(28),
            children: const [
              _Header(),
              SizedBox(height: 24),
              _PipelineCard(),
              SizedBox(height: 18),
              _SummaryCards(),
              SizedBox(height: 18),
              _ArtifactCard(),
              SizedBox(height: 18),
              _SecurityCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pipeline overview',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 6),
        Text(
          'Pemeriksaan otomatis untuk kandidat rilis Clean Notes',
          style: TextStyle(color: Colors.black54),
        ),
      ],
    );
  }
}

class _PipelineCard extends StatelessWidget {
  const _PipelineCard();

  @override
  Widget build(BuildContext context) {
    const stages = [
      ('Checkout', 'Selesai', Icons.download_done),
      ('Format', 'Lulus', Icons.format_align_left),
      ('Analyze', 'Lulus', Icons.search),
      ('Test', '39 lulus', Icons.fact_check),
      ('Build', 'Siap', Icons.build_circle),
    ];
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
                  'Flutter CI · #15',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                _StatusBadge(label: 'PASSED', color: Colors.green),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Commit  local candidate  ·  workflow_dispatch  ·  pending run',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 18,
              children: stages
                  .map(
                    (stage) => _Stage(
                      icon: stage.$3,
                      title: stage.$1,
                      detail: stage.$2,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 145,
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xffe7f7ed),
            foregroundColor: Colors.green,
            child: Icon(icon, size: 20),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(
            detail,
            style: const TextStyle(fontSize: 12, color: Colors.green),
          ),
        ],
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  const _SummaryCards();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _Metric(
            label: 'Versi aplikasi',
            value: '1.2.0+15',
            icon: Icons.tag,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _Metric(
            label: 'Widget tests',
            value: '1 passed',
            icon: Icons.shield_outlined,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _Metric(
            label: 'Artefak',
            value: 'APK · AAB',
            icon: Icons.inventory_2_outlined,
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xff3157d5)),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

class _ArtifactCard extends StatelessWidget {
  const _ArtifactCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Release artifacts',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            _ArtifactRow(
              icon: Icons.android,
              name: 'app-release.apk',
              detail: 'target from CI build · retention 7 days',
            ),
            const Divider(height: 24),
            _ArtifactRow(
              icon: Icons.archive_outlined,
              name: 'app-release.aab',
              detail: 'target from CI build · internal testing',
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtifactRow extends StatelessWidget {
  const _ArtifactRow({
    required this.icon,
    required this.name,
    required this.detail,
  });
  final IconData icon;
  final String name;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xff3157d5)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                detail,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
        const Icon(Icons.verified_outlined, color: Colors.green),
      ],
    );
  }
}

class _SecurityCard extends StatelessWidget {
  const _SecurityCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xfffff8e6),
      elevation: 0,
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline, color: Color(0xff9a6b00)),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Security check: workflow hanya membaca repository. Secret, password, dan keystore tidak disimpan di source code.',
                style: TextStyle(color: Color(0xff6f5200)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
