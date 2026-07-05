import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'dart:convert';
import 'dart:html' as html; // Safe on Web
import 'package:flutter/foundation.dart'; // for kIsWeb
import '../utils/gemini_service.dart';

// CV Models
class PersonalInfo {
  String name = '';
  String title = '';
  String email = '';
  String phone = '';
  String location = '';
  String linkedin = '';
  String website = '';
  String summary = '';
}

class ExperienceEntry {
  String id = DateTime.now().toString() + UniqueKey().toString();
  String company = '';
  String role = '';
  String location = '';
  String startDate = '';
  String endDate = '';
  bool current = false;
  List<String> bullets = [''];
}

class EducationEntry {
  String id = DateTime.now().toString() + UniqueKey().toString();
  String institution = '';
  String degree = '';
  String field = '';
  String startDate = '';
  String endDate = '';
  String gpa = '';
  String honors = '';
}

class SkillsInfo {
  String technical = '';
  String soft = '';
  String languages = '';
}

class ProjectEntry {
  String id = DateTime.now().toString() + UniqueKey().toString();
  String name = '';
  String tech = '';
  String url = '';
  String desc = '';
}

class CertificationEntry {
  String id = DateTime.now().toString() + UniqueKey().toString();
  String name = '';
  String issuer = '';
  String date = '';
  String credentialId = '';
}

class CVData {
  PersonalInfo personal = PersonalInfo();
  List<ExperienceEntry> experience = [];
  List<EducationEntry> education = [];
  SkillsInfo skills = SkillsInfo();
  List<ProjectEntry> projects = [];
  List<CertificationEntry> certifications = [];
}

class CreateCVTab extends StatefulWidget {
  final Function(String, String) onCVAnalyze;

  const CreateCVTab({super.key, required this.onCVAnalyze});

  @override
  State<CreateCVTab> createState() => _CreateCVTabState();
}

class _CreateCVTabState extends State<CreateCVTab> {
  final CVData _cv = CVData();
  String _activeSection = 'personal';
  bool _previewMode = false;

  void _addExperience() {
    setState(() {
      _cv.experience.add(ExperienceEntry());
    });
  }

  void _removeExperience(String id) {
    setState(() {
      _cv.experience.removeWhere((e) => e.id == id);
    });
  }

  void _addEducation() {
    setState(() {
      _cv.education.add(EducationEntry());
    });
  }

  void _removeEducation(String id) {
    setState(() {
      _cv.education.removeWhere((e) => e.id == id);
    });
  }

  void _addProject() {
    setState(() {
      _cv.projects.add(ProjectEntry());
    });
  }

  void _removeProject(String id) {
    setState(() {
      _cv.projects.removeWhere((p) => p.id == id);
    });
  }

  void _addCertification() {
    setState(() {
      _cv.certifications.add(CertificationEntry());
    });
  }

  void _removeCertification(String id) {
    setState(() {
      _cv.certifications.removeWhere((c) => c.id == id);
    });
  }

