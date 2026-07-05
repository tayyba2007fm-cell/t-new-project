import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'components/home_tab.dart';
import 'components/analyzer_tab.dart';
import 'components/create_cv_tab.dart';
import 'components/job_finder_tab.dart';
import 'components/star_optimizer_tab.dart';
import 'utils/sample_data.dart';

void main() {
  runApp(const CVAnalyzerApp());
}

class CVAnalyzerApp extends StatelessWidget {
  const CVAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CVAnalyzer - AI Resume Optimization',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF10B981),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9), // Slate 100
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          primary: const Color(0xFF10B981),
          secondary: const Color(0xFF3B82F6),
          surface: Colors.white,
          background: const Color(0xFFF1F5F9),
        ),
        fontFamily: 'Inter',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F172A), // Dark slate
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String _activePage = 'home';
  String _apiKey = '';
  Map<String, String>? _preloadedData;

  final List<Map<String, dynamic>> _navItems = [
    {'id': 'home', 'label': 'Home', 'icon': LucideIcons.layoutGrid},
    {'id': 'analyzer', 'label': 'Resume Analyzer', 'icon': LucideIcons.fileSearch, 'badge': 'AI'},
    {'id': 'createcv', 'label': 'Create CV', 'icon': LucideIcons.filePlus, 'badge': 'NEW'},
    {'id': 'jobsuggester', 'label': 'Job Finder', 'icon': LucideIcons.compass},
    {'id': 'star', 'label': 'STAR Optimizer', 'icon': LucideIcons.sparkles},
  ];

  void _navigate(String pageId) {
    setState(() {
      _activePage = pageId;
    });
  }

  void _handleSelectSample(SampleProfile sample) {
    setState(() {
      _preloadedData = {
        'resume': sample.resume,
        'jobDescription': sample.jobDescription,
      };
      _activePage = 'analyzer';
    });
  }

  void _handleCVAnalyze(String tabId, String plainText) {
    setState(() {
      _preloadedData = {
        'resume': plainText,
        'jobDescription': '',
      };
      _activePage = tabId;
    });
  }

  void _showApiKeyDialog() {
    final controller = TextEditingController(text: _apiKey);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(LucideIcons.key, color: Color(0xFF10B981)),
            SizedBox(width: 8),
            Text('Set Gemini API Key'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Paste your Gemini API Key below to unlock live AI analysis. Leave blank to run in offline local fallback mode.',
              style: TextStyle(color: Color(0xFF475569), fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'AIzaSy...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFF10B981)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _apiKey = controller.text.trim();
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Save Key'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> currentPage = _navItems.firstWhere((n) => n['id'] == _activePage);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            children: [
              // Logo
              InkWell(
                onTap: () => _navigate('home'),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(LucideIcons.cpu, size: 16, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'CV',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                    ),
                    const Text(
                      'Analyzer',
                      style: TextStyle(fontWeight: FontWeight.w400, fontSize: 18, color: Color(0xFF10B981)),
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // Desktop Navigation
              if (MediaQuery.of(context).size.width > 960)
                Row(
                  children: _navItems.map((item) {
                    final bool isActive = _activePage == item['id'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: TextButton.icon(
                        onPressed: () => _navigate(item['id'] as String),
                        icon: Icon(
                          item['icon'] as IconData,
                          size: 14,
                          color: isActive ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                        ),
                        label: Row(
                          children: [
                            Text(
                              item['label'] as String,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                color: isActive ? Colors.white : const Color(0xFF94A3B8),
                              ),
                            ),
                            if (item['badge'] != null) ...[
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  color: item['badge'] == 'AI' ? const Color(0xFF10B981) : const Color(0xFF3B82F6),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item['badge'] as String,
                                  style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
        actions: [
          // API Status Indicator & Set Key
          TextButton.icon(
            onPressed: _showApiKeyDialog,
            icon: Icon(
              LucideIcons.key,
              size: 14,
              color: _apiKey.isNotEmpty ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
            ),
            label: Text(
              _apiKey.isNotEmpty ? 'Live AI' : 'Local Mode',
              style: TextStyle(
                color: _apiKey.isNotEmpty ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 24.0),
            child: ElevatedButton.icon(
              onPressed: () => _navigate('analyzer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                elevation: 0,
              ),
              icon: const Icon(LucideIcons.zap, size: 12),
              label: const Text('Analyse Now', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      drawer: MediaQuery.of(context).size.width <= 960
          ? Drawer(
              backgroundColor: const Color(0xFF0F172A),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: const BoxDecoration(color: Color(0xFF1E293B)),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(LucideIcons.cpu, size: 24, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'CVAnalyzer',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  ..._navItems.map((item) {
                    final bool isActive = _activePage == item['id'];
                    return ListTile(
                      leading: Icon(item['icon'] as IconData, color: isActive ? const Color(0xFF10B981) : const Color(0xFF94A3B8)),
                      title: Row(
                        children: [
                          Text(
                            item['label'] as String,
                            style: TextStyle(color: isActive ? Colors.white : const Color(0xFF94A3B8), fontWeight: isActive ? FontWeight.bold : FontWeight.normal),
                          ),
                          if (item['badge'] != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                color: item['badge'] == 'AI' ? const Color(0xFF10B981) : const Color(0xFF3B82F6),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item['badge'] as String,
                                style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                      selected: isActive,
                      onTap: () {
                        _navigate(item['id'] as String);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ],
              ),
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Breadcrumbs
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: () => _navigate('home'),
                  child: const Text(
                    'Home',
                    style: TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(LucideIcons.chevronRight, size: 10, color: Color(0xFF94A3B8)),
                const SizedBox(width: 6),
                Text(
                  currentPage['label'] as String,
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          // Main View
          Expanded(
            child: _buildActiveView(),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              border: Border(top: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Center(
              child: Text(
                '© 2026 CVAnalyzer · Powered by Gemini AI · All resume data stays in your browser.',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveView() {
    switch (_activePage) {
      case 'home':
        return HomeTab(
          onSelectSample: _handleSelectSample,
          setActiveTab: _navigate,
        );
      case 'analyzer':
        return AnalyzerTab(
          apiKey: _apiKey,
          initialData: _preloadedData,
          onClearInitial: () {
            setState(() {
              _preloadedData = null;
            });
          },
        );
      case 'createcv':
        return CreateCVTab(
          onCVAnalyze: _handleCVAnalyze,
        );
      case 'jobsuggester':
        return JobFinderTab(
          apiKey: _apiKey,
        );
      case 'star':
        return STAROptimizerTab(
          apiKey: _apiKey,
        );
      default:
        return const Center(child: Text('Page not found.'));
    }
  }
}
