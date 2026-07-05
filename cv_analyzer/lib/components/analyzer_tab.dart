import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:lucide_icons/lucide_icons.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'dart:convert';
import 'dart:async';
import 'dart:math';
import '../utils/gemini_service.dart';

class AnalyzerTab extends StatefulWidget {
  final String apiKey;
  final Map<String, String>? initialData;
  final VoidCallback? onClearInitial;

  const AnalyzerTab({
    super.key,
    required this.apiKey,
    this.initialData,
    this.onClearInitial,
  });

  @override
  State<AnalyzerTab> createState() => _AnalyzerTabState();
}

class _AnalyzerTabState extends State<AnalyzerTab> {
  final _resumeController = TextEditingController();
  final _jdController = TextEditingController();
  fp.PlatformFile? _selectedFile;

  bool _loading = false;
  int _loadingStep = 0;
  Timer? _loadingTimer;
  String _error = '';
  AnalysisResult? _report;

  final List<String> _loadingSteps = [
    'Reading and parsing resume content…',
    'Scanning job description requirements…',
    'Cross-referencing core skills & technical stack…',
    'Assessing sentence complexity & readability indices…',
    'Performing layout, section, and contact audits…',
    'Formulating optimisation suggestions & action plans…',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _resumeController.text = widget.initialData!['resume'] ?? '';
      _jdController.text = widget.initialData!['jobDescription'] ?? '';
      _selectedFile = null;
      _report = null;
      if (widget.onClearInitial != null) {
        widget.onClearInitial!();
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleAnalyze();
      });
    }
  }

  @override
  void dispose() {
    _resumeController.dispose();
    _jdController.dispose();
    _loadingTimer?.cancel();
    super.dispose();
  }

  void _startLoadingTimer() {
    _loadingStep = 0;
    _loadingTimer?.cancel();
    _loadingTimer = Timer.periodic(const Duration(milliseconds: 2200), (timer) {
      if (_loadingStep < _loadingSteps.length - 1) {
        setState(() {
          _loadingStep++;
        });
      }
    });
  }

  Future<void> _pickFile() async {
    try {
      final result = await fp.FilePicker.pickFiles(
        type: fp.FileType.custom,
        allowedExtensions: ['pdf', 'txt'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        setState(() {
          _selectedFile = file;
          _error = '';
        });

        String text = '';
        final bytes = file.bytes;

        if (bytes == null) {
          throw Exception("Could not read file data.");
        }

        final extension = file.extension?.toLowerCase();
        if (extension == 'txt') {
          text = utf8.decode(bytes);
        } else if (extension == 'pdf') {
          // Parse PDF using syncfusion_flutter_pdf
          final PdfDocument document = PdfDocument(inputBytes: bytes);
          text = PdfTextExtractor(document).extractText();
          document.dispose();
        } else {
          throw Exception("Unsupported file type. Use PDF or TXT.");
        }

        if (text.trim().length > 100) {
          setState(() {
            _resumeController.text = text;
          });
        } else {
          throw Exception("Extracted text is too short. Please paste manually.");
        }
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _selectedFile = null;
      });
    }
  }

  Future<void> _handleAnalyze() async {
    final resume = _resumeController.text.trim();
    if (resume.isEmpty) {
      setState(() {
        _error = 'Please provide your resume text or upload a file.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
      _report = null;
    });
    _startLoadingTimer();

    try {
      final result = await analyzeResume(resume, _jdController.text.trim(), widget.apiKey);
      setState(() {
        _report = result;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _loading = false;
        _loadingTimer?.cancel();
      });
    }
  }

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
              // ── Page Header ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Resume Analyzer',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Audit your resume for ATS systems, verify keyword alignment, and fix formatting errors.',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  if (_report != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: const Row(
                        children: [
                          Icon(LucideIcons.sparkles, size: 14, color: Color(0xFF10B981)),
                          SizedBox(width: 6),
                          Text('Report Ready', style: TextStyle(color: Color(0xFF059669), fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),

              // ── Split Layout ──
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildInputPanel()),
                    const SizedBox(width: 24),
                    Expanded(flex: 3, child: _buildResultsPanel(width * 0.6)),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildInputPanel(),
                    const SizedBox(height: 24),
                    _buildResultsPanel(width),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInputPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(LucideIcons.fileText, size: 16, color: Color(0xFF10B981)),
              ),
              const SizedBox(width: 8),
              const Text(
                'Input Resume',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // File Picker
          const Text('Upload File', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF334155))),
          const SizedBox(height: 8),
          InkWell(
            onTap: _pickFile,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _selectedFile != null ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    LucideIcons.upload,
                    size: 20,
                    color: _selectedFile != null ? const Color(0xFF10B981) : const Color(0xFF64748B),
                  ),
                  const SizedBox(height: 8),
                  if (_selectedFile != null)
                    Text(
                      _selectedFile!.name,
                      style: const TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.bold, fontSize: 13),
                      textAlign: TextAlign.center,
                    )
                  else
                    const Text(
                      'Drop your resume here or click to upload',
                      style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  const SizedBox(height: 4),
                  const Text(
                    'PDF or TXT · up to 10 MB',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Resume Content Field
          const Row(
            children: [
              Text('Resume Content', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF334155))),
              Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _resumeController,
            maxLines: 8,
            decoration: InputDecoration(
              hintText: 'Paste your full resume text here…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF10B981)),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 20),

          // Job Description Field
          Row(
            children: [
              const Text('Job Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF334155))),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Text(
                  'Recommended',
                  style: TextStyle(fontSize: 9, color: Color(0xFF64748B), fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _jdController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Paste the target job description to run keyword match…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF10B981)),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 24),

          if (_error.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.alertCircle, color: Color(0xFFEF4444), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(_error, style: const TextStyle(color: Color(0xFF991B1B), fontSize: 13)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          ElevatedButton.icon(
            onPressed: _loading ? null : _handleAnalyze,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(LucideIcons.zap, size: 16),
            label: Text(_loading ? 'Analysing…' : 'Analyse Resume', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 24),

          // Privacy Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5).withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD1FAE5)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.shieldCheck, color: Color(0xFF10B981), size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Secure & Private',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF065F46)),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'Your resume is parsed in your browser. Without a Gemini API key, analysis runs offline. No data is stored or transmitted.',
                  style: TextStyle(color: Color(0xFF374151), fontSize: 11, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsPanel(double width) {
    if (_loading) {
      final double progress = ((_loadingStep + 1) / _loadingSteps.length);
      return Container(
        height: 520,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: Color(0xFF10B981)),
                const SizedBox(height: 24),
                const Text(
                  'Running AI Analysis',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 8),
                Text(
                  _loadingSteps[_loadingStep],
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFF1F5F9),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Step ${_loadingStep + 1} of ${_loadingSteps.length}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_report == null) {
      return Container(
        height: 520,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(LucideIcons.fileSearch, size: 28, color: Color(0xFF10B981)),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Awaiting Resume Analysis',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Provide your resume on the left and click Analyse Resume to see full ATS scoring, keyword gaps, and actionable improvements here.',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: ['ATS Score', 'Keywords', 'Formatting', 'Bullet Rewrites']
                      .map((tag) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(9999),
                              border: Border.all(color: const Color(0xFFD1FAE5)),
                            ),
                            child: Text(
                              tag,
                              style: const TextStyle(fontSize: 10, color: Color(0xFF065F46), fontWeight: FontWeight.bold),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _AnalysisReportWidget(
      report: _report!,
      hasJd: _jdController.text.trim().isNotEmpty,
    );
  }
}

class _AnalysisReportWidget extends StatefulWidget {
  final AnalysisResult report;
  final bool hasJd;

  const _AnalysisReportWidget({required this.report, required this.hasJd});

  @override
  State<_AnalysisReportWidget> createState() => _AnalysisReportWidgetState();
}

class _AnalysisReportWidgetState extends State<_AnalysisReportWidget> {
  String _activeSubTab = 'overview';
  int? _copiedIndex;

  void _copyToClipboard(String text, int index) {
    Clipboard.setData(ClipboardData(text: text));
    setState(() {
      _copiedIndex = index;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copiedIndex = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header section with score gauges
          _buildReportHeader(),
          const SizedBox(height: 24),

          // Sub tab Navigation
          _buildSubNavbar(),
          const SizedBox(height: 24),

          // Active Panel Content
          _buildActivePanel(),
        ],
      ),
    );
  }

  Widget _buildReportHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resume Audit Insights',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              SizedBox(height: 4),
              Text(
                'Review your keyword gaps, readability checks, and active voice adjustments.',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Wrap(
          spacing: 12,
          children: [
            ScoreGauge(score: widget.report.atsScore, label: 'ATS Score'),
            if (widget.hasJd) ScoreGauge(score: widget.report.matchScore, label: 'Job Match'),
            ScoreGauge(score: widget.report.readabilityScore, label: 'Readability'),
          ],
        ),
      ],
    );
  }

  Widget _buildSubNavbar() {
    final subtabs = [
      {'id': 'overview', 'label': 'Overview', 'icon': LucideIcons.listTodo},
      {'id': 'keywords', 'label': 'Keywords (${widget.report.missingKeywords.length})', 'icon': LucideIcons.tags},
      {'id': 'formatting', 'label': 'Formatting', 'icon': LucideIcons.bookOpen},
      {'id': 'bullets', 'label': 'STAR Rewrites', 'icon': LucideIcons.briefcase},
      {'id': 'jobs', 'label': 'Jobs (${widget.report.suggestedJobs.length})', 'icon': LucideIcons.compass},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: subtabs.map((tab) {
          final bool isActive = _activeSubTab == tab['id'];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: InkWell(
              onTap: () {
                setState(() {
                  _activeSubTab = tab['id'] as String;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFF10B981) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: isActive ? const Color(0xFF10B981) : const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Icon(
                      tab['icon'] as IconData,
                      size: 14,
                      color: isActive ? Colors.white : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tab['label'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isActive ? Colors.white : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActivePanel() {
    switch (_activeSubTab) {
      case 'overview':
        return _buildOverviewPanel();
      case 'keywords':
        return _buildKeywordsPanel();
      case 'formatting':
        return _buildFormattingPanel();
      case 'bullets':
        return _buildBulletsPanel();
      case 'jobs':
        return _buildJobsPanel();
      default:
        return const SizedBox();
    }
  }

  Widget _buildOverviewPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Immediate Improvement Action Plan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 4),
        const Text(
          'Follow these prioritized steps to optimize your resume score and response rates.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
        const SizedBox(height: 20),

        // Timeline Action Plan
        Column(
          children: widget.report.actionPlan.map((action) => _buildTimelineItem(action)).toList(),
        ),
        const SizedBox(height: 16),

        // Readability Assessment card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Readability Assessment: ${widget.report.readabilityStatus}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF334155)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${widget.report.readabilityScore} / 100',
                      style: const TextStyle(fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.report.readabilityFeedback,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineItem(ActionPlanItem action) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                action.step,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action.title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 2),
                Text(
                  action.text,
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeywordsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Semantic Keyword Gap Matrix',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 4),
        const Text(
          'Keywords are parsed by ATS systems to rank candidate experience. Match target keywords to pass filters.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
        const SizedBox(height: 20),

        LayoutBuilder(builder: (context, constraints) {
          final bool isWide = constraints.maxWidth > 550;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildKeywordCategoryCard('Missing Keywords', widget.report.missingKeywords, false)),
                const SizedBox(width: 16),
                Expanded(child: _buildKeywordCategoryCard('Matched Keywords', widget.report.matchedKeywords, true)),
              ],
            );
          } else {
            return Column(
              children: [
                _buildKeywordCategoryCard('Missing Keywords', widget.report.missingKeywords, false),
                const SizedBox(height: 16),
                _buildKeywordCategoryCard('Matched Keywords', widget.report.matchedKeywords, true),
              ],
            );
          }
        }),
      ],
    );
  }

  Widget _buildKeywordCategoryCard(String title, List<String> list, bool isMatched) {
    final accentColor = isMatched ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final cardBgColor = isMatched ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(isMatched ? LucideIcons.checkCircle : LucideIcons.alertTriangle, color: accentColor, size: 18),
              const SizedBox(width: 8),
              Text(
                '$title (${list.length})',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isMatched ? const Color(0xFF065F46) : const Color(0xFF991B1B)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isMatched
                ? 'Skills found in your resume that successfully match the job description.'
                : 'Crucial skills mentioned in the job description that were not found in your resume.',
            style: TextStyle(color: isMatched ? const Color(0xFF047857) : const Color(0xFFB91C1C), fontSize: 11),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            Text(
              isMatched ? 'No matching keywords.' : 'No missing keywords. Excellent matching!',
              style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: list
                  .map((kw) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isMatched ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: isMatched ? const Color(0xFFA7F3D0) : const Color(0xFFFCA5A5)),
                        ),
                        child: Text(
                          kw,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isMatched ? const Color(0xFF065F46) : const Color(0xFF991B1B),
                          ),
                        ),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildFormattingPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'ATS Layout & Header Integrity Audit',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 4),
        const Text(
          'Structural requirements used by automated screening algorithms to scan your profile.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
        const SizedBox(height: 20),

        // Formatting Issues list
        Column(
          children: widget.report.formatIssues.map((issue) => _buildFormatIssueCard(issue)).toList(),
        ),
        const SizedBox(height: 24),

        const Divider(color: Color(0xFFE2E8F0)),
        const SizedBox(height: 16),
        const Text(
          'Section-by-Section Evaluations',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 12),

        LayoutBuilder(builder: (context, constraints) {
          final bool isWide = constraints.maxWidth > 550;
          final categories = widget.report.feedback.keys.toList();

          if (isWide) {
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildSectionEvaluationCard(categories[0])),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSectionEvaluationCard(categories[1])),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildSectionEvaluationCard(categories[2])),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSectionEvaluationCard(categories[3])),
                  ],
                ),
              ],
            );
          } else {
            return Column(
              children: categories.map((cat) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildSectionEvaluationCard(cat),
              )).toList(),
            );
          }
        }),
      ],
    );
  }

  Widget _buildFormatIssueCard(FormatIssue issue) {
    IconData icon = LucideIcons.checkCircle;
    Color statusColor = const Color(0xFF10B981);
    Color statusBgColor = const Color(0xFFECFDF5);
    Color statusBorder = const Color(0xFFD1FAE5);

    if (issue.status == 'warning') {
      icon = LucideIcons.alertTriangle;
      statusColor = const Color(0xFFF59E0B);
      statusBgColor = const Color(0xFFFEF3C7);
      statusBorder = const Color(0xFFFEEB97);
    } else if (issue.status == 'fail') {
      icon = LucideIcons.xCircle;
      statusColor = const Color(0xFFEF4444);
      statusBgColor = const Color(0xFFFEF2F2);
      statusBorder = const Color(0xFFFEE2E2);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusBgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: statusColor, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      issue.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        issue.status.toUpperCase(),
                        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: statusColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  issue.detail,
                  style: const TextStyle(color: Color(0xFF475569), fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionEvaluationCard(String key) {
    final fb = widget.report.feedback[key];
    if (fb == null) return const SizedBox();

    IconData icon = LucideIcons.checkCircle;
    Color statusColor = const Color(0xFF10B981);
    Color statusBgColor = const Color(0xFFECFDF5);

    if (fb.status == 'warning') {
      icon = LucideIcons.alertTriangle;
      statusColor = const Color(0xFFF59E0B);
      statusBgColor = const Color(0xFFFEF3C7).withOpacity(0.5);
    } else if (fb.status == 'fail') {
      icon = LucideIcons.xCircle;
      statusColor = const Color(0xFFEF4444);
      statusBgColor = const Color(0xFFFEF2F2);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusBgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: statusColor, size: 14),
              const SizedBox(width: 6),
              Text(
                fb.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            fb.notes,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'AI Work Experience Bullet Optimizer',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 4),
        const Text(
          'We parsed your resume for weak sentences. Below are side-by-side replacements using active verbs and metrics to catch recruiter attention.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
        const SizedBox(height: 20),

        // List of Suggestions
        Column(
          children: widget.report.bulletSuggestions.asMap().entries.map((entry) {
            final int idx = entry.key;
            final BulletSuggestion item = entry.value;
            return _buildSideBySideBulletCard(item, idx);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSideBySideBulletCard(BulletSuggestion item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Side-by-side (or top-to-bottom on narrow)
          LayoutBuilder(builder: (context, constraints) {
            final bool isWide = constraints.maxWidth > 550;
            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildBulletSide('Original Bullet', '"${item.original}"', false, index)),
                  Container(
                    width: 24,
                    height: 80,
                    alignment: Alignment.center,
                    child: const Icon(LucideIcons.arrowRight, color: Color(0xFF94A3B8), size: 18),
                  ),
                  Expanded(child: _buildBulletSide('STAR Optimized Rewrite', '"${item.revised}"', true, index)),
                ],
              );
            } else {
              return Column(
                children: [
                  _buildBulletSide('Original Bullet', '"${item.original}"', false, index),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text('▼', style: TextStyle(color: Color(0xFF94A3B8))),
                  ),
                  _buildBulletSide('STAR Optimized Rewrite', '"${item.revised}"', true, index),
                ],
              );
            }
          }),

          // Explainer footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: const Color(0xFFF8FAFC),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(LucideIcons.info, color: Color(0xFF10B981), size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Why this helps: ${item.impact}',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w500, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletSide(String title, String text, bool isRevised, int index) {
    final bgColor = isRevised ? const Color(0xFFECFDF5) : const Color(0xFFF8FAFC);
    final borderCol = isRevised ? const Color(0x3F10B981) : const Color(0xFFE2E8F0);
    final textCol = isRevised ? const Color(0xFF065F46) : const Color(0xFF475569);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isRevised ? const Color(0xFF059669) : const Color(0xFF64748B)),
              ),
              if (isRevised)
                TextButton(
                  onPressed: () => _copyToClipboard(text.replaceAll('"', ''), index),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    _copiedIndex == index ? 'Copied!' : 'Copy',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: TextStyle(fontSize: 12, height: 1.45, fontStyle: FontStyle.italic, color: textCol),
          ),
        ],
      ),
    );
  }

  Widget _buildJobsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Career Compatibility & Suggested Roles',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 4),
        const Text(
          'Based on the skills, technical competencies, and professional experience extracted from your resume, the system recommends these potential roles.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
        const SizedBox(height: 20),

        // List of Suggested Jobs
        Column(
          children: widget.report.suggestedJobs.map((job) => _buildSuggestedJobCard(job)).toList(),
        ),
      ],
    );
  }

  Widget _buildSuggestedJobCard(JobSuggestion job) {
    final bool isHigh = job.confidence.toLowerCase() == 'high';
    final accentColor = isHigh ? const Color(0xFF10B981) : const Color(0xFF3B82F6);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: accentColor, width: 4),
          top: const BorderSide(color: Color(0xFFE2E8F0)),
          right: const BorderSide(color: Color(0xFFE2E8F0)),
          bottom: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                job.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${job.confidence} Fit',
                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: accentColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            job.matchReason,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.4),
          ),
          if (job.suitableSkills.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Matching Capabilities',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 0.5),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: job.suitableSkills
                  .map((skill) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0x3F10B981)),
                        ),
                        child: Text(
                          skill,
                          style: const TextStyle(fontSize: 9, color: Color(0xFF065F46), fontWeight: FontWeight.bold),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class ScoreGauge extends StatelessWidget {
  final int score;
  final String label;

  const ScoreGauge({super.key, required this.score, required this.label});

  Color _getScoreColor(int s) {
    if (s >= 80) return const Color(0xFF10B981);
    if (s >= 60) return const Color(0xFFF59E0B);
    return const Color(0xFFF43F5E);
  }

  @override
  Widget build(BuildContext context) {
    final color = _getScoreColor(score);
    return Column(
      children: [
        SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GaugePainter(score: score, color: color),
                ),
              ),
              Text(
                '$score%',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  final int score;
  final Color color;

  _GaugePainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 3;

    final trackPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    final sweepAngle = (score / 100) * 2 * pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.score != score || oldDelegate.color != color;
  }
}