  String _buildPlainText() {
    final personal = _cv.personal;
    final experience = _cv.experience;
    final education = _cv.education;
    final skills = _cv.skills;
    final projects = _cv.projects;
    final certifications = _cv.certifications;

    String t = '';
    if (personal.name.isNotEmpty) t += '${personal.name}\n';
    if (personal.title.isNotEmpty) t += '${personal.title}\n';
    if (personal.email.isNotEmpty) t += 'Email: ${personal.email}\n';
    if (personal.phone.isNotEmpty) t += 'Phone: ${personal.phone}\n';
    if (personal.location.isNotEmpty) t += 'Location: ${personal.location}\n';
    if (personal.linkedin.isNotEmpty) t += 'LinkedIn: ${personal.linkedin}\n';
    if (personal.website.isNotEmpty) t += 'Website: ${personal.website}\n';
    if (personal.summary.isNotEmpty) t += '\nSUMMARY\n${personal.summary}\n';

    if (experience.isNotEmpty) {
      t += '\nEXPERIENCE\n';
      for (final e in experience) {
        t += '${e.role} at ${e.company} | ${e.startDate} – ${e.current ? "Present" : e.endDate}\n';
        for (final b in e.bullets) {
          if (b.trim().isNotEmpty) t += '• $b\n';
        }
      }
    }
    if (education.isNotEmpty) {
      t += '\nEDUCATION\n';
      for (final e in education) {
        t += '${e.degree} in ${e.field} — ${e.institution} | ${e.startDate} – ${e.endDate}\n';
        if (e.gpa.isNotEmpty) t += 'GPA: ${e.gpa}\n';
        if (e.honors.isNotEmpty) t += '${e.honors}\n';
      }
    }
    if (skills.technical.isNotEmpty) t += '\nTECHNICAL SKILLS\n${skills.technical}\n';
    if (skills.soft.isNotEmpty) t += '\nSOFT SKILLS\n${skills.soft}\n';
    if (skills.languages.isNotEmpty) t += '\nLANGUAGES\n${skills.languages}\n';

    if (projects.isNotEmpty) {
      t += '\nPROJECTS\n';
      for (final p in projects) {
        t += '${p.name} | ${p.tech}\n${p.desc}\n';
      }
    }
    if (certifications.isNotEmpty) {
      t += '\nCERTIFICATIONS\n';
      for (final c in certifications) {
        t += '${c.name} — ${c.issuer} (${c.date})\n';
      }
    }
    return t;
  }

  void _handleAnalyze() {
    final text = _buildPlainText();
    widget.onCVAnalyze('analyzer', text);
  }

