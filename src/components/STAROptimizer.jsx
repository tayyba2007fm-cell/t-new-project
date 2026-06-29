import React, { useState } from 'react';
import { Sparkles, Info, HelpCircle, FileText, AlertCircle } from 'lucide-react';
import { optimizeBulletPoint } from '../utils/geminiService';

function STAROptimizer({ apiKey }) {
  const [bulletText, setBulletText] = useState('');
  const [targetSkills, setTargetSkills] = useState('');
  const [jobTitle, setJobTitle] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [result, setResult] = useState(null);
  const [copied, setCopied] = useState(false);

  const handleOptimize = async (e) => {
    e.preventDefault();
    if (!bulletText.trim()) {
      setError('Please enter a bullet point to optimize.');
      return;
    }
    setError('');
    setLoading(true);
    setResult(null);
    setCopied(false);

    try {
      const data = await optimizeBulletPoint(bulletText, targetSkills, jobTitle, apiKey);
      setResult(data);
    } catch (err) {
      setError(err.message || 'Failed to optimize bullet point. Please verify your connection or API key.');
    } finally {
      setLoading(false);
    }
  };

  const copyToClipboard = (text) => {
    navigator.clipboard.writeText(text);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  return (
    <div className="flex-col-gap">
      <div className="tab-header">
        <div>
          <h2 className="tab-title">STAR Bullet Optimizer</h2>
          <p className="tab-desc">Transform passive task descriptions into high-impact, results-driven professional statements.</p>
        </div>
        <Sparkles className="w-8 h-8 text-emerald-500 shrink-0 pulsing-icon" />
      </div>

      <div className="layout-split">
        {/* Input Form Column */}
        <div className="col-inputs panel">
          <h3 className="card-title" style={{marginBottom: '1.25rem'}}>Enter Bullet Point Details</h3>
          <form onSubmit={handleOptimize} className="flex-col-gap" style={{gap: '1rem'}}>
            <div className="form-group">
              <label htmlFor="bulletText" className="form-label">
                Weak Resume Bullet Point <span className="required-star">*</span>
              </label>
              <textarea
                id="bulletText"
                className="form-input form-textarea"
                style={{minHeight: '90px'}}
                placeholder="e.g. Responsible for managing the company website and updating contents."
                value={bulletText}
                onChange={(e) => setBulletText(e.target.value)}
              />
              <span className="upload-subtext">Avoid passive statements like "responsible for", "helped", or "worked on".</span>
            </div>

            <div className="grid-2col" style={{marginTop: 0, gap: '1rem'}}>
              <div className="form-group">
                <label htmlFor="jobTitle" className="form-label">Target Job Title (Optional)</label>
                <input
                  id="jobTitle"
                  type="text"
                  className="form-input"
                  placeholder="e.g. Frontend Engineer"
                  value={jobTitle}
                  onChange={(e) => setJobTitle(e.target.value)}
                />
              </div>
              <div className="form-group">
                <label htmlFor="targetSkills" className="form-label">Target Skills (Optional)</label>
                <input
                  id="targetSkills"
                  type="text"
                  className="form-input"
                  placeholder="e.g. React, Next.js, SEO"
                  value={targetSkills}
                  onChange={(e) => setTargetSkills(e.target.value)}
                />
              </div>
            </div>

            {error && (
              <div className="alert alert-danger">
                <AlertCircle className="w-5 h-5 shrink-0" />
                <span>{error}</span>
              </div>
            )}

            <button type="submit" className="btn btn-primary btn-blue w-full" style={{justifyContent: 'center'}} disabled={loading}>
              {loading ? (
                <>
                  <div className="spinner"></div>
                  <span>Optimizing with AI...</span>
                </>
              ) : (
                <>
                  <span>Optimize Bullet Point</span>
                  <Sparkles className="w-4.5 h-4.5" />
                </>
              )}
            </button>
          </form>

          {/* Educational Explainer */}
          <div className="card explainer-box">
            <h4 className="card-title" style={{display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '0.75rem'}}>
              <HelpCircle className="w-4.5 h-4.5 text-emerald-500 shrink-0" />
              What is the STAR Method?
            </h4>
            <p className="card-desc" style={{fontSize: '0.75rem', marginBottom: '0.75rem'}}>
              Recruiters scan bullet points in seconds. The STAR structure keeps achievements organized:
            </p>
            <ul className="explainer-list">
              <li>• <strong>S - Situation:</strong> Context of the work.</li>
              <li>• <strong>T - Task:</strong> The goal or problem faced.</li>
              <li>• <strong>A - Action:</strong> Specific actions you took (using tech stack/skills).</li>
              <li>• <strong>R - Result:</strong> The quantifiable impact (%, $, speed, customer satisfaction).</li>
            </ul>
          </div>
        </div>

        {/* Output Results Column */}
        <div className="col-results panel relative" style={{minHeight: '480px'}}>
          
          {loading && (
            <div className="loader-overlay absolute" style={{backgroundColor: 'rgba(255,255,255,0.9)', zIndex: 10, position: 'absolute', top: 0, left: 0, right: 0, bottom: 0, borderRadius: '0.75rem'}}>
              <div className="progress-bar-bg" style={{position: 'absolute', top: 0, left: 0, right: 0, width: '100%', height: '4px', marginTop: 0, borderRadius: '0.75rem 0.75rem 0 0'}}>
                <div className="progress-bar-fill animated" style={{width: '40%'}}></div>
              </div>
              <div className="spinner-blue"></div>
              <p className="loader-title">Formulating STAR syntax...</p>
              <p className="loader-desc" style={{color: 'var(--text-muted)'}}>Aligning action verbs and metrics</p>
            </div>
          )}

          {!loading && !result && (
            <div className="results-empty-state">
              <FileText className="w-12 h-12 empty-state-icon" />
              <h4 className="empty-state-title">Optimized Bullet Awaiting</h4>
              <p className="empty-state-desc">Input a sentence on the left and tap optimize. The AI rewrite and STAR breakdown will appear here.</p>
            </div>
          )}

          {!loading && result && (
            <div className="flex-col-gap" style={{gap: '1.5rem'}}>
              {/* Highlighted Revised Statement */}
              <div className="keyword-card matched" style={{backgroundColor: 'var(--light-green-bg)', borderColor: 'var(--border-green)'}}>
                <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '0.75rem'}}>
                  <span className="sample-subtitle" style={{color: 'var(--primary-green)'}}>Optimized Bullet Point</span>
                  <button 
                    onClick={() => copyToClipboard(result.revised)}
                    className="btn btn-secondary btn-small"
                  >
                    {copied ? (
                      <span style={{color: 'var(--primary-green)'}}>Copied!</span>
                    ) : (
                      <span>Copy</span>
                    )}
                  </button>
                </div>
                <blockquote className="bullet-revised-text">
                  "{result.revised}"
                </blockquote>
              </div>

              {/* STAR Breakdown */}
              <div className="flex-col-gap" style={{gap: '0.75rem'}}>
                <h4 className="section-subtitle-caps">STAR Component Breakdown</h4>
                <div className="star-container">
                  
                  <div className="star-row s">
                    <span className="star-letter">S</span>
                    <div className="star-body">
                      <span className="star-label">Situation</span>
                      <p className="star-desc">{result.breakdown?.situation || 'N/A'}</p>
                    </div>
                  </div>
                  
                  <div className="star-row t">
                    <span className="star-letter">T</span>
                    <div className="star-body">
                      <span className="star-label">Task</span>
                      <p className="star-desc">{result.breakdown?.task || 'N/A'}</p>
                    </div>
                  </div>

                  <div className="star-row a">
                    <span className="star-letter">A</span>
                    <div className="star-body">
                      <span className="star-label">Action</span>
                      <p className="star-desc">{result.breakdown?.action || 'N/A'}</p>
                    </div>
                  </div>

                  <div className="star-row r">
                    <span className="star-letter">R</span>
                    <div className="star-body">
                      <span className="star-label">Result</span>
                      <p className="star-desc">{result.breakdown?.result || 'N/A'}</p>
                    </div>
                  </div>

                </div>
              </div>

              {/* Revision Analysis Tips */}
              {result.tips && result.tips.length > 0 && (
                <div className="card tips-card">
                  <h4 className="section-subtitle-caps" style={{marginTop: 0}}>Optimization Analysis</h4>
                  <ul className="explainer-list" style={{marginTop: '0.5rem'}}>
                    {result.tips.map((tip, idx) => (
                      <li key={idx} style={{display: 'flex', gap: '0.5rem', alignItems: 'flex-start'}}>
                        <Info className="w-4 h-4 text-emerald-500 shrink-0" style={{marginTop: '2px'}} />
                        <span>{tip}</span>
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

export default STAROptimizer;
