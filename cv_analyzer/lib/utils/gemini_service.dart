import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class FormatIssue {
  final String name;
  final String status; // 'pass', 'warning', 'fail'
  final String detail;

  FormatIssue({required this.name, required this.status, required this.detail});

  factory FormatIssue.fromJson(Map<String, dynamic> json) => FormatIssue(
        name: json['name'] ?? '',
        status: json['status'] ?? 'warning',
        detail: json['detail'] ?? '',
      );

  Map<String, dynamic> toJson() => {'name': name, 'status': status, 'detail': detail};
}

class BulletSuggestion {
  final String original;
  final String revised;
  final String impact;

  BulletSuggestion({required this.original, required this.revised, required this.impact});

  factory BulletSuggestion.fromJson(Map<String, dynamic> json) => BulletSuggestion(
        original: json['original'] ?? '',
        revised: json['revised'] ?? '',
        impact: json['impact'] ?? '',
      );

  Map<String, dynamic> toJson() => {'original': original, 'revised': revised, 'impact': impact};
}

class FeedbackDetail {
  final String status; // 'good', 'warning', 'fail'
  final String title;
  final String notes;

  FeedbackDetail({required this.status, required this.title, required this.notes});

  factory FeedbackDetail.fromJson(Map<String, dynamic> json) => FeedbackDetail(
        status: json['status'] ?? 'warning',
        title: json['title'] ?? '',
        notes: json['notes'] ?? '',
      );

  Map<String, dynamic> toJson() => {'status': status, 'title': title, 'notes': notes};
}

class ActionPlanItem {
  final String step;
  final String title;
  final String text;

  ActionPlanItem({required this.step, required this.title, required this.text});

  factory ActionPlanItem.fromJson(Map<String, dynamic> json) => ActionPlanItem(
        step: json['step'] ?? '',
        title: json['title'] ?? '',
        text: json['text'] ?? '',
      );

  Map<String, dynamic> toJson() => {'step': step, 'title': title, 'text': text};
}

class JobSuggestion {
  final String title;
  final String matchReason;
  final String confidence; // 'High', 'Medium', 'Low'
  final List<String> suitableSkills;
  final List<String> skillsToAcquire;

  JobSuggestion({
    required this.title,
    required this.matchReason,
    required this.confidence,
    required this.suitableSkills,
    required this.skillsToAcquire,
  });

