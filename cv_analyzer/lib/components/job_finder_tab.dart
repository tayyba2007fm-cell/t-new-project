import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:lucide_icons/lucide_icons.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'dart:convert';
import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import '../utils/gemini_service.dart';

class JobFinderTab extends StatefulWidget {
  final String apiKey;

  const JobFinderTab({super.key, required this.apiKey});

  @override
  State<JobFinderTab> createState() => _JobFinderTabState();
}

class _JobFinderTabState extends State<JobFinderTab> {
  final _resumeController = TextEditingController();
  fp.PlatformFile? _selectedFile;

  bool _loading = false;
  int _loadingStep = 0;
  Timer? _loadingTimer;
  String _error = '';
  List<JobSuggestion>? _suggestions;

  final List<String> _loadingSteps = [
    "Parsing resume layout & structure...",
    "Extracting core skills & technical capabilities...",
    "Cross-referencing roles in international job markets...",
    "Evaluating profile seniority & leadership markers...",
    "Calculating matching confidence parameters...",
    "Synthesizing skills development roadmaps..."
  ];

  @override
  void dispose() {
    _resumeController.dispose();
    _loadingTimer?.cancel();
    super.dispose();
  }

  void _startLoadingTimer() {
    _loadingStep = 0;
    _loadingTimer?.cancel();
    _loadingTimer = Timer.periodic(const Duration(milliseconds: 1800), (timer) {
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

  Future<void> _handleGetSuggestions() async {
    final resume = _resumeController.text.trim();
    if (resume.isEmpty) {
      setState(() {
        _error = 'Please provide your resume text or upload a resume file.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
      _suggestions = null;
    });
    _startLoadingTimer();

    try {
      final res = await suggestJobsForResume(resume, widget.apiKey);
      setState(() {
        _suggestions = res;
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

  Future<void> _searchJobsOnLinkedIn(String jobTitle) async {
    final urlString = 'https://www.linkedin.com/jobs/search/?keywords=${Uri.encodeComponent(jobTitle)}';
    final url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool isDesktop = width > 800;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Career Pathfinder',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Upload your resume to discover matching job profiles, critical capabilities, and a targeted roadmap of skills to learn.',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(LucideIcons.compass, color: const Color(0xFF10B981), size: 32),
                ],
              ),
              const SizedBox(height: 32),

              // ── Split Layout ──
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 1, child: _buildInputPanel()),
                    const SizedBox(width: 24),
                    Expanded(flex: 1, child: _buildResultsPanel()),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildInputPanel(),
                    const SizedBox(height: 24),
                    _buildResultsPanel(),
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
          const Text(
            'Upload Resume for Job Matching',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 20),

          // File Upload Zone
          const Text('Resume Upload', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF334155))),
          const SizedBox(height: 8),
          InkWell(
            onTap: _pickFile,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _selectedFile != null ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    LucideIcons.upload,
                    size: 24,
                    color: _selectedFile != null ? const Color(0xFF10B981) : const Color(0xFF64748B),
                  ),
                  const SizedBox(height: 8),
                  if (_selectedFile != null)
                    Text(
                      _selectedFile!.name,
                      style: const TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.bold, fontSize: 14),
                      textAlign: TextAlign.center,
                    )
                  else
                    const Text(
                      'Select Resume File',
                      style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  const SizedBox(height: 4),
                  const Text(
                    'PDF or TXT',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Resume Content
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
              hintText: 'Paste your full resume text details here...',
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
            onPressed: _loading ? null : _handleGetSuggestions,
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
                : const Icon(LucideIcons.sparkles, size: 16),
            label: Text(_loading ? 'Matching Career Paths...' : 'Suggest Matching Jobs', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsPanel() {
    if (_loading) {
      final double progress = ((_loadingStep + 1) / _loadingSteps.length);
      return Container(
        height: 480,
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
                const CircularProgressIndicator(color: Color(0xFF3B82F6)),
                const SizedBox(height: 24),
                const Text(
                  'Discovering Career Profiles',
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
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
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

    if (_suggestions == null) {
      return Container(
        height: 480,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.compass, color: Color(0xFF94A3B8), size: 48),
              SizedBox(height: 16),
              Text(
                'Career Map Awaiting',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              SizedBox(height: 6),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  'Provide your resume details on the left, then trigger matching suggestions to discover ideal job paths and custom upskilling roadmaps.',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final list = _suggestions!;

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
          const Text(
            'Recommended Job Roles',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 4),
          const Text(
            'The AI analyzed your credentials and identified these high-compatibility career opportunities:',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
          const SizedBox(height: 20),

          Column(
            children: list.map((job) => _buildJobSuggestionCard(job)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildJobSuggestionCard(JobSuggestion job) {
    final bool isHigh = job.confidence.toLowerCase() == 'high';
    final accentColor = isHigh ? const Color(0xFF10B981) : const Color(0xFF3B82F6);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      job.matchReason,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${job.confidence} Fit',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => _searchJobsOnLinkedIn(job.title),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      foregroundColor: const Color(0xFF334155),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      elevation: 0,
                    ),
                    icon: const Icon(LucideIcons.search, size: 10),
                    label: const Text(
                      'Search Jobs',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Matching Skills vs Skills to learn
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (job.suitableSkills.isNotEmpty)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(LucideIcons.checkCircle, color: Color(0xFF10B981), size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Matching Skills',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: job.suitableSkills
                            .map((s) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0x3F10B981)),
                                  ),
                                  child: Text(
                                    s,
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF065F46), fontWeight: FontWeight.w600),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 12),
              if (job.skillsToAcquire.isNotEmpty)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(LucideIcons.graduationCap, color: Color(0xFF3B82F6), size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Gaps to Learn',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: job.skillsToAcquire
                            .map((s) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0x3F3B82F6)),
                                  ),
                                  child: Text(
                                    s,
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF1E40AF), fontWeight: FontWeight.w600),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
