import React, { useState } from 'react';
import { 
  CheckCircle, 
  AlertTriangle, 
  XCircle, 
  BookOpen, 
  Tags, 
  Briefcase, 
  ListTodo, 
  Info,
  Compass,
  ArrowRight
} from 'lucide-react';

function AnalysisReport({ report, hasJd }) {
  const [activeSubTab, setActiveSubTab] = useState('overview');
  const [copiedIndex, setCopiedIndex] = useState(null);

  const getScoreStroke = (score) => {
    if (score >= 80) return '#10b981'; // Emerald 500
    if (score >= 60) return '#f59e0b'; // Amber 500
    return '#f43f5e'; // Rose 500
  };

  const copyToClipboard = (text, index) => {
    navigator.clipboard.writeText(text);
    setCopiedIndex(index);
    setTimeout(() => setCopiedIndex(null), 2000);
  };

  // Helper component to render a circular progress gauge
  const ScoreGauge = ({ score, label, maxScore = 100 }) => {
    const radius = 40;
    const circumference = 2 * Math.PI * radius;
    const strokeDashoffset = circumference - (score / maxScore) * circumference;

    return (
      <div className="gauge-card">
        <div className="gauge-svg-wrapper">
          <svg className="w-full h-full" viewBox="0 0 100 100">
            {/* Background Track */}
            <circle
              className="stroke-track"
              cx="50"
              cy="50"
              r={radius}
              strokeWidth="7"
              fill="transparent"
            />
            {/* Foreground Fill */}
            <circle
              className="gauge-progress"
              cx="50"
              cy="50"
              r={radius}
              strokeWidth="7"
              strokeDasharray={circumference}
              strokeDashoffset={strokeDashoffset}
              strokeLinecap="round"
              stroke={getScoreStroke(score)}
              fill="transparent"
              style={{ transform: 'rotate(-90deg)', transformOrigin: '50px 50px' }}
            />
          </svg>
          <div style={{position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center'}}>
            <span style={{color: getScoreStroke(score), fontWeight: '800', fontSize: '0.875rem', fontFamily: 'monospace'}}>{score}%</span>
          </div>
        </div>
        <span className="gauge-label">{label}</span>
      </div>
    );
  };

  return (
    <div className="flex-col-gap">
      {/* Top Banner Overview */}
      <section className="report-header">
        <div className="flex-col-gap" style={{gap: '0.25rem', flex: 1}}>
          <h2 className="tab-title" style={{fontSize: '1.25rem'}}>Resume Audit Insights</h2>
          <p className="tab-desc">
            Review your keyword gaps, readability checks, and active voice adjustments.
          </p>
        </div>
        <div className="score-gauges-container">
          <ScoreGauge score={report.atsScore} label="ATS Score" />
          {hasJd && <ScoreGauge score={report.matchScore} label="Job Match" />}
          <ScoreGauge score={report.readabilityScore} label="Readability" />
        </div>
      </section>

      {/* Sub Tab Navigation */}
      <nav className="subnav-tabs">
        <button 
          className={`subnav-button ${activeSubTab === 'overview' ? 'active' : ''}`}
          onClick={() => setActiveSubTab('overview')}
        >
          <ListTodo className="w-4 h-4" />
          <span>Priority Action Plan</span>
        </button>
        <button 
          className={`subnav-button ${activeSubTab === 'keywords' ? 'active' : ''}`}
          onClick={() => setActiveSubTab('keywords')}
        >
          <Tags className="w-4 h-4" />
          <span>Keywords Gap ({report.missingKeywords?.length || 0})</span>
        </button>
        <button 
          className={`subnav-button ${activeSubTab === 'formatting' ? 'active' : ''}`}
          onClick={() => setActiveSubTab('formatting')}
        >
          <BookOpen className="w-4 h-4" />
          <span>ATS Formatting Audits</span>
        </button>
        <button 
          className={`subnav-button ${activeSubTab === 'bullets' ? 'active' : ''}`}
          onClick={() => setActiveSubTab('bullets')}
        >
          <Briefcase className="w-4 h-4" />
          <span>Work Experience STAR Rewrites</span>
        </button>
        <button 
          className={`subnav-button ${activeSubTab === 'jobs' ? 'active' : ''}`}
          onClick={() => setActiveSubTab('jobs')}
        >
          <Compass className="w-4 h-4" />
          <span>Suggested Jobs ({report.suggestedJobs?.length || 0})</span>
        </button>
      </nav>

      {/* Main Report Display Window */}
      <div className="tab-panel">
        
        {/* Tab 1: Overview & Action Plan */}
        {activeSubTab === 'overview' && (
          <div className="flex-col-gap" style={{gap: '1rem'}}>
            <div>
              <h3 className="card-title" style={{fontSize: '1.125rem'}}>Immediate Improvement Action Plan</h3>
              <p className="card-desc">Follow these prioritized steps to optimize your resume score and response rates.</p>
            </div>

            <div className="timeline-container">
              {report.actionPlan && report.actionPlan.map((action, idx) => (
                <div key={idx} className="timeline-item">
                  <div className="timeline-badge">
                    {action.step || idx + 1}
                  </div>
                  <h4 className="timeline-title">{action.title}</h4>
                  <p className="timeline-desc">{action.text}</p>
                </div>
              ))}
            </div>

            {/* Readability Score Breakdown Block */}
            <div className="card feedback-card">
              <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '0.5rem'}}>
                <span className="form-label" style={{margin: 0}}>Readability Assessment: {report.readabilityStatus}</span>
                <span className="pill-badge" style={{margin: 0, padding: '0.125rem 0.5rem', fontFamily: 'monospace'}}>{report.readabilityScore} / 100</span>
              </div>
              <p className="card-desc">{report.readabilityFeedback}</p>
            </div>
          </div>
        )}

        {/* Tab 2: Keyword Check */}
        {activeSubTab === 'keywords' && (
          <div className="flex-col-gap" style={{gap: '1rem'}}>
            <div>
              <h3 className="card-title" style={{fontSize: '1.125rem'}}>Semantic Keyword Gap Matrix</h3>
              <p className="card-desc">Keywords are parsed by ATS systems to rank candidate experience. Match target keywords to pass filters.</p>
            </div>

            <div className="grid-2col">
              
              {/* Missing Keywords Card */}
              <div className="keyword-card missing">
                <div className="keyword-card-title-row">
                  <AlertTriangle className="w-5 h-5 shrink-0" />
                  <h4>Missing Keywords ({report.missingKeywords?.length || 0})</h4>
                </div>
                <p className="card-desc" style={{fontSize: '0.75rem', color: 'var(--text-muted)'}}>Crucial skills mentioned in the job description that were not found in your resume.</p>
                <div className="keyword-tag-container">
                  {report.missingKeywords && report.missingKeywords.length > 0 ? (
                    report.missingKeywords.map((kw, idx) => (
                      <span key={idx} className="keyword-tag missing">{kw}</span>
                    ))
                  ) : (
                    <p className="card-desc" style={{fontStyle: 'italic'}}>No missing keywords found. Excellent matching!</p>
                  )}
                </div>
              </div>

              {/* Matched Keywords Card */}
              <div className="keyword-card matched">
                <div className="keyword-card-title-row">
                  <CheckCircle className="w-5 h-5 shrink-0" />
                  <h4>Matched Keywords ({report.matchedKeywords?.length || 0})</h4>
                </div>
                <p className="card-desc" style={{fontSize: '0.75rem', color: 'var(--text-muted)'}}>Skills found in your resume that successfully match the job description.</p>
                <div className="keyword-tag-container">
                  {report.matchedKeywords && report.matchedKeywords.length > 0 ? (
                    report.matchedKeywords.map((kw, idx) => (
                      <span key={idx} className="keyword-tag matched">{kw}</span>
                    ))
                  ) : (
                    <p className="card-desc" style={{fontStyle: 'italic'}}>No matching keywords. Add skills matching the job specifications.</p>
                  )}
                </div>
              </div>

            </div>
          </div>
        )}

        {/* Tab 3: Formatting Check */}
        {activeSubTab === 'formatting' && (
          <div className="flex-col-gap" style={{gap: '1.5rem'}}>
            <div>
              <h3 className="card-title" style={{fontSize: '1.125rem'}}>ATS Layout & Header Integrity Audit</h3>
              <p className="card-desc">Structural requirements used by automated screening algorithms to scan your profile.</p>
            </div>

            <div className="flex-col-gap" style={{gap: '1rem'}}>
              {report.formatIssues && report.formatIssues.map((issue, idx) => (
                <div key={idx} className={`issue-card ${issue.status}`}>
                  <div className="issue-icon-wrapper">
                    {issue.status === 'pass' && <CheckCircle className="w-5 h-5 text-emerald-500" />}
                    {issue.status === 'warning' && <AlertTriangle className="w-5 h-5 text-amber-500" />}
                    {issue.status === 'fail' && <XCircle className="w-5 h-5 text-rose-500" />}
                  </div>
                  <div className="issue-content">
                    <div className="issue-title-row">
                      <h4 className="issue-title">{issue.name}</h4>
                      <span className={`issue-badge ${issue.status}`}>{issue.status}</span>
                    </div>
                    <p className="card-desc" style={{fontSize: '0.75rem'}}>{issue.detail}</p>
                  </div>
                </div>
              ))}
            </div>

            {/* Section Breakdown Summary */}
            <div style={{borderTop: '1px solid var(--border-light)', paddingTop: '1.5rem', marginTop: '1rem'}}>
              <h4 className="card-title" style={{fontSize: '1rem', marginBottom: '1rem'}}>Section-by-Section Evaluations</h4>
              <div className="grid-2col">
                {report.feedback && Object.keys(report.feedback).map((key) => {
                  const fb = report.feedback[key];

                  return (
                    <div key={key} className={`card evaluation-card ${fb.status === 'good' ? 'good' : fb.status === 'warning' ? 'warning' : 'fail'}`} style={{padding: '1rem'}}>
                      <div style={{display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '0.25rem'}}>
                        {fb.status === 'good' && <CheckCircle className="w-4 h-4 text-emerald-500" />}
                        {fb.status === 'warning' && <AlertTriangle className="w-4 h-4 text-amber-500" />}
                        {fb.status === 'fail' && <XCircle className="w-4 h-4 text-rose-500" />}
                        <span className="form-label" style={{margin: 0, fontSize: '0.8125rem'}}>{fb.title}</span>
                      </div>
                      <p className="card-desc" style={{fontSize: '0.75rem'}}>{fb.notes}</p>
                    </div>
                  );
                })}
              </div>
            </div>
          </div>
        )}

        {/* Tab 4: STAR Experience Bullet Rewrites */}
        {activeSubTab === 'bullets' && (
          <div className="flex-col-gap" style={{gap: '1rem'}}>
            <div>
              <h3 className="card-title" style={{fontSize: '1.125rem'}}>AI Work Experience Bullet Optimizer</h3>
              <p className="card-desc">We parsed your resume for weak sentences. Below are side-by-side replacements using active verbs and metrics to catch recruiter attention.</p>
            </div>

            <div className="flex-col-gap" style={{gap: '1.25rem'}}>
              {report.bulletSuggestions && report.bulletSuggestions.map((item, idx) => (
                <div key={idx} className="bullet-card">
                  <div className="bullet-sides">
                    
                    {/* Before Card */}
                    <div className="bullet-side original">
                      <div className="bullet-label-row">
                        <span className="bullet-side-label">Original Bullet</span>
                      </div>
                      <p className="bullet-text">"{item.original}"</p>
                    </div>

                    {/* Arrow Spacer */}
                    <div className="bullet-arrow">
                      <ArrowRight style={{ width: '1.25rem', height: '1.25rem' }} />
                    </div>

                    {/* After Card */}
                    <div className="bullet-side revised">
                      <div className="bullet-label-row">
                        <span className="bullet-side-label">STAR Optimized Rewrite</span>
                        <button 
                          onClick={() => copyToClipboard(item.revised, idx)}
                          className="btn btn-secondary btn-small"
                          style={{padding: '2px 6px', fontSize: '0.6875rem'}}
                          title="Copy Revised Bullet"
                        >
                          {copiedIndex === idx ? (
                            <span style={{color: 'var(--primary-green)'}}>Copied!</span>
                          ) : (
                            <span>Copy</span>
                          )}
                        </button>
                      </div>
                      <p className="bullet-text">"{item.revised}"</p>
                    </div>

                  </div>

                  {/* Impact Feedback Explanation */}
                  <div className="bullet-why-bar">
                    <Info className="w-4.5 h-4.5 text-emerald-500 shrink-0" style={{marginTop: '2px'}} />
                    <p className="bullet-why-text"><strong>Why this helps:</strong> {item.impact}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* Tab 5: Suggested Jobs / Career Alignment */}
        {activeSubTab === 'jobs' && (
          <div className="flex-col-gap" style={{gap: '1rem'}}>
            <div>
              <h3 className="card-title" style={{fontSize: '1.125rem'}}>Career Compatibility & Suggested Roles</h3>
              <p className="card-desc">Based on the skills, technical competencies, and professional experience extracted from your resume, the system recommends these potential roles.</p>
            </div>

            <div className="flex-col-gap" style={{gap: '1rem'}}>
              {report.suggestedJobs && report.suggestedJobs.map((job, idx) => (
                <div key={idx} className="card job-suggestion-card" style={{
                  padding: '1.25rem', 
                  borderLeft: `4px solid ${job.confidence === 'High' ? 'var(--primary-green)' : 'var(--blue-accent, #3b82f6)'}`
                }}>
                  <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '0.5rem', marginBottom: '0.75rem'}}>
                    <div className="flex-col-gap" style={{gap: '0.25rem'}}>
                      <h4 className="card-title" style={{fontSize: '1rem', margin: 0}}>{job.title}</h4>
                      <span className="card-desc" style={{fontSize: '0.75rem', color: 'var(--text-muted)'}}>{job.matchReason}</span>
                    </div>
                    <span className={`badge ${job.confidence ? job.confidence.toLowerCase() : 'medium'}`} style={{
                      padding: '0.25rem 0.5rem', 
                      borderRadius: '0.375rem', 
                      fontSize: '0.6875rem', 
                      fontWeight: '700',
                      textTransform: 'uppercase',
                      backgroundColor: job.confidence === 'High' ? 'rgba(16, 185, 129, 0.1)' : 'rgba(59, 130, 246, 0.1)',
                      color: job.confidence === 'High' ? 'var(--primary-green)' : '#3b82f6'
                    }}>
                      {job.confidence || 'Medium'} Fit
                    </span>
                  </div>

                  {job.suitableSkills && job.suitableSkills.length > 0 && (
                    <div style={{marginTop: '0.5rem'}}>
                      <span className="form-label" style={{fontSize: '0.6875rem', textTransform: 'uppercase', color: 'var(--text-muted)', marginBottom: '0.25rem', display: 'block'}}>Matching Capabilities</span>
                      <div className="keyword-tag-container" style={{gap: '0.375rem'}}>
                        {job.suitableSkills.map((skill, sIdx) => (
                          <span key={sIdx} className="keyword-tag matched" style={{fontSize: '0.6875rem', padding: '2px 8px'}}>{skill}</span>
                        ))}
                      </div>
                    </div>
                  )}
                </div>
              ))}
            </div>
          </div>
        )}

      </div>
    </div>
  );
}

export default AnalysisReport;