  factory JobSuggestion.fromJson(Map<String, dynamic> json) {
    return JobSuggestion(
      title: json['title'] ?? '',
      matchReason: json['matchReason'] ?? '',
      confidence: json['confidence'] ?? 'Medium',
      suitableSkills: List<String>.from(json['suitableSkills'] ?? []),
      skillsToAcquire: List<String>.from(json['skillsToAcquire'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'matchReason': matchReason,
        'confidence': confidence,
        'suitableSkills': suitableSkills,
        'skillsToAcquire': skillsToAcquire,
      };
}

class AnalysisResult {
  final int atsScore;
  final int matchScore;
  final int readabilityScore;
  final String readabilityStatus; // 'Good', 'Average', 'Needs Work'
  final String readabilityFeedback;
  final List<String> matchedKeywords;
  final List<String> missingKeywords;
  final List<FormatIssue> formatIssues;
  final List<BulletSuggestion> bulletSuggestions;
  final Map<String, FeedbackDetail> feedback;
  final List<ActionPlanItem> actionPlan;
  final List<JobSuggestion> suggestedJobs;

  AnalysisResult({
    required this.atsScore,
    required this.matchScore,
    required this.readabilityScore,
    required this.readabilityStatus,
    required this.readabilityFeedback,
    required this.matchedKeywords,
    required this.missingKeywords,
    required this.formatIssues,
    required this.bulletSuggestions,
    required this.feedback,
    required this.actionPlan,
    required this.suggestedJobs,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    final feedbackMap = <String, FeedbackDetail>{};
    if (json['feedback'] != null) {
      json['feedback'].forEach((k, v) {
        feedbackMap[k] = FeedbackDetail.fromJson(v);
      });
    }
    return AnalysisResult(
      atsScore: json['atsScore'] ?? 0,
      matchScore: json['matchScore'] ?? 0,
      readabilityScore: json['readabilityScore'] ?? 0,
      readabilityStatus: json['readabilityStatus'] ?? 'Average',
      readabilityFeedback: json['readabilityFeedback'] ?? '',
      matchedKeywords: List<String>.from(json['matchedKeywords'] ?? []),
      missingKeywords: List<String>.from(json['missingKeywords'] ?? []),
      formatIssues: (json['formatIssues'] as List?)
              ?.map((x) => FormatIssue.fromJson(x))
              .toList() ??
          [],
      bulletSuggestions: (json['bulletSuggestions'] as List?)
              ?.map((x) => BulletSuggestion.fromJson(x))
              .toList() ??
          [],
      feedback: feedbackMap,
      actionPlan: (json['actionPlan'] as List?)
              ?.map((x) => ActionPlanItem.fromJson(x))
              .toList() ??
          [],
      suggestedJobs: (json['suggestedJobs'] as List?)
              ?.map((x) => JobSuggestion.fromJson(x))
              .toList() ??
          [],
    );
  }
}

class BulletOptimizationResult {
  final String original;
  final String revised;
  final Map<String, String> breakdown;
  final List<String> tips;

  BulletOptimizationResult({
    required this.original,
    required this.revised,
    required this.breakdown,
    required this.tips,
  });

  factory BulletOptimizationResult.fromJson(Map<String, dynamic> json) {
    final breakdownJson = json['breakdown'] as Map<String, dynamic>? ?? {};
    final breakdownMap = breakdownJson.map((k, v) => MapEntry(k, v.toString()));
    return BulletOptimizationResult(
      original: json['original'] ?? '',
      revised: json['revised'] ?? '',
      breakdown: breakdownMap,
      tips: List<String>.from(json['tips'] ?? []),
    );
  }
}

// Global lists for local parser
const List<String> ACTION_VERBS = [
  'led', 'developed', 'designed', 'managed', 'built', 'optimized', 'created', 'analyzed',
  'implemented', 'increased', 'reduced', 'engineered', 'spearheaded', 'executed', 'formulated',
  'maximized', 'minimized', 'orchestrated', 'authored', 'overhauled', 'boosted', 'expanded',
  'accelerated', 'improved', 'delivered', 'supervised', 'coordinated', 'architected', 'facilitated'
];

const List<String> COMMON_KEYWORDS = [
  'react', 'angular', 'vue', 'javascript', 'typescript', 'python', 'java', 'c++', 'c#', 'ruby',
  'golang', 'rust', 'php', 'html', 'css', 'sass', 'tailwind', 'bootstrap', 'node.js', 'express',
  'nest.js', 'django', 'flask', 'spring boot', 'aws', 'azure', 'gcp', 'docker', 'kubernetes',
  'ci/cd', 'git', 'github', 'sql', 'postgresql', 'mysql', 'mongodb', 'redis', 'graphql',
  'rest api', 'microservices', 'agile', 'scrum', 'project management', 'product management',
  'machine learning', 'data analysis', 'seo', 'marketing', 'sales', 'customer support',
  'ux/ui', 'figma', 'jira', 'confluence', 'team leadership', 'problem solving', 'communication'
];

/// Local heuristic text-based parser fallback
AnalysisResult localAnalyzeText(String resumeText, String jdText) {
  final normalizedResume = resumeText.toLowerCase();
  final normalizedJd = jdText.toLowerCase();

  // Find resume sections
  final hasSummary = RegExp(r'summary|profile|about me|professional statement', caseSensitive: false).hasMatch(resumeText);
  final hasExperience = RegExp(r'experience|work history|employment|career history', caseSensitive: false).hasMatch(resumeText);
  final hasSkills = RegExp(r'skills|technical skills|technologies|expertise', caseSensitive: false).hasMatch(resumeText);
  final hasEducation = RegExp(r'education|academic', caseSensitive: false).hasMatch(resumeText);
  final hasProjects = RegExp(r'projects|portfolio|personal projects', caseSensitive: false).hasMatch(resumeText);

  // Find action verbs in resume
  final foundVerbs = ACTION_VERBS.where((verb) {
    return RegExp('\\b$verb(d|ed)?\\b', caseSensitive: false).hasMatch(normalizedResume);
  }).toList();

  // Check for numbers, percentages, currency, ratios (STAR metrics)
  final metricRegex = RegExp(r'\b\d+%?\b|\$\d+([kKmMbB]|\s?million|\s?billion)?\b|\b\d+x\b');
  final metricsMatched = metricRegex.allMatches(resumeText).map((m) => m.group(0)!).toList();
  final uniqueMetrics = metricsMatched.toSet().toList();

  // Extract keywords from Job Description
  List<String> targetKeywords = List.from(COMMON_KEYWORDS);
  if (jdText.isNotEmpty) {
    final jdKeywords = COMMON_KEYWORDS.where((kw) {
      final escaped = RegExp.escape(kw);
      return RegExp('\\b$escaped\\b', caseSensitive: false).hasMatch(normalizedJd);
    }).toList();
    if (jdKeywords.length > 3) {
      targetKeywords = jdKeywords;
    }
  }

  // Cross-reference keywords with resume
  final matchedKeywords = <String>[];
  final missingKeywords = <String>[];

  for (final kw in targetKeywords) {
    final escaped = RegExp.escape(kw);
    if (RegExp('\\b$escaped\\b', caseSensitive: false).hasMatch(normalizedResume)) {
      matchedKeywords.add(kw);
    } else {
      missingKeywords.add(kw);
    }
  }

  // Readability metrics
  final sentences = resumeText.split(RegExp(r'[.!?]+')).where((s) => s.trim().isNotEmpty).toList();
  final words = resumeText.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).toList();
  final avgSentenceLength = sentences.isNotEmpty ? (words.length / sentences.length) : 0.0;

  int readabilityScore = 80;
  String readabilityStatus = 'Good';
  String readabilityFeedback = 'Your sentence length is optimal for scanner readability.';

  if (avgSentenceLength > 26) {
    readabilityScore = 45;
    readabilityStatus = 'Needs Work';
    readabilityFeedback = 'Your sentences average ${avgSentenceLength.round()} words. Professional resumes should aim for 15-20 words per sentence to maintain clarity and energy.';
  } else if (avgSentenceLength > 20) {
    readabilityScore = 68;
    readabilityStatus = 'Average';
    readabilityFeedback = 'Some sentences are slightly dense. Try splitting compound sentences to improve scanning.';
  }

  // Formatting Score
  int formatScore = 90;
  final formatIssues = [
    FormatIssue(name: 'Standard Resume Sections Included', status: 'pass', detail: 'All major sections detected.'),
    FormatIssue(name: 'Contact Information Presence', status: 'pass', detail: 'Email/Phone structures found.'),
    FormatIssue(name: 'Quantifiable Results & Metrics', status: 'pass', detail: '${uniqueMetrics.length} impact metrics detected.'),
    FormatIssue(name: 'Active Voice & Strong Verbs', status: 'pass', detail: '${foundVerbs.length} action verbs found.'),
  ];

  final missingSections = <String>[];
  if (!hasSummary) missingSections.add('summary');
  if (!hasExperience) missingSections.add('experience');
  if (!hasSkills) missingSections.add('skills');
  if (!hasEducation) missingSections.add('education');
  if (!hasProjects) missingSections.add('projects');

  if (missingSections.isNotEmpty) {
    formatScore -= (missingSections.length * 10);
    formatIssues[0] = FormatIssue(
      name: 'Standard Resume Sections Included',
      status: 'warning',
      detail: 'Missing sections: ${missingSections.map((s) => s.toUpperCase()).join(', ')}.',
    );
  }

  final emailRegex = RegExp(r'[\w.-]+@[\w.-]+\.\w+');
  final phoneRegex = RegExp(r'\b\d{3}[-.\s]?\d{3}[-.\s]?\d{4}\b|\+\d{1,2}\s?\d{3,14}');
  final hasEmail = emailRegex.hasMatch(resumeText);
  final hasPhone = phoneRegex.hasMatch(resumeText);

  if (!hasEmail || !hasPhone) {
    formatScore -= 15;
    String missingInfo = '';
    if (!hasEmail) missingInfo += 'Email Address';
    if (!hasEmail && !hasPhone) missingInfo += ' and ';
    if (!hasPhone) missingInfo += 'Phone Number';
    formatIssues[1] = FormatIssue(
      name: 'Contact Information Presence',
      status: 'fail',
      detail: 'Missing $missingInfo.',
    );
  }

  if (uniqueMetrics.length < 3) {
    formatScore -= 15;
    formatIssues[2] = FormatIssue(
      name: 'Quantifiable Results & Metrics',
      status: 'warning',
      detail: 'Found only ${uniqueMetrics.length} metrics. Resume should contain at least 4-5 quantifiable business achievements (e.g. %, \$, 5x).',
    );
  }

  if (foundVerbs.length < 5) {
    formatScore -= 10;
    formatIssues[3] = FormatIssue(
      name: 'Active Voice & Strong Verbs',
      status: 'warning',
      detail: 'Found only ${foundVerbs.length} strong action verbs. Use active verbs like \'Led\', \'Optimized\', or \'Spearheaded\' to start bullets.',
    );
  }

  // Keyword Score
  final keywordRatio = targetKeywords.isNotEmpty ? (matchedKeywords.length / targetKeywords.length) : 0.0;
  final keywordScore = min(100, (keywordRatio * 100).round());

  // ATS overall Score
  final overallAtsScore = ((formatScore * 0.4) + (readabilityScore * 0.2) + (keywordScore * 0.4)).round();

  // Generate mock before & after rewrites based on text
  final rawBullets = resumeText
      .split(RegExp(r'[-•*]'))
      .map((b) => b.trim())
      .where((b) => b.length > 20 && b.length < 150)
      .take(3)
      .toList();

  final defaultRewrites = [
    BulletSuggestion(
      original: rawBullets.isNotEmpty ? rawBullets[0] : "Responsible for maintaining code quality and writing new features.",
      revised: "Engineered and shipped 12+ scalable features utilizing React and Node, resulting in a 14% improvement in application responsiveness and codebase stability.",
      impact: "Replaces passive 'responsible for' with a strong action verb, includes technical keywords, and adds quantifiable impact metrics (12+ features, 14% improvement).",
    ),
    BulletSuggestion(
      original: rawBullets.length > 1 ? rawBullets[1] : "Helped build a new dashboard page for client tracking metrics.",
      revised: "Spearheaded the development of a real-time client analytics dashboard, reducing reporting latency by 35% and increasing user engagement across 200+ clients.",
      impact: "Highlights leadership ('Spearheaded'), specifies the dashboard type, and incorporates direct, measurable improvements in reporting time and client base.",
    ),
    BulletSuggestion(
      original: rawBullets.length > 2 ? rawBullets[2] : "Worked with cross-functional teams to deploy software updates weekly.",
      revised: "Collaborated with cross-functional teams to orchestrate weekly deployments, reducing deployment downtime by 40% using automated CI/CD pipelines.",
      impact: "Replaces passive 'worked with' with structured collaboration, names a key practice ('CI/CD'), and shows measurable reduction in downtime.",
    ),
  ];

  // Feedback recommendations
  final feedback = {
    'profile': FeedbackDetail(
      status: hasSummary ? 'good' : 'warning',
      title: 'Professional Summary',
      notes: hasSummary
          ? 'Your summary is present, which is excellent. Ensure it highlights your core value proposition and contains 2-3 target keywords from your desired job role.'
          : 'Missing a Professional Summary. Add a 3-4 sentence paragraph at the top showing your core expertise, years of experience, and primary accomplishments.',
    ),
    'experience': FeedbackDetail(
      status: uniqueMetrics.length > 2 && foundVerbs.length > 4 ? 'good' : 'warning',
      title: 'Work Experience',
      notes: 'Detected ${foundVerbs.length} action verbs and ${uniqueMetrics.length} metrics. ${uniqueMetrics.length < 3 ? "Many of your career bullet points focus on tasks rather than results. Rewrite bullets using the STAR method: Situation, Task, Action, Result. Highlight the result!" : "Great work experience structure. Make sure every single role has at least two numbers quantifying your success."}',
    ),
    'skills': FeedbackDetail(
      status: matchedKeywords.length > 4 ? 'good' : 'warning',
      title: 'Skills Alignment',
      notes: 'Matched ${matchedKeywords.length} keywords. ${missingKeywords.length > 3 ? "Missing some crucial skills like: ${missingKeywords.take(4).join(', ')}. Create a dedicated 'Skills' section grouped by Technical (languages, tools) and Core Competencies." : "Excellent skills alignment. Your profile matches most core requirements in the job description."}',
    ),
    'education': FeedbackDetail(
      status: hasEducation ? 'good' : 'fail',
      title: 'Education & Certifications',
      notes: hasEducation
          ? 'Education section is properly defined. Keep it concise, including major, school, year, and any notable certifications.'
          : 'Could not reliably detect your Education section. Ensure you list your academic degrees and certifications under a clear header.',
    ),
  };

  // Timeline action plan
  final actionPlan = [
    ActionPlanItem(
      step: '1',
      title: 'Inject Missing Keywords',
      text: 'Add critical skills such as ${missingKeywords.take(3).join(', ').isNotEmpty ? missingKeywords.take(3).join(', ') : 'industry-specific keywords'} naturally into your summary and skills list.',
    ),
    ActionPlanItem(
      step: '2',
      title: 'Quantify Achievements',
      text: 'Ensure at least 50% of your work experience bullets contain measurable metrics (%, \$, time saved, revenue generated).',
    ),
    ActionPlanItem(
      step: '3',
      title: 'Strengthen Action Verbs',
      text: 'Scan your bullet points. Replace passive phrases like "worked on", "helped", or "responsible for" with words like "Executed", "Developed", or "Pioneered".',
    ),
    ActionPlanItem(
      step: '4',
      title: 'Optimize Readability',
      text: 'Break down any paragraphs or bullet points that exceed 2.5 lines of text to make it easy for recruiters to scan in 6 seconds.',
    ),
  ];

  // Suggested jobs
  final suggestedJobs = <JobSuggestion>[];
  if (RegExp(r'react|javascript|typescript|frontend|html|css|web', caseSensitive: false).hasMatch(normalizedResume)) {
    suggestedJobs.add(JobSuggestion(
      title: "Frontend Engineer / Developer",
      matchReason: "Based on JavaScript, React, or CSS keywords found in your resume.",
      confidence: "High",
      suitableSkills: ["React", "JavaScript", "CSS/HTML", "TypeScript"].where((s) => normalizedResume.contains(s.toLowerCase())).toList(),
      skillsToAcquire: ["TypeScript", "Next.js", "Redux Toolkit", "Sass"],
    ));
  }
  if (RegExp(r'python|java|c\+\+|c#|backend|node|sql|database|gcp|aws', caseSensitive: false).hasMatch(normalizedResume)) {
    suggestedJobs.add(JobSuggestion(
      title: "Software Engineer / Backend Developer",
      matchReason: "Strong correlation with backend languages, cloud platforms, or database frameworks.",
      confidence: "High",
      suitableSkills: ["Python", "Java", "SQL", "AWS", "Node.js", "C++"].where((s) => normalizedResume.contains(s.toLowerCase())).toList(),
      skillsToAcquire: ["Docker", "Kubernetes", "Redis", "System Design"],
    ));
  }
  if (RegExp(r'product|project|manager|agile|scrum|kanban|sprint', caseSensitive: false).hasMatch(normalizedResume)) {
    suggestedJobs.add(JobSuggestion(
      title: "Technical Project / Product Manager",
      matchReason: "Management terms, planning methodologies, and cross-functional team concepts detected.",
      confidence: "High",
      suitableSkills: ["Agile", "Scrum", "Project Management", "Product Management"].where((s) => normalizedResume.contains(s.toLowerCase())).toList(),
      skillsToAcquire: ["Product Strategy", "User Research", "SQL", "Mixpanel"],
    ));
  }
  if (RegExp(r'data|analyst|analytics|excel|tableau|power bi|pandas|numpy', caseSensitive: false).hasMatch(normalizedResume)) {
    suggestedJobs.add(JobSuggestion(
      title: "Data Analyst / BI Specialist",
      matchReason: "Presence of analytical frameworks, data structures, and dashboard tools.",
      confidence: "High",
      suitableSkills: ["SQL", "Data Analysis", "Excel", "Python"].where((s) => normalizedResume.contains(s.toLowerCase())).toList(),
      skillsToAcquire: ["Python", "Pandas", "Tableau", "SQL Window Functions"],
    ));
  }

  if (suggestedJobs.isEmpty) {
    suggestedJobs.add(JobSuggestion(
      title: "Associate Systems Analyst",
      matchReason: "General technical capabilities and professional background matches.",
      confidence: "Medium",
      suitableSkills: ["Communication", "Problem Solving", "Technical Support"],
      skillsToAcquire: ["Database Querying", "Basic Scripting", "Cloud Architecture"],
    ));
    suggestedJobs.add(JobSuggestion(
      title: "Junior Consultant",
      matchReason: "Adaptable skills and educational qualifications align with professional client-facing roles.",
      confidence: "Medium",
      suitableSkills: ["Collaboration", "Documentation", "Research"],
      skillsToAcquire: ["Strategic Analysis", "Data Presentation", "Project Coordination"],
    ));
  }

  return AnalysisResult(
    atsScore: overallAtsScore,
    matchScore: jdText.isNotEmpty ? keywordScore : 0,
    readabilityScore: readabilityScore,
    readabilityStatus: readabilityStatus,
    readabilityFeedback: readabilityFeedback,
    matchedKeywords: matchedKeywords.take(15).toList(),
    missingKeywords: missingKeywords.take(15).toList(),
    formatIssues: formatIssues,
    bulletSuggestions: defaultRewrites,
    feedback: feedback,
    actionPlan: actionPlan,
    suggestedJobs: suggestedJobs,
  );
}

/// Clean and parse json helper
Map<String, dynamic> cleanAndParseJSON(String rawText) {
  try {
    return json.decode(rawText) as Map<String, dynamic>;
  } catch (e) {
    var cleaned = rawText.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'^```(json)?'), '');
      if (cleaned.endsWith('```')) {
        cleaned = cleaned.substring(0, cleaned.length - 3).trim();
      } else {
        cleaned = cleaned.trim();
      }
    }
    try {
      return json.decode(cleaned) as Map<String, dynamic>;
    } catch (innerErr) {
      throw Exception('Invalid JSON format returned from Gemini: ${innerErr.toString()}');
    }
  }
}

