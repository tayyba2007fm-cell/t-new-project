import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../utils/sample_data.dart';

class HomeTab extends StatelessWidget {
  final Function(SampleProfile) onSelectSample;
  final Function(String) setActiveTab;

  const HomeTab({
    super.key,
    required this.onSelectSample,
    required this.setActiveTab,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool isDesktop = width > 900;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── HERO SECTION ──
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _buildHeroContent(context)),
                    const SizedBox(width: 40),
                    Expanded(flex: 2, child: _buildHeroVisual(context)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildHeroContent(context),
                    const SizedBox(height: 32),
                    _buildHeroVisual(context),
                  ],
                ),
              const SizedBox(height: 48),

              // ── STATS ROW ──
              _buildStatsRow(isDesktop),
              const SizedBox(height: 56),

              // ── HOW IT WORKS ──
              _buildHowItWorks(context, isDesktop),
              const SizedBox(height: 56),

              // ── SAMPLE RESUMES ──
              _buildSampleResumes(context, isDesktop),
              const SizedBox(height: 56),

              // ── FEATURES ──
              _buildFeatures(context, isDesktop, width),
              const SizedBox(height: 56),

              // ── CTA STRIP ──
              _buildCtaStrip(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeroContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(9999),
            border: Border.all(color: const Color(0xA110B981)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.sparkles, size: 14, color: Color(0xFF10B981)),
              SizedBox(width: 6),
              Text(
                'Powered by Gemini AI',
                style: TextStyle(
                  color: Color(0xFF059669),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Supercharge Your Resume.',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w900,
            fontSize: 40,
            height: 1.15,
          ),
        ),
        const Text(
          'Beat the ATS.',
          style: TextStyle(
            color: Color(0xFF10B981),
            fontWeight: FontWeight.w900,
            fontSize: 40,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Upload your resume and match it against any job description. Get tailored keywords, ATS scores, readability reviews, and interactive bullet-point optimisations in seconds.',
          style: TextStyle(
            color: Color(0xFF475569),
            fontSize: 16,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () => setActiveTab('analyzer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              icon: const Icon(LucideIcons.arrowRight, size: 16),
              label: const Text('Start Analyzing', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            OutlinedButton.icon(
              onPressed: () => setActiveTab('createcv'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF10B981),
                side: const BorderSide(color: Color(0x7F10B981)),
                backgroundColor: const Color(0x1F10B981),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(LucideIcons.filePlus, size: 16),
              label: const Text('Create My CV', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () => setActiveTab('jobsuggester'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF64748B),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              child: const Text('Career Pathfinder', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeroVisual(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox(
                      width: 64,
                      height: 64,
                      child: CircularProgressIndicator(
                        value: 0.78,
                        strokeWidth: 6,
                        backgroundColor: Color(0xFFF1F5F9),
                        color: Color(0xFF10B981),
                      ),
                    ),
                    Text(
                      '78%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ATS Score',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Good Match',
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildHeroScoreBar('Keywords', 0.82, '82%', const Color(0xFF10B981)),
          const SizedBox(height: 14),
          _buildHeroScoreBar('Formatting', 0.90, '90%', const Color(0xFF3B82F6)),
          const SizedBox(height: 14),
          _buildHeroScoreBar('Readability', 0.74, '74%', const Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _buildHeroScoreBar(String label, double value, String percentage, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
            Text(percentage, style: const TextStyle(fontSize: 12, color: Color(0xFF0F172A), fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 6,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(bool isDesktop) {
    final stats = [
      {'label': 'Resumes Analysed', 'value': '50K+', 'icon': LucideIcons.fileText},
      {'label': 'ATS Rules Checked', 'value': '120+', 'icon': LucideIcons.checkCircle2},
      {'label': 'Interview Rate Lift', 'value': '3.2×', 'icon': LucideIcons.trendingUp},
      {'label': 'Job Matches/User', 'value': '12', 'icon': LucideIcons.star},
    ];

    if (isDesktop) {
      return Row(
        children: stats.map((s) => Expanded(child: _buildStatCard(s))).toList(),
      );
    } else {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.3,
        ),
        itemCount: stats.length,
        itemBuilder: (context, index) => _buildStatCard(stats[index]),
      );
    }
  }

  Widget _buildStatCard(Map<String, dynamic> stat) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(stat['icon'] as IconData, size: 16, color: const Color(0xFF10B981)),
                ),
                const Text(
                  '↑ Growing',
                  style: TextStyle(color: Color(0xFF16A34A), fontSize: 10, fontWeight: FontWeight.w600),
                )
              ],
            ),
            const Spacer(),
            Text(
              stat['value'] as String,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 2),
            Text(
              stat['label'] as String,
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHowItWorks(BuildContext context, bool isDesktop) {
    final steps = [
      {
        'num': '01',
        'icon': LucideIcons.fileText,
        'title': 'Upload Your Resume',
        'desc': 'Paste raw text or drop a PDF/TXT file. Our parser extracts all key content automatically.'
      },
      {
        'num': '02',
        'icon': LucideIcons.search,
        'title': 'Add Job Description',
        'desc': 'Provide the target role\'s job description to run keyword match and skills-gap analysis.'
      },
      {
        'num': '03',
        'icon': LucideIcons.cpu,
        'title': 'Get AI-Powered Report',
        'desc': 'Receive an instant ATS score, keyword comparison, formatting audit, and bullet rewrites.'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: Column(
            children: [
              Text('Process', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)),
              SizedBox(height: 6),
              Text('How It Works', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            ],
          ),
        ),
        const SizedBox(height: 32),
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: steps.map((s) => Expanded(child: _buildStepCard(s))).toList(),
          )
        else
          Column(
            children: steps.map((s) => _buildStepCard(s)).toList(),
          ),
      ],
    );
  }

  Widget _buildStepCard(Map<String, dynamic> step) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(step['icon'] as IconData, size: 24, color: const Color(0xFF10B981)),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F172A),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    step['num'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            step['title'] as String,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            step['desc'] as String,
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSampleResumes(BuildContext context, bool isDesktop) {
    final samplesList = [
      {
        'key': 'softwareEngineer',
        'label': 'Technology',
        'title': 'Software Developer',
        'desc': 'Decent technical background but missing Cloud architectures, containerization details, and STAR metrics.',
        'icon': LucideIcons.briefcase,
        'score': 62,
        'themeColor': const Color(0xFF3B82F6),
      },
      {
        'key': 'productManager',
        'label': 'Product',
        'title': 'Product Manager',
        'desc': 'Lists day-to-day tasks but fails to show analytical impact, business growth, or product software metrics.',
        'icon': LucideIcons.trendingUp,
        'score': 55,
        'themeColor': const Color(0xFF10B981),
      },
      {
        'key': 'dataAnalyst',
        'label': 'Analytics',
        'title': 'Data Analyst',
        'desc': 'Clean-up work and general spreadsheet reporting, but lacks senior BI storytelling or cloud data stack.',
        'icon': LucideIcons.barChart3,
        'score': 48,
        'themeColor': const Color(0xFFF59E0B),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quick Start', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)),
                  SizedBox(height: 6),
                  Text('Try Sample Resumes', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  SizedBox(height: 4),
                  Text(
                    'Click any sample to load a pre-built resume and see the analyzer in action instantly.',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Icon(LucideIcons.zap, color: const Color(0xFFF59E0B), size: 28),
          ],
        ),
        const SizedBox(height: 32),
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: samplesList.map((s) => Expanded(child: _buildSampleCard(context, s))).toList(),
          )
        else
          Column(
            children: samplesList.map((s) => _buildSampleCard(context, s)).toList(),
          ),
      ],
    );
  }

  Widget _buildSampleCard(BuildContext context, Map<String, dynamic> s) {
    final themeColor = s['themeColor'] as Color;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          final profile = samples[s['key']];
          if (profile != null) {
            onSelectSample(profile);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: themeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(s['icon'] as IconData, size: 16, color: themeColor),
                  ),
                  Text(
                    s['label'] as String,
                    style: TextStyle(color: themeColor, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                s['title'] as String,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 8),
              Text(
                s['desc'] as String,
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.5),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Load Sample',
                        style: TextStyle(color: themeColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 4),
                      Icon(LucideIcons.arrowRight, size: 12, color: themeColor),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'ATS: ${s['score']}%',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF475569)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatures(BuildContext context, bool isDesktop, double width) {
    final features = [
      {
        'icon': LucideIcons.target,
        'title': 'ATS Match Algorithm',
        'desc': 'Simulates real applicant tracking system parsers — section layout checks, keyword heuristics, formatting audits.'
      },
      {
        'icon': LucideIcons.search,
        'title': 'Semantic Keyword Extractor',
        'desc': 'Identifies core technologies and soft skills from job postings and scores your resume\'s keyword relevance.'
      },
      {
        'icon': LucideIcons.sparkles,
        'title': 'STAR Method Optimizer',
        'desc': 'Rebuilds bullet points to emphasise Situations, Tasks, Actions, and measurable Results.'
      },
      {
        'icon': LucideIcons.briefcase,
        'title': 'AI Career Pathfinder',
        'desc': 'Gemini AI analyses your skills and suggests matching job titles with tailored growth roadmaps.'
      },
      {
        'icon': LucideIcons.barChart3,
        'title': 'Score Gauges',
        'desc': 'Real-time ATS, Keyword Match, Readability, and Formatting scores displayed as interactive gauges.'
      },
      {
        'icon': LucideIcons.shield,
        'title': 'Privacy First',
        'desc': 'Resume text is parsed entirely in your browser. No data is stored or transmitted without your consent.'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: Column(
            children: [
              Text('Capabilities', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)),
              SizedBox(height: 6),
              Text('Engineered for Success', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            ],
          ),
        ),
        const SizedBox(height: 36),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isDesktop ? 3 : (width > 600 ? 2 : 1),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isDesktop ? 1.6 : 1.8,
          ),
          itemCount: features.length,
          itemBuilder: (context, index) {
            final f = features[index];
            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFECFDF5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(f['icon'] as IconData, size: 20, color: const Color(0xFF10B981)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f['title'] as String,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Text(
                              f['desc'] as String,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
                              overflow: TextOverflow.fade,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCtaStrip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Ready to land your next role?',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Paste your resume and a job description — get a full AI-powered analysis in under 30 seconds.',
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => setActiveTab('analyzer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                icon: const Icon(LucideIcons.arrowRight, size: 16),
                label: const Text('Analyse My Resume', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              OutlinedButton(
                onPressed: () => setActiveTab('star'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE2E8F0),
                  side: const BorderSide(color: Color(0x3FFFFFFF)),
                  backgroundColor: const Color(0x11FFFFFF),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('STAR Optimizer', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