  void _handleDownloadPdf() {
    // Generate PDF using syncfusion_flutter_pdf
    final PdfDocument document = PdfDocument();
    final PdfPage page = document.pages.add();

    final PdfFont titleFont = PdfStandardFont(PdfFontFamily.helvetica, 22, style: PdfFontStyle.bold);
    final PdfFont subtitleFont = PdfStandardFont(PdfFontFamily.helvetica, 14, style: PdfFontStyle.bold);
    final PdfFont sectionFont = PdfStandardFont(PdfFontFamily.helvetica, 12, style: PdfFontStyle.bold);
    final PdfFont bodyFont = PdfStandardFont(PdfFontFamily.helvetica, 10);
    final PdfFont italicFont = PdfStandardFont(PdfFontFamily.helvetica, 10, style: PdfFontStyle.italic);

    double y = 20;

    // Header
    page.graphics.drawString(_cv.personal.name.isNotEmpty ? _cv.personal.name : 'Your Name', titleFont, bounds: Rect.fromLTWH(0, y, 500, 30));
    y += 26;

    if (_cv.personal.title.isNotEmpty) {
      page.graphics.drawString(_cv.personal.title, subtitleFont, bounds: Rect.fromLTWH(0, y, 500, 20));
      y += 20;
    }

    String contactStr = '';
    if (_cv.personal.email.isNotEmpty) contactStr += '${_cv.personal.email} | ';
    if (_cv.personal.phone.isNotEmpty) contactStr += '${_cv.personal.phone} | ';
    if (_cv.personal.location.isNotEmpty) contactStr += '${_cv.personal.location} | ';
    if (_cv.personal.linkedin.isNotEmpty) contactStr += 'LinkedIn: ${_cv.personal.linkedin}';
    if (contactStr.endsWith(' | ')) contactStr = contactStr.substring(0, contactStr.length - 3);

    page.graphics.drawString(contactStr, bodyFont, bounds: Rect.fromLTWH(0, y, 500, 16));
    y += 24;

    // Divider line
    page.graphics.drawLine(PdfPen(PdfColor(148, 163, 184)), Offset(0, y), Offset(500, y));
    y += 12;

    // Summary
    if (_cv.personal.summary.isNotEmpty) {
      page.graphics.drawString('PROFESSIONAL SUMMARY', sectionFont, bounds: Rect.fromLTWH(0, y, 500, 18));
      y += 16;
      page.graphics.drawString(_cv.personal.summary, bodyFont, bounds: Rect.fromLTWH(0, y, 500, 60));
      y += 50;
    }

    // Work Experience
    if (_cv.experience.isNotEmpty) {
      page.graphics.drawString('WORK EXPERIENCE', sectionFont, bounds: Rect.fromLTWH(0, y, 500, 18));
      y += 18;
      for (final exp in _cv.experience) {
        String expTitle = '${exp.role} · ${exp.company}';
        String dates = '${exp.startDate} - ${exp.current ? 'Present' : exp.endDate}';
        page.graphics.drawString(expTitle, bodyFont, bounds: Rect.fromLTWH(0, y, 350, 16));
        page.graphics.drawString(dates, italicFont, bounds: Rect.fromLTWH(360, y, 140, 16));
        y += 14;

        for (final bullet in exp.bullets) {
          if (bullet.trim().isNotEmpty) {
            page.graphics.drawString('• $bullet', bodyFont, bounds: Rect.fromLTWH(10, y, 480, 24));
            y += 14;
          }
        }
        y += 6;
      }
      y += 10;
    }

    // Education
    if (_cv.education.isNotEmpty) {
      page.graphics.drawString('EDUCATION', sectionFont, bounds: Rect.fromLTWH(0, y, 500, 18));
      y += 18;
      for (final edu in _cv.education) {
        String eduTitle = '${edu.degree}${edu.field.isNotEmpty ? ' in ${edu.field}' : ''} · ${edu.institution}';
        String dates = '${edu.startDate} - ${edu.endDate}';
        page.graphics.drawString(eduTitle, bodyFont, bounds: Rect.fromLTWH(0, y, 350, 16));
        page.graphics.drawString(dates, italicFont, bounds: Rect.fromLTWH(360, y, 140, 16));
        y += 14;
        if (edu.gpa.isNotEmpty) {
          page.graphics.drawString('GPA: ${edu.gpa} · ${edu.honors}', bodyFont, bounds: Rect.fromLTWH(0, y, 500, 14));
          y += 14;
        }
      }
      y += 10;
    }

    // Skills
    if (_cv.skills.technical.isNotEmpty || _cv.skills.soft.isNotEmpty) {
      page.graphics.drawString('SKILLS', sectionFont, bounds: Rect.fromLTWH(0, y, 500, 18));
      y += 18;
      if (_cv.skills.technical.isNotEmpty) {
        page.graphics.drawString('Technical: ${_cv.skills.technical}', bodyFont, bounds: Rect.fromLTWH(0, y, 500, 24));
        y += 16;
      }
      if (_cv.skills.soft.isNotEmpty) {
        page.graphics.drawString('Soft Skills: ${_cv.skills.soft}', bodyFont, bounds: Rect.fromLTWH(0, y, 500, 24));
        y += 16;
      }
    }

    // Save and Download
    final bytes = document.saveSync();
    document.dispose();

    if (kIsWeb) {
      // Trigger Web download
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = url
        ..style.display = 'none'
        ..download = 'CV_${_cv.personal.name.replaceAll(' ', '_')}.pdf';
      html.document.body!.children.add(anchor);
      anchor.click();
      html.document.body!.children.remove(anchor);
      html.Url.revokeObjectUrl(url);
    } else {
      // On desktop/mobile, just notify (would use path_provider / share in full app)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF Generated successfully! (Saved in memory on Desktop/Mobile)')),
      );
    }
  }

  int _countCompletedSections() {
    int n = 0;
    if (_cv.personal.name.isNotEmpty && _cv.personal.email.isNotEmpty) n++;
    if (_cv.personal.summary.isNotEmpty) n++;
    if (_cv.experience.isNotEmpty) n++;
    if (_cv.education.isNotEmpty) n++;
    if (_cv.skills.technical.isNotEmpty) n++;
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final int completed = _countCompletedSections();

    return LayoutBuilder(builder: (context, constraints) {
      final double width = constraints.maxWidth;
      final bool isDesktop = width > 900;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create Your CV',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Fill in your details on the left and see your professional CV update live on the right.',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        children: [
                          const Icon(LucideIcons.checkCircle, size: 14, color: Color(0xFF10B981)),
                          const SizedBox(width: 6),
                          Text(
                            '$completed / 5 sections complete',
                            style: const TextStyle(color: Color(0xFF059669), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _previewMode = !_previewMode;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF334155),
                        elevation: 0,
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      icon: Icon(_previewMode ? LucideIcons.edit : LucideIcons.eye, size: 14),
                      label: Text(_previewMode ? 'Edit Mode' : 'Full Preview', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    ElevatedButton.icon(
                      onPressed: _handleDownloadPdf,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      icon: const Icon(LucideIcons.download, size: 14),
                      label: const Text('Download PDF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Layout Split
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Form Editor
                if (!_previewMode)
                  Expanded(
                    flex: isDesktop ? 1 : 1,
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          // Tab Selectors
                          _buildSectionTabs(isDesktop),
                          const Divider(height: 1, color: Color(0xFFE2E8F0)),
                          // Active Form
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(20),
                              child: _buildActiveFormBody(),
                            ),
                          ),
                          // Actions footer
                          _buildFormFooter(),
                        ],
                      ),
                    ),
                  ),

                // Live Preview
                if (isDesktop || _previewMode)
                  Expanded(
                    flex: 1,
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A000000),
                            blurRadius: 10,
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                            ),
                            child: const Row(
                              children: [
                                Icon(LucideIcons.eye, size: 14, color: Color(0xFF64748B)),
                                SizedBox(width: 8),
                                Text(
                                  'Live Preview',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569)),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1, color: Color(0xFFE2E8F0)),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: _CVPreviewWidget(cv: _cv),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSectionTabs(bool isDesktop) {
    final tabs = [
      {'id': 'personal', 'label': 'Personal Info', 'icon': LucideIcons.user},
      {'id': 'experience', 'label': 'Experience', 'icon': LucideIcons.briefcase},
      {'id': 'education', 'label': 'Education', 'icon': LucideIcons.graduationCap},
      {'id': 'skills', 'label': 'Skills', 'icon': LucideIcons.wrench},
      {'id': 'projects', 'label': 'Projects', 'icon': LucideIcons.folderOpen},
      {'id': 'certifications', 'label': 'Certifications', 'icon': LucideIcons.award},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: tabs.map((tab) {
            final bool isActive = _activeSection == tab['id'];
            return Padding(
              padding: const EdgeInsets.only(right: 6.0),
              child: ActionChip(
                onPressed: () {
                  setState(() {
                    _activeSection = tab['id'] as String;
                  });
                },
                backgroundColor: isActive ? const Color(0xFFECFDF5) : Colors.transparent,
                label: Row(
                  children: [
                    Icon(tab['icon'] as IconData, size: 13, color: isActive ? const Color(0xFF10B981) : const Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    Text(
                      tab['label'] as String,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isActive ? const Color(0xFF065F46) : const Color(0xFF475569)),
                    ),
                  ],
                ),
                side: BorderSide(color: isActive ? const Color(0x3F10B981) : const Color(0xFFE2E8F0)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildActiveFormBody() {
    switch (_activeSection) {
      case 'personal':
        return _buildPersonalInfoForm();
      case 'experience':
        return _buildExperienceForm();
      case 'education':
        return _buildEducationForm();
      case 'skills':
        return _buildSkillsForm();
      case 'projects':
        return _buildProjectsForm();
      case 'certifications':
        return _buildCertificationsForm();
      default:
        return const SizedBox();
    }
  }

  Widget _buildPersonalInfoForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Personal Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        _buildInputField('Full Name *', 'e.g. Sarah Johnson', (v) => _cv.personal.name = v, _cv.personal.name),
        _buildInputField('Job Title', 'e.g. Senior Software Engineer', (v) => _cv.personal.title = v, _cv.personal.title),
        _buildInputField('Email *', 'you@email.com', (v) => _cv.personal.email = v, _cv.personal.email),
        _buildInputField('Phone', '+1 (555) 000-0000', (v) => _cv.personal.phone = v, _cv.personal.phone),
        _buildInputField('Location', 'City, Country', (v) => _cv.personal.location = v, _cv.personal.location),
        _buildInputField('LinkedIn', 'linkedin.com/in/username', (v) => _cv.personal.linkedin = v, _cv.personal.linkedin),
        _buildInputField('Website / Portfolio', 'yourportfolio.com', (v) => _cv.personal.website = v, _cv.personal.website),
        _buildTextAreaField('Summary', 'Write 2–4 sentences highlighting your experience, key skills, and career goals…', (v) => _cv.personal.summary = v, _cv.personal.summary),
      ],
    );
  }

  Widget _buildExperienceForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Work Experience', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            TextButton.icon(
              onPressed: _addExperience,
              icon: const Icon(LucideIcons.plus, size: 14),
              label: const Text('Add Job', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF10B981)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_cv.experience.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32.0),
            child: Center(
              child: Text(
                'No experience added yet. Tap Add Job to start.',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontStyle: FontStyle.italic),
              ),
            ),
          )
        else
          Column(
            children: _cv.experience.map((exp) => _buildExperienceEntryCard(exp)).toList(),
          ),
      ],
    );
  }

  Widget _buildExperienceEntryCard(ExperienceEntry exp) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    exp.role.isNotEmpty || exp.company.isNotEmpty ? '${exp.role} @ ${exp.company}' : 'Job Entry',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeExperience(exp.id),
                  icon: const Icon(LucideIcons.trash2, size: 14, color: Colors.red),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildInputField('Role *', 'Software Engineer', (v) => setState(() => exp.role = v), exp.role)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputField('Company *', 'Google Inc.', (v) => setState(() => exp.company = v), exp.company)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _buildInputField('Location', 'Remote', (v) => setState(() => exp.location = v), exp.location)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputField('Start Date', 'Jan 2022', (v) => setState(() => exp.startDate = v), exp.startDate)),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    title: const Text('I currently work here', style: TextStyle(fontSize: 12)),
                    value: exp.current,
                    onChanged: (v) {
                      setState(() {
                        exp.current = v ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Visibility(
                    visible: !exp.current,
                    child: _buildInputField('End Date', 'Dec 2023', (v) => setState(() => exp.endDate = v), exp.endDate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Bullet Points', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
            const SizedBox(height: 6),
            Column(
              children: exp.bullets.asMap().entries.map((bulletEntry) {
                final int bIdx = bulletEntry.key;
                final String bVal = bulletEntry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: Row(
                    children: [
                      const Text('• ', style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: TextField(
                          onChanged: (v) {
                            exp.bullets[bIdx] = v;
                            setState(() {});
                          },
                          controller: TextEditingController(text: bVal)..selection = TextSelection.fromPosition(TextPosition(offset: bVal.length)),
                          style: const TextStyle(fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'Describe an achievement with a result metric…',
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                      ),
                      if (exp.bullets.length > 1) ...[
                        const SizedBox(width: 4),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              exp.bullets.removeAt(bIdx);
                            });
                          },
                          icon: const Icon(LucideIcons.trash2, size: 12, color: Colors.red),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    exp.bullets.add('');
                  });
                },
                icon: const Icon(LucideIcons.plus, size: 12),
                label: const Text('Add Bullet', style: TextStyle(fontSize: 11)),
                style: TextButton.styleFrom(foregroundColor: const Color(0xFF10B981), padding: EdgeInsets.zero, minimumSize: Size.zero),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Education', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            TextButton.icon(
              onPressed: _addEducation,
              icon: const Icon(LucideIcons.plus, size: 14),
              label: const Text('Add Education', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF10B981)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_cv.education.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32.0),
            child: Center(
              child: Text(
                'No education entries yet.',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontStyle: FontStyle.italic),
              ),
            ),
          )
        else
          Column(
            children: _cv.education.map((edu) => _buildEducationEntryCard(edu)).toList(),
          ),
      ],
    );
  }

  Widget _buildEducationEntryCard(EducationEntry edu) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    edu.institution.isNotEmpty || edu.degree.isNotEmpty ? '${edu.degree} @ ${edu.institution}' : 'Education Entry',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeEducation(edu.id),
                  icon: const Icon(LucideIcons.trash2, size: 14, color: Colors.red),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInputField('Institution *', 'MIT', (v) => setState(() => edu.institution = v), edu.institution),
            Row(
              children: [
                Expanded(child: _buildInputField('Degree', 'Bachelor of Science', (v) => setState(() => edu.degree = v), edu.degree)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputField('Field of Study', 'Computer Science', (v) => setState(() => edu.field = v), edu.field)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _buildInputField('GPA', '3.9 / 4.0', (v) => setState(() => edu.gpa = v), edu.gpa)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputField('Start Date', 'Sep 2019', (v) => setState(() => edu.startDate = v), edu.startDate)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputField('End Date', 'May 2023', (v) => setState(() => edu.endDate = v), edu.endDate)),
              ],
            ),
            _buildInputField('Honors / Achievements', "Dean's List, Summa Cum Laude…", (v) => setState(() => edu.honors = v), edu.honors),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Skills', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        _buildTextAreaField('Technical Skills', 'React, Node.js, Python, AWS, Docker, PostgreSQL…  (comma-separated)', (v) => setState(() => _cv.skills.technical = v), _cv.skills.technical),
        _buildTextAreaField('Soft Skills', 'Leadership, Communication, Problem Solving…  (comma-separated)', (v) => setState(() => _cv.skills.soft = v), _cv.skills.soft),
        _buildInputField('Languages', 'English (Native), Urdu (Native), French (B2)…', (v) => setState(() => _cv.skills.languages = v), _cv.skills.languages),
      ],
    );
  }

  Widget _buildProjectsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Projects', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            TextButton.icon(
              onPressed: _addProject,
              icon: const Icon(LucideIcons.plus, size: 14),
              label: const Text('Add Project', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF10B981)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_cv.projects.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32.0),
            child: Center(
              child: Text(
                'No projects added yet.',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontStyle: FontStyle.italic),
              ),
            ),
          )
        else
          Column(
            children: _cv.projects.map((p) => _buildProjectEntryCard(p)).toList(),
          ),
      ],
    );
  }

  Widget _buildProjectEntryCard(ProjectEntry p) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    p.name.isNotEmpty ? p.name : 'Project Entry',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeProject(p.id),
                  icon: const Icon(LucideIcons.trash2, size: 14, color: Colors.red),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInputField('Project Name *', 'E-commerce Platform', (v) => setState(() => p.name = v), p.name),
            Row(
              children: [
                Expanded(child: _buildInputField('Tech Stack', 'React, FastAPI, PostgreSQL', (v) => setState(() => p.tech = v), p.tech)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputField('URL / GitHub', 'github.com/you/project', (v) => setState(() => p.url = v), p.url)),
              ],
            ),
            _buildTextAreaField('Description', 'Describe what you built, the problem it solved, and key metrics…', (v) => setState(() => p.desc = v), p.desc),
          ],
        ),
      ),
    );
  }

  Widget _buildCertificationsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Certifications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            TextButton.icon(
              onPressed: _addCertification,
              icon: const Icon(LucideIcons.plus, size: 14),
              label: const Text('Add Certification', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF10B981)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_cv.certifications.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32.0),
            child: Center(
              child: Text(
                'No certifications added yet.',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontStyle: FontStyle.italic),
              ),
            ),
          )
        else
          Column(
            children: _cv.certifications.map((c) => _buildCertificationEntryCard(c)).toList(),
          ),
      ],
    );
  }

  Widget _buildCertificationEntryCard(CertificationEntry c) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    c.name.isNotEmpty ? c.name : 'Certification Entry',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeCertification(c.id),
                  icon: const Icon(LucideIcons.trash2, size: 14, color: Colors.red),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInputField('Certificate Name *', 'AWS Solutions Architect', (v) => setState(() => c.name = v), c.name),
            Row(
              children: [
                Expanded(child: _buildInputField('Issuing Organisation', 'Amazon Web Services', (v) => setState(() => c.issuer = v), c.issuer)),
                const SizedBox(width: 12),
                Expanded(child: _buildInputField('Issue Date', 'March 2024', (v) => setState(() => c.date = v), c.date)),
              ],
            ),
            _buildInputField('Credential ID', 'ABC-12345', (v) => setState(() => c.credentialId = v), c.credentialId),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, String hint, Function(String) onChanged, String currentVal) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF475569))),
          const SizedBox(height: 6),
          TextField(
            onChanged: onChanged,
            controller: TextEditingController(text: currentVal)..selection = TextSelection.fromPosition(TextPosition(offset: currentVal.length)),
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFF10B981)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextAreaField(String label, String hint, Function(String) onChanged, String currentVal) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF475569))),
          const SizedBox(height: 6),
          TextField(
            onChanged: onChanged,
            controller: TextEditingController(text: currentVal)..selection = TextSelection.fromPosition(TextPosition(offset: currentVal.length)),
            maxLines: 4,
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFF10B981)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          OutlinedButton(
            onPressed: () {
              // Reset
              setState(() {
                _cv.personal = PersonalInfo();
                _cv.experience = [];
                _cv.education = [];
                _cv.skills = SkillsInfo();
                _cv.projects = [];
                _cv.certifications = [];
              });
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF64748B),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: const Text('Clear All', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _handleAnalyze,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF10B981),
                  side: const BorderSide(color: Color(0x3F10B981)),
                  backgroundColor: const Color(0x1410B981),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                icon: const Icon(LucideIcons.sparkles, size: 14),
                label: const Text('Analyse This CV', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
              ElevatedButton.icon(
                onPressed: _handleDownloadPdf,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                icon: const Icon(LucideIcons.download, size: 14),
                label: const Text('Download PDF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CVPreviewWidget extends StatelessWidget {
  final CVData cv;

  const _CVPreviewWidget({required this.cv});

  @override
  Widget build(BuildContext context) {
    final personal = cv.personal;
    final experience = cv.experience;
    final education = cv.education;
    final skills = cv.skills;
    final projects = cv.projects;
    final certifications = cv.certifications;

    final techSkills = skills.technical.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    final softSkills = skills.soft.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    final languages = skills.languages.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Name and title
        Center(
          child: Column(
            children: [
              Text(
                personal.name.isNotEmpty ? personal.name : 'YOUR FULL NAME',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), letterSpacing: 0.5),
                textAlign: TextAlign.center,
              ),
              if (personal.title.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  personal.title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF10B981)),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 8),
              // Contact details
              Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  if (personal.email.isNotEmpty) _buildContactItem(LucideIcons.mail, personal.email),
                  if (personal.phone.isNotEmpty) _buildContactItem(LucideIcons.phone, personal.phone),
                  if (personal.location.isNotEmpty) _buildContactItem(LucideIcons.mapPin, personal.location),
                  if (personal.linkedin.isNotEmpty) _buildContactItem(LucideIcons.linkedin, personal.linkedin),
                  if (personal.website.isNotEmpty) _buildContactItem(LucideIcons.globe, personal.website),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Summary
        if (personal.summary.isNotEmpty) ...[
          _buildSectionHeader('Professional Summary'),
          Text(
            personal.summary,
            style: const TextStyle(fontSize: 12, color: Color(0xFF334155), height: 1.5),
          ),
          const SizedBox(height: 20),
        ],

        // Experience
        if (experience.isNotEmpty) ...[
          _buildSectionHeader('Work Experience'),
          Column(
            children: experience.map((exp) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                              children: [
                                TextSpan(text: exp.role.isNotEmpty ? exp.role : 'Job Title', style: const TextStyle(fontWeight: FontWeight.bold)),
                                if (exp.company.isNotEmpty) TextSpan(text: ' · ${exp.company}', style: const TextStyle(color: Color(0xFF64748B))),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${exp.startDate}${exp.startDate.isNotEmpty ? (exp.current ? ' - Present' : (exp.endDate.isNotEmpty ? ' - ${exp.endDate}' : '')) : ''}${exp.location.isNotEmpty ? ' · ${exp.location}' : ''}',
                          style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: exp.bullets
                          .where((b) => b.trim().isNotEmpty)
                          .map((b) => Padding(
                                padding: const EdgeInsets.only(left: 8.0, bottom: 2),
                                child: Text('• $b', style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.45)),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],

        // Education
        if (education.isNotEmpty) ...[
          _buildSectionHeader('Education'),
          Column(
            children: education.map((edu) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                              children: [
                                TextSpan(text: edu.degree.isNotEmpty ? edu.degree : 'Degree', style: const TextStyle(fontWeight: FontWeight.bold)),
                                if (edu.field.isNotEmpty) TextSpan(text: ' in ${edu.field}'),
                                if (edu.institution.isNotEmpty) TextSpan(text: ' · ${edu.institution}', style: const TextStyle(color: Color(0xFF64748B))),
                              ],
                            ),
                          ),
                          if (edu.honors.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2.0),
                              child: Text(edu.honors, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${edu.startDate}${edu.startDate.isNotEmpty && edu.endDate.isNotEmpty ? ' - ${edu.endDate}' : ''}',
                          style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
                        ),
                        if (edu.gpa.isNotEmpty)
                          Text('GPA: ${edu.gpa}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],

        // Skills
        if (techSkills.isNotEmpty || softSkills.isNotEmpty || languages.isNotEmpty) ...[
          _buildSectionHeader('Skills'),
          if (techSkills.isNotEmpty) _buildSkillsPreviewRow('Technical:', techSkills),
          if (softSkills.isNotEmpty) _buildSkillsPreviewRow('Soft Skills:', softSkills),
          if (languages.isNotEmpty) _buildSkillsPreviewRow('Languages:', languages),
          const SizedBox(height: 20),
        ],

        // Projects
        if (projects.isNotEmpty) ...[
          _buildSectionHeader('Projects'),
          Column(
            children: projects.map((proj) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(proj.name.isNotEmpty ? proj.name : 'Project Name', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                        if (proj.url.isNotEmpty)
                          Text(proj.url, style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF64748B))),
                      ],
                    ),
                    if (proj.tech.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: Text('Stack: ${proj.tech}', style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF10B981))),
                      ),
                    if (proj.desc.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(proj.desc, style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.45)),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],

        // Certifications
        if (certifications.isNotEmpty) ...[
          _buildSectionHeader('Certifications'),
          Column(
            children: certifications.map((c) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                          children: [
                            TextSpan(text: c.name.isNotEmpty ? c.name : 'Certificate', style: const TextStyle(fontWeight: FontWeight.bold)),
                            if (c.issuer.isNotEmpty) TextSpan(text: ' · ${c.issuer}', style: const TextStyle(color: Color(0xFF64748B))),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${c.date}${c.credentialId.isNotEmpty ? ' · ID: ${c.credentialId}' : ''}',
                      style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildContactItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF64748B)),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF10B981), letterSpacing: 1),
        ),
        const SizedBox(height: 4),
        const Divider(height: 1, color: Color(0xFFECFDF5)),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildSkillsPreviewRow(String category, List<String> list) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(category, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
          ),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: list
                  .map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(fontSize: 10, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