/// Core Analyzer Service API Call
Future<AnalysisResult> analyzeResume(String resumeText, String jobDescription, String apiKey) async {
  if (apiKey.isEmpty) {
    // Return local analyzed data if no api key after simulated delay
    await Future.delayed(const Duration(milliseconds: 1500));
    return localAnalyzeText(resumeText, jobDescription);
  }

  final endpoint = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey');

  final prompt = """
You are an expert ATS (Applicant Tracking System) optimizer and professional resume consultant.
Analyze the following resume text against the provided job description (if any).
Provide a detailed, critical assessment of the resume, returned STRICTLY as a valid JSON object. Do not wrap it in formatting text other than JSON.

RESUME TEXT:
\"\"\"
$resumeText
\"\"\"

JOB DESCRIPTION (Optional, match against this if provided):
\"\"\"
$jobDescription
\"\"\"

You MUST return a JSON object matching this exact TypeScript interface:
interface AnalysisResult {
  atsScore: number; // 0 to 100 representing general ATS compatibility
  matchScore: number; // 0 to 100 match rating against job description. 0 if job description is empty.
  readabilityScore: number; // 0 to 100 reading ease score
  readabilityStatus: 'Good' | 'Average' | 'Needs Work';
  readabilityFeedback: string; // explanation of readability and line-length assessment
  matchedKeywords: string[]; // keywords found in resume that align with job description (up to 15)
  missingKeywords: string[]; // keywords mentioned in job description but missing in resume (up to 15)
  formatIssues: Array<{
    name: string; // name of format test, e.g. "Contact Info Complete"
    status: 'pass' | 'warning' | 'fail';
    detail: string; // description of the issue or success
  }>;
  bulletSuggestions: Array<{
    original: string; // a weak bullet point found in their resume
    revised: string; // high impact STAR method rewrite of that bullet
    impact: string; // explanation of why the change helps
  }>; // provide 3 helpful bullet point rewrites
  feedback: {
    profile: { status: 'good' | 'warning' | 'fail'; title: string; notes: string };
    experience: { status: 'good' | 'warning' | 'fail'; title: string; notes: string };
    skills: { status: 'good' | 'warning' | 'fail'; title: string; notes: string };
    education: { status: 'good' | 'warning' | 'fail'; title: string; notes: string };
  };
  actionPlan: Array<{
    step: string; // e.g. "1"
    title: string;
    text: string;
  }>; // 3 to 5 clear action items in order of priority
  suggestedJobs: Array<{
    title: string; // suggested job title suitable for the candidate
    matchReason: string; // why this job is a good fit based on their resume
    confidence: 'High' | 'Medium' | 'Low'; // match confidence level
    suitableSkills: string[]; // key skills from the resume that make them a fit for this role
    skillsToAcquire: string[]; // recommended skills or tools they should learn to excel in this role
  }>; // provide 3 to 4 tailored job suggestions based on the candidate's skills and experience
}

Response rules:
1. Ensure the JSON is 100% valid and contains no syntax errors.
2. The feedback must be highly constructive and specific to the actual text of the resume.
3. In bulletSuggestions, extract actual weak bullets from the resume and write high-impact STAR rewrites.
""";

  try {
    final response = await http.post(
      endpoint,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      Map? errorData;
      try {
        errorData = json.decode(response.body);
      } catch (_) {}
      throw Exception(errorData?['error']?['message'] ?? 'HTTP error! Status: ${response.statusCode}');
    }

    final data = json.decode(response.body);
    final generatedText = data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;

    if (generatedText == null) {
      throw Exception("No response content generated by Gemini.");
    }

    final parsedMap = cleanAndParseJSON(generatedText);
    return AnalysisResult.fromJson(parsedMap);
  } catch (err) {
    print('Gemini API Error: $err');
    rethrow;
  }
}

