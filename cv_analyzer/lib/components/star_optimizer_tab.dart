import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../utils/gemini_service.dart';

class STAROptimizerTab extends StatefulWidget {
  final String apiKey;

  const STAROptimizerTab({super.key, required this.apiKey});

  @override
  State<STAROptimizerTab> createState() => _STAROptimizerTabState();
}

class _STAROptimizerTabState extends State<STAROptimizerTab> {
  final _bulletController = TextEditingController();
  final _titleController = TextEditingController();
  final _skillsController = TextEditingController();

  bool _loading = false;
  String _error = '';
  BulletOptimizationResult? _result;
  bool _copied = false;

  @override
  void dispose() {
    _bulletController.dispose();
    _titleController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _handleOptimize() async {
    final bullet = _bulletController.text.trim();
    if (bullet.isEmpty) {
      setState(() {
        _error = 'Please enter a bullet point to optimize.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
      _result = null;
      _copied = false;
    });

    try {
      final res = await optimizeBulletPoint(
        bullet,
        _skillsController.text.trim(),
        _titleController.text.trim(),
        widget.apiKey,
      );
      setState(() {
        _result = res;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    setState(() {
      _copied = true;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copied = false;
        });
      }
    });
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
              // ── Tab Header ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'STAR Bullet Optimizer',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Transform passive task descriptions into high-impact, results-driven professional statements.',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(LucideIcons.sparkles, color: Color(0xFF10B981), size: 32),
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
            'Enter Bullet Point Details',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 20),

          // Weak Bullet Text area
          const Row(
            children: [
              Text('Weak Resume Bullet Point', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF334155))),
              Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _bulletController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'e.g. Responsible for managing the company website and updating contents.',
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
          const SizedBox(height: 4),
          const Text(
            'Avoid passive statements like "responsible for", "helped", or "worked on".',
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
          ),
          const SizedBox(height: 20),

          // Target Job Title and Skills in row or column
          LayoutBuilder(builder: (context, fieldConstraints) {
            final fieldWidth = fieldConstraints.maxWidth;
            if (fieldWidth > 450) {
              return Row(
                children: [
                  Expanded(child: _buildTextField('Target Job Title', 'e.g. Frontend Engineer', _titleController)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField('Target Skills', 'e.g. React, Next.js, SEO', _skillsController)),
                ],
              );
            } else {
              return Column(
                children: [
                  _buildTextField('Target Job Title', 'e.g. Frontend Engineer', _titleController),
                  const SizedBox(height: 16),
                  _buildTextField('Target Skills', 'e.g. React, Next.js, SEO', _skillsController),
                ],
              );
            }
          }),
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
            onPressed: _loading ? null : _handleOptimize,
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
            label: Text(_loading ? 'Optimizing with AI...' : 'Optimize Bullet Point', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 32),

          // STAR method explainer card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.helpCircle, color: Color(0xFF10B981), size: 18),
                    SizedBox(width: 8),
                    Text(
                      'What is the STAR Method?',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  'Recruiters scan bullet points in seconds. The STAR structure keeps achievements organized:',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                SizedBox(height: 8),
                Text('• S - Situation: Context of the work.', style: TextStyle(fontSize: 12, color: Color(0xFF475569))),
                Text('• T - Task: The goal or problem faced.', style: TextStyle(fontSize: 12, color: Color(0xFF475569))),
                Text('• A - Action: Specific actions you took (using tech stack/skills).', style: TextStyle(fontSize: 12, color: Color(0xFF475569))),
                Text('• R - Result: The quantifiable impact (%, \$, speed, customer satisfaction).', style: TextStyle(fontSize: 12, color: Color(0xFF475569))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF334155))),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
      ],
    );
  }

  Widget _buildResultsPanel() {
    if (_loading) {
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
              CircularProgressIndicator(color: Color(0xFF10B981)),
              SizedBox(height: 16),
              Text(
                'Formulating STAR syntax...',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              SizedBox(height: 4),
              Text(
                'Aligning action verbs and metrics',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    if (_result == null) {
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
              Icon(LucideIcons.fileText, color: Color(0xFF94A3B8), size: 48),
              SizedBox(height: 16),
              Text(
                'Optimized Bullet Awaiting',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              SizedBox(height: 6),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  'Input a sentence on the left and tap optimize. The AI rewrite and STAR breakdown will appear here.',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final res = _result!;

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
          // Optimized Bullet Statement Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0x3F10B981)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Optimized Bullet Point',
                      style: TextStyle(color: Color(0xFF059669), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    TextButton.icon(
                      onPressed: () => _copyToClipboard(res.revised),
                      icon: Icon(
                        _copied ? LucideIcons.check : LucideIcons.copy,
                        size: 14,
                        color: const Color(0xFF059669),
                      ),
                      label: Text(
                        _copied ? 'Copied!' : 'Copy',
                        style: const TextStyle(color: Color(0xFF059669), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '"${res.revised}"',
                  style: const TextStyle(
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF065F46),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // STAR Breakdown
          const Text(
            'STAR Component Breakdown',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A), letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          _buildStarComponentRow('S', 'Situation', res.breakdown['situation'] ?? 'N/A', const Color(0xFF3B82F6)),
          const SizedBox(height: 12),
          _buildStarComponentRow('T', 'Task', res.breakdown['task'] ?? 'N/A', const Color(0xFF84CC16)),
          const SizedBox(height: 12),
          _buildStarComponentRow('A', 'Action', res.breakdown['action'] ?? 'N/A', const Color(0xFF10B981)),
          const SizedBox(height: 12),
          _buildStarComponentRow('R', 'Result', res.breakdown['result'] ?? 'N/A', const Color(0xFFF59E0B)),

          const SizedBox(height: 24),

          // Optimization Analysis Tips
          if (res.tips.isNotEmpty) ...[
            const Divider(color: Color(0xFFE2E8F0)),
            const SizedBox(height: 16),
            const Text(
              'Optimization Analysis',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A), letterSpacing: 0.5),
            ),
            const SizedBox(height: 10),
            Column(
              children: res.tips
                  .map((tip) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(LucideIcons.info, color: Color(0xFF10B981), size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                tip,
                                style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStarComponentRow(String letter, String label, String text, Color themeColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: themeColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              letter,
              style: TextStyle(color: themeColor, fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 2),
              Text(
                text,
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.45),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
