import React from 'react';
import {
  FileText, Sparkles, Cpu, ArrowRight, Briefcase,
  TrendingUp, Search, Zap, Shield, Target, BarChart3,
  CheckCircle2, Star, Users, Award, FilePlus,
} from 'lucide-react';
import { SAMPLES } from '../utils/sampleData';

function Home({ onSelectSample, setActiveTab }) {

  const features = [
    {
      icon: <Target style={{ width: '1.125rem', height: '1.125rem' }} />,
      title: 'ATS Match Algorithm',
      desc: 'Simulates real applicant tracking system parsers — section layout checks, keyword heuristics, formatting audits.',
    },
    {
      icon: <Search style={{ width: '1.125rem', height: '1.125rem' }} />,
      title: 'Semantic Keyword Extractor',
      desc: 'Identifies core technologies and soft skills from job postings and scores your resume\'s keyword relevance.',
    },
    {
      icon: <Sparkles style={{ width: '1.125rem', height: '1.125rem' }} />,
      title: 'STAR Method Optimizer',
      desc: 'Rebuilds bullet points to emphasise Situations, Tasks, Actions, and measurable Results.',
    },
    {
      icon: <Briefcase style={{ width: '1.125rem', height: '1.125rem' }} />,
      title: 'AI Career Pathfinder',
      desc: 'Gemini AI analyses your skills and suggests matching job titles with tailored growth roadmaps.',
    },
    {
      icon: <BarChart3 style={{ width: '1.125rem', height: '1.125rem' }} />,
      title: 'Score Gauges',
      desc: 'Real-time ATS, Keyword Match, Readability, and Formatting scores displayed as interactive gauges.',
    },
    {
      icon: <Shield style={{ width: '1.125rem', height: '1.125rem' }} />,
      title: 'Privacy First',
      desc: 'Resume text is parsed entirely in your browser. No data is stored or transmitted without your consent.',
    },
  ];

  const stats = [
    { label: 'Resumes Analysed', value: '50K+', icon: <FileText style={{ width: '1rem', height: '1rem' }} /> },
    { label: 'ATS Rules Checked', value: '120+', icon: <CheckCircle2 style={{ width: '1rem', height: '1rem' }} /> },
    { label: 'Interview Rate Lift', value: '3.2×', icon: <TrendingUp style={{ width: '1rem', height: '1rem' }} /> },
    { label: 'Job Matches/User', value: '12', icon: <Star style={{ width: '1rem', height: '1rem' }} /> },
  ];

  const steps = [
    {
      icon: <FileText style={{ width: '1.125rem', height: '1.125rem' }} />,
      title: 'Upload Your Resume',
      desc: 'Paste raw text or drop a PDF/TXT file. Our parser extracts all key content automatically.',
      num: '01',
    },
    {
      icon: <Search style={{ width: '1.125rem', height: '1.125rem' }} />,
      title: 'Add Job Description',
      desc: 'Provide the target role\'s job description to run keyword match and skills-gap analysis.',
      num: '02',
    },
    {
      icon: <Cpu style={{ width: '1.125rem', height: '1.125rem' }} />,
      title: 'Get AI-Powered Report',
      desc: 'Receive an instant ATS score, keyword comparison, formatting audit, and bullet rewrites.',
      num: '03',
    },
  ];

  const samples = [
    {
      key: 'softwareEngineer',
      theme: 'tech-theme',
      label: 'Technology',
      title: 'Software Developer',
      desc: 'Decent technical background but missing Cloud architectures, containerization details, and STAR metrics.',
      icon: <Briefcase style={{ width: '1rem', height: '1rem' }} />,
      score: 62,
    },
    {
      key: 'productManager',
      theme: 'product-theme',
      label: 'Product',
      title: 'Product Manager',
      desc: 'Lists day-to-day tasks but fails to show analytical impact, business growth, or product software metrics.',
      icon: <TrendingUp style={{ width: '1rem', height: '1rem' }} />,
      score: 55,
    },
    {
      key: 'dataAnalyst',
      theme: 'data-theme',
      label: 'Analytics',
      title: 'Data Analyst',
      desc: 'Clean-up work and general spreadsheet reporting, but lacks senior BI storytelling or cloud data stack.',
      icon: <BarChart3 style={{ width: '1rem', height: '1rem' }} />,
      score: 48,
    },
  ];

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '2.5rem', animation: 'fadeInUp 0.4s ease' }}>

      {/* ── HERO ── */}
      <section className="hero-section">
        <div className="hero-content">
          <div className="hero-pill">
            <Sparkles style={{ width: '0.75rem', height: '0.75rem' }} className="pulsing-icon" />
            Powered by Gemini AI
          </div>
          <h1 className="hero-title">
            Supercharge Your Resume.<br />
            <span className="text-gradient-green">Beat the ATS.</span>
          </h1>
          <p className="hero-description">
            Upload your resume and match it against any job description. Get tailored keywords,
            ATS scores, readability reviews, and interactive bullet-point optimisations in seconds.
          </p>
          <div className="btn-group">
            <button className="btn btn-primary" onClick={() => setActiveTab('analyzer')}>
              Start Analyzing
              <ArrowRight style={{ width: '1rem', height: '1rem' }} />
            </button>
            <button
              className="btn btn-ghost"
              style={{
                color: '#fff', borderColor: 'rgba(172,214,139,0.5)',
                background: 'rgba(172,214,139,0.12)',
              }}
              onClick={() => setActiveTab('createcv')}
            >
              <FilePlus style={{ width: '0.9rem', height: '0.9rem' }} />
              Create My CV
            </button>
            <button className="btn btn-ghost" style={{ color: 'rgba(255,255,255,0.6)', borderColor: 'rgba(255,255,255,0.12)' }} onClick={() => setActiveTab('jobsuggester')}>
              Career Pathfinder
            </button>
          </div>
        </div>

        {/* Visual Card */}
        <div className="hero-visual">
          <div className="hero-visual-card">
            <div className="hero-visual-score">
              <div className="score-ring">
                <div className="score-ring-inner">78%</div>
              </div>
              <div>
                <div className="score-meta-label">ATS Score</div>
                <div className="score-meta-val">Good Match</div>
              </div>
            </div>
            <div className="hero-visual-bar-row">
              {[
                { label: 'Keywords', pct: '82%' },
                { label: 'Formatting', pct: '90%' },
                { label: 'Readability', pct: '74%' },
              ].map(b => (
                <div key={b.label}>
                  <div className="hv-bar-label">
                    <span>{b.label}</span><span>{b.pct}</span>
                  </div>
                  <div className="hv-bar-track">
                    <div className="hv-bar-fill" style={{ width: b.pct }} />
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </section>

      {/* ── STATS ── */}
      <div className="stats-row">
        {stats.map((s, i) => (
          <div key={i} className="stat-card">
            <div className="stat-icon-wrap">{s.icon}</div>
            <div className="stat-label">{s.label}</div>
            <div className="stat-value">{s.value}</div>
            <div className="stat-change">↑ Growing</div>
          </div>
        ))}
      </div>

      {/* ── HOW IT WORKS ── */}
      <section>
        <div className="section-header">
          <div>
            <div className="section-eyebrow">Process</div>
            <h2 className="section-title">How It Works</h2>
          </div>
        </div>
        <div className="steps-row">
          {steps.map((s, i) => (
            <div key={i} className="step-card">
              <div className="step-number">{s.num}</div>
              <div className="step-icon-wrap">{s.icon}</div>
              <h3 className="step-title">{s.title}</h3>
              <p className="step-desc">{s.desc}</p>
            </div>
          ))}
        </div>
      </section>

      {/* ── SAMPLE RESUMES ── */}
      <section>
        <div className="sample-header-row">
          <div>
            <div className="section-eyebrow">Quick Start</div>
            <h2 className="section-title-left">Try Sample Resumes</h2>
            <p className="section-desc" style={{ marginTop: '0.25rem' }}>
              Click any sample to load a pre-built resume and see the analyzer in action instantly.
            </p>
          </div>
          <Zap style={{ width: '1.375rem', height: '1.375rem', color: '#f59e0b', flexShrink: 0 }} />
        </div>

        <div className="grid-3col">
          {samples.map((s) => (
            <div
              key={s.key}
              className={`card sample-card ${s.theme}`}
              onClick={() => onSelectSample(SAMPLES[s.key])}
              style={{ cursor: 'pointer' }}
            >
              <div className="card-icon-wrapper">{s.icon}</div>
              <div style={{ flex: 1, display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <span className="sample-subtitle">{s.label}</span>
                <h3 className="card-title">{s.title}</h3>
                <p className="card-desc" style={{ flex: 1 }}>{s.desc}</p>
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginTop: '0.875rem' }}>
                  <div className="card-link">
                    <span>Load Sample</span>
                    <ArrowRight style={{ width: '0.875rem', height: '0.875rem' }} />
                  </div>
                  <span style={{
                    fontSize: '0.6875rem', fontWeight: 800, padding: '0.2rem 0.5rem',
                    borderRadius: '0.375rem', background: 'rgba(0,0,0,0.06)',
                    color: 'var(--text-m)',
                  }}>ATS: {s.score}%</span>
                </div>
              </div>
              <div className="card-accent" />
            </div>
          ))}
        </div>
      </section>

      {/* ── FEATURES ── */}
      <section>
        <div className="section-header">
          <div>
            <div className="section-eyebrow">Capabilities</div>
            <h2 className="section-title">Engineered for Success</h2>
          </div>
        </div>
        <div className="feature-row">
          {features.map((f, i) => (
            <div key={i} className="feature-card">
              <div className="feature-icon">{f.icon}</div>
              <div>
                <h4 className="feature-title">{f.title}</h4>
                <p className="feature-desc">{f.desc}</p>
              </div>
            </div>
          ))}
        </div>
      </section>

      {/* ── CTA STRIP ── */}
      <section className="cta-strip">
        <h2 className="cta-title">Ready to land your next role?</h2>
        <p className="cta-desc">
          Paste your resume and a job description — get a full AI-powered analysis in under 30 seconds.
        </p>
        <div className="btn-group" style={{ justifyContent: 'center' }}>
          <button className="btn btn-primary" onClick={() => setActiveTab('analyzer')}>
            Analyse My Resume
            <ArrowRight style={{ width: '1rem', height: '1rem' }} />
          </button>
          <button className="btn btn-secondary" onClick={() => setActiveTab('star')} style={{ background: 'rgba(255,255,255,0.07)', color: 'rgba(255,255,255,0.75)', borderColor: 'rgba(255,255,255,0.15)' }}>
            STAR Optimizer
          </button>
        </div>
      </section>

    </div>
  );
}

export default Home;