/// Optimizes a single bullet point using the STAR method
Future<BulletOptimizationResult> optimizeBulletPoint(
    String bulletText, String targetSkills, String jobTitle, String apiKey) async {
  if (apiKey.isEmpty) {
    // Local mock bullet optimizer
    await Future.delayed(const Duration(milliseconds: 1000));
    final verbs = ['Spearheaded', 'Orchestrated', 'Engineered', 'Optimized', 'Delivered'];
    final randomVerb = verbs[Random().nextInt(verbs.length)];

    final targetDetail = targetSkills.isNotEmpty ? ' leveraging $targetSkills' : '';
    final titleDetail = jobTitle.isNotEmpty ? ' as a $jobTitle' : '';

    final mockResponse = {
      'original': bulletText,
      'revised': '$randomVerb the delivery of high-impact technical initiatives$titleDetail, integrating best-in-class methodologies$targetDetail to enhance system efficiency by 28% and accelerate release cycles by 15 days.',
      'breakdown': {
        'situation': "Operating in a fast-paced environment requiring streamlined product deployments.",
        'task': "Charged with resolving application bottlenecks and delivering key features.",
        'action': "Designed and implemented new processes${targetSkills.isNotEmpty ? ' focusing on $targetSkills' : ''}.",
        'result': "Successfully drove an efficiency gain of 28% and cut deployment cycles by 15 days."
      },
      'tips': [
        "Replaced passive voice with the strong action verb '$randomVerb'.",
        "Quantified business results (28% efficiency boost, 15 days saved) to showcase value.",
        "Incorporated target technical skills into the action component."
      ]
    };
    return BulletOptimizationResult.fromJson(mockResponse);
  }

  final endpoint = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey');

  final prompt = """
You are a professional resume writer and career coach.
Your task is to take a weak resume bullet point and rewrite it into a powerful, high-impact statement using the STAR method (Situation, Task, Action, Result).
Also provide a breakdown of the STAR components in the rewrite, and 3 specific tips.

INPUT DETAILS:
- Bullet Point: "$bulletText"
- Target Skills/Keywords to include (if any): "$targetSkills"
- Target Job Title (if any): "$jobTitle"

Return STRICTLY a valid JSON object. Do not include markdown code block notation other than JSON.
The JSON object must match this TypeScript interface:
interface BulletOptimizationResult {
  original: string;
  revised: string; // The high-impact STAR rewrite
  breakdown: {
    situation: string; // The situation context implied or structured
    task: string; // The challenge or task
    action: string; // What the candidate did, incorporating target skills
    result: string; // The quantifiable result or outcome
  };
  tips: string[]; // 3 points explaining why this rewrite is effective
}
""";

  try {
    final response = await http.post(
      endpoint,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      Map? errorData;
      try {
        errorData = json.decode(response.body);
      } catch (_) {}
      throw Exception(errorData?['error']?['message'] ?? 'HTTP error! Status: ${response.statusCode}');
    }

    final data = json.decode(response.body);
    final generatedText = data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;

    if (generatedText == null) {
      throw Exception("No response content generated by Gemini.");
    }

    final parsedMap = cleanAndParseJSON(generatedText);
    return BulletOptimizationResult.fromJson(parsedMap);
  } catch (err) {
    print('Gemini API Error: $err');
    rethrow;
  }
}

/// Career Pathfinder API Service Call
Future<List<JobSuggestion>> suggestJobsForResume(String resumeText, String apiKey) async {
  if (apiKey.isEmpty) {
    await Future.delayed(const Duration(milliseconds: 1500));
    final result = localAnalyzeText(resumeText, '');
    return result.suggestedJobs;
  }

  final endpoint = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey');

  final prompt = """
You are an expert career advisor and technical recruiter.
Analyze the following resume text and suggest 3 to 5 matching job titles / career paths suitable for the candidate.

RESUME TEXT:
\"\"\"
$resumeText
\"\"\"

You MUST return a JSON object matching this exact TypeScript interface:
interface JobSuggestions {
  suggestedJobs: Array<{
    title: string; // e.g. "Senior Frontend Developer"
    matchReason: string; // detailed explanation of why they fit based on their resume
    confidence: 'High' | 'Medium' | 'Low';
    suitableSkills: string[]; // key skills from their resume that support this suggestion
    skillsToAcquire: string[]; // recommended skills or tools they should learn to excel in this role
  }>;
}

Response rules:
1. Ensure the JSON is 100% valid and contains no syntax errors.
2. Provide specific, tailored feedback based on their actual background.
""";

  try {
    final response = await http.post(
      endpoint,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      Map? errorData;
      try {
        errorData = json.decode(response.body);
      } catch (_) {}
      throw Exception(errorData?['error']?['message'] ?? 'HTTP error! Status: ${response.statusCode}');
    }

    final data = json.decode(response.body);
    final generatedText = data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;

    if (generatedText == null) {
      throw Exception("No response content generated by Gemini.");
    }

    final parsedMap = cleanAndParseJSON(generatedText);
    final suggestions = parsedMap['suggestedJobs'] as List?;
    if (suggestions == null) return [];
    return suggestions.map((x) => JobSuggestion.fromJson(x)).toList();
  } catch (err) {
    print('Gemini API Error: $err');
    rethrow;
  }
}
