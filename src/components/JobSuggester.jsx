import React, { useState, useEffect } from 'react';
import { Compass, Sparkles, Upload, AlertCircle, Search, CheckCircle, GraduationCap } from 'lucide-react';
import { suggestJobsForResume } from '../utils/geminiService';

const loadingSteps = [
  "Parsing resume layout & structure...",
  "Extracting core skills & technical capabilities...",
  "Cross-referencing roles in international job markets...",
  "Evaluating profile seniority & leadership markers...",
  "Calculating matching confidence parameters...",
  "Synthesizing skills development roadmaps..."
];

function JobSuggester({ apiKey }) {
  const [resumeText, setResumeText] = useState('');
  const [file, setFile] = useState(null);
  const [loading, setLoading] = useState(false);
  const [loadingStep, setLoadingStep] = useState(0);
  const [error, setError] = useState('');
  const [suggestions, setSuggestions] = useState(null);
  const [dragActive, setDragActive] = useState(false);

  useEffect(() => {
    let timer;
    if (loading) {
      timer = setInterval(() => {
        setLoadingStep((prev) => (prev < loadingSteps.length - 1 ? prev + 1 : prev));
      }, 1800);
    } else {
      setLoadingStep(0);
    }
    return () => clearInterval(timer);
  }, [loading]);

  const loadScript = (url) => {
    return new Promise((resolve, reject) => {
      if (document.querySelector(`script[src="${url}"]`)) {
        resolve();
        return;
      }
      const script = document.createElement('script');
      script.src = url;
      script.onload = () => resolve();
      script.onerror = () => reject(new Error(`Failed to load script ${url}`));
      document.head.appendChild(script);
    });
  };

  const extractTextFromFile = (fileObj) => {
    return new Promise((resolve, reject) => {
      const reader = new FileReader();
      const extension = fileObj.name.split('.').pop().toLowerCase();

      if (extension === 'txt' || extension === 'json' || extension === 'md') {
        reader.onload = (e) => resolve(e.target.result);
        reader.onerror = () => reject(new Error("Failed to read text file."));
        reader.readAsText(fileObj);
      } else if (extension === 'pdf') {
        reader.onload = async (e) => {
          try {
            const typedarray = new Uint8Array(e.target.result);
            
            if (!window.pdfjsLib) {
              await loadScript("https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.4.120/pdf.min.js");
            }
            
            const pdfjsLib = window.pdfjsLib;
            pdfjsLib.GlobalWorkerOptions.workerSrc = 'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.4.120/pdf.worker.min.js';

            const pdf = await pdfjsLib.getDocument({ data: typedarray }).promise;
            let fullText = "";
            for (let i = 1; i <= pdf.numPages; i++) {
              const page = await pdf.getPage(i);
              const textContent = await page.getTextContent();
              const pageText = textContent.items.map(item => item.str).join(" ");
              fullText += pageText + "\n";
            }
            resolve(fullText);
          } catch (err) {
            reject(new Error("Failed to parse PDF: " + err.message));
          }
        };
        reader.onerror = () => reject(new Error("Failed to load PDF file binary data."));
        reader.readAsArrayBuffer(fileObj);
      } else {
        reject(new Error(`Unsupported file type (.${extension}). Please upload .txt, .pdf, or paste text.`));
      }
    });
  };

  const handleFileChange = async (fileObj) => {
    if (!fileObj) return;
    setFile(fileObj);
    setError('');
    
    try {
      const text = await extractTextFromFile(fileObj);
      if (text && text.trim().length > 100) {
        setResumeText(text);
      } else {
        throw new Error("Extracted text is too short. Please check file contents or paste manually.");
      }
    } catch (err) {
      setError(err.message || "Failed to read file.");
      setFile(null);
    }
  };

  const handleDrag = (e) => {
    e.preventDefault();
    e.stopPropagation();
    if (e.type === "dragenter" || e.type === "dragover") {
      setDragActive(true);
    } else if (e.type === "dragleave") {
      setDragActive(false);
    }
  };

  const handleDrop = async (e) => {
    e.preventDefault();
    e.stopPropagation();
    setDragActive(false);

    if (e.dataTransfer.files && e.dataTransfer.files[0]) {
      await handleFileChange(e.dataTransfer.files[0]);
    }
  };

  const handleGetSuggestions = async (e) => {
    e.preventDefault();
    if (!resumeText.trim()) {
      setError('Please provide your resume text or upload a resume file.');
      return;
    }
    setError('');
    setLoading(true);
    setSuggestions(null);

    try {
      const resultData = await suggestJobsForResume(resumeText, apiKey);
      setSuggestions(resultData);
    } catch (err) {
      setError(err.message || 'Failed to analyze career paths. Please check your credentials or network connection.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="flex-col-gap">
      <div className="tab-header">
        <div>
          <h2 className="tab-title">AI Career Pathfinder</h2>
          <p className="tab-desc">Upload your resume to discover matching job profiles, critical capabilities, and a targeted roadmap of skills to learn.</p>
        </div>
        <Compass className="w-8 h-8 text-emerald-500 shrink-0 pulsing-icon" />
      </div>

      <div className="layout-split">
        {/* Left Column: Input Form */}
        <div className="col-inputs panel">
          <h3 className="card-title" style={{marginBottom: '1.25rem'}}>Upload Resume for Job Matching</h3>
          
          <form onSubmit={handleGetSuggestions} className="flex-col-gap" style={{gap: '1rem'}}>
            <div className="form-group">
              <label className="form-label">Resume Upload</label>
              <div 
                className={`file-upload-zone ${dragActive ? 'drag-active' : ''} ${file ? 'has-file' : ''}`}
                onDragEnter={handleDrag}
                onDragOver={handleDrag}
                onDragLeave={handleDrag}
                onDrop={handleDrop}
              >
                <input 
                  type="file" 
                  id="career-file-input"
                  className="hidden"
                  accept=".txt,.pdf"
                  onChange={(e) => handleFileChange(e.target.files[0])}
                />
                
                <label htmlFor="career-file-input" className="flex flex-col items-center cursor-pointer w-full" style={{width: '100%'}}>
                  <Upload className="w-6 h-6 upload-icon" />
                  {file ? (
                    <div style={{textAlign: 'center', maxWidth: '100%'}}>
                      <span className="upload-text" style={{color: 'var(--primary-green)'}}>{file.name}</span>
                      <p className="upload-subtext">Click or drag to replace</p>
                    </div>
                  ) : (
                    <div style={{textAlign: 'center'}}>
                      <span className="upload-text">Drag & Drop Resume here</span>
                      <p className="upload-subtext">PDF or TXT</p>
                    </div>
                  )}
                </label>
              </div>
            </div>

            <div className="form-group">
              <label htmlFor="resumeText" className="form-label">
                Resume Content <span className="required-star">*</span>
              </label>
              <textarea
                id="resumeText"
                className="form-input form-textarea"
                style={{minHeight: '200px'}}
                placeholder="Paste your raw resume text details here..."
                value={resumeText}
                onChange={(e) => setResumeText(e.target.value)}
              />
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
                  <span>Matching Career Paths...</span>
                </>
              ) : (
                <>
                  <span>Suggest Matching Jobs</span>
                  <Sparkles className="w-4.5 h-4.5" />
                </>
              )}
            </button>
          </form>
        </div>

        {/* Right Column: Career Recommendations */}
        <div className="col-results panel relative" style={{minHeight: '480px'}}>
          
          {loading && (
            <div className="loader-overlay">
              <div className="spinner-blue"></div>
              <h3 className="loader-title">Discovering Career Profiles</h3>
              <p className="loader-desc">{loadingSteps[loadingStep]}</p>
              
              <div className="progress-bar-bg">
                <div 
                  className="progress-bar-fill"
                  style={{ width: `${((loadingStep + 1) / loadingSteps.length) * 100}%` }}
                ></div>
              </div>
            </div>
          )}

          {!loading && !suggestions && (
            <div className="results-empty-state" style={{padding: '6rem 1.5rem'}}>
              <Compass className="w-12 h-12 empty-state-icon" />
              <h4 className="empty-state-title">Career Map Awaiting</h4>
              <p className="empty-state-desc">Provide your resume details on the left, then trigger matching suggestions to discover ideal job paths and custom upskilling roadmaps.</p>
            </div>
          )}

          {!loading && suggestions && (
            <div className="flex-col-gap" style={{gap: '1.25rem'}}>
              <div>
                <h3 className="card-title" style={{fontSize: '1.125rem'}}>Recommended Job Roles</h3>
                <p className="card-desc">The AI analyzed your credentials and identified these high-compatibility career opportunities:</p>
              </div>

              <div className="flex-col-gap" style={{gap: '1.25rem'}}>
                {suggestions.map((job, idx) => (
                  <div key={idx} className="card job-suggestion-card" style={{
                    padding: '1.25rem', 
                    borderLeft: `4px solid ${job.confidence === 'High' ? 'var(--primary-green)' : 'var(--blue-accent, #2563eb)'}`
                  }}>
                    <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '0.5rem', marginBottom: '0.5rem'}}>
                      <div>
                        <h4 className="card-title" style={{fontSize: '1.0625rem', margin: 0}}>{job.title}</h4>
                        <p className="card-desc" style={{fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '0.125rem'}}>{job.matchReason}</p>
                      </div>
                      <div style={{display: 'flex', gap: '0.375rem', alignItems: 'center'}}>
                        <span className={`badge badge-compatibility ${job.confidence ? job.confidence.toLowerCase() : 'medium'}`}>
                          {job.confidence || 'Medium'} Compatibility
                        </span>
                        
                        <a 
                          href={`https://www.linkedin.com/jobs/search/?keywords=${encodeURIComponent(job.title)}`}
                          target="_blank"
                          rel="noopener noreferrer"
                          className="btn btn-secondary btn-small"
                          style={{
                            padding: '0.25rem 0.5rem',
                            display: 'flex',
                            alignItems: 'center',
                            gap: '0.25rem',
                            fontSize: '0.625rem',
                            margin: 0
                          }}
                        >
                          <Search className="w-3 h-3" />
                          <span>Search Jobs</span>
                        </a>
                      </div>
                    </div>

                    <div className="grid-2col" style={{marginTop: '0.75rem', gap: '1rem'}}>
                      {/* Matching Skills */}
                      {job.suitableSkills && job.suitableSkills.length > 0 && (
                        <div>
                          <span className="form-label" style={{fontSize: '0.625rem', textTransform: 'uppercase', color: 'var(--text-muted)', marginBottom: '0.375rem', display: 'flex', alignItems: 'center', gap: '0.25rem'}}>
                            <CheckCircle className="w-3.5 h-3.5 text-emerald-500" />
                            Your Matching Skills
                          </span>
                          <div className="keyword-tag-container" style={{gap: '0.25rem', marginTop: 0}}>
                            {job.suitableSkills.map((skill, sIdx) => (
                              <span key={sIdx} className="keyword-tag matched" style={{fontSize: '0.625rem', padding: '1px 6px'}}>{skill}</span>
                            ))}
                          </div>
                        </div>
                      )}

                      {/* Gaps to Learn */}
                      {job.skillsToAcquire && job.skillsToAcquire.length > 0 && (
                        <div>
                          <span className="form-label" style={{fontSize: '0.625rem', textTransform: 'uppercase', color: 'var(--text-muted)', marginBottom: '0.375rem', display: 'flex', alignItems: 'center', gap: '0.25rem'}}>
                            <GraduationCap className="w-3.5 h-3.5 text-blue-500" />
                            Recommended Skills to Learn
                          </span>
                          <div className="keyword-tag-container" style={{gap: '0.25rem', marginTop: 0}}>
                            {job.skillsToAcquire.map((skill, sIdx) => (
                              <span key={sIdx} className="keyword-tag tag-learn-gap">{skill}</span>
                            ))}
                          </div>
                        </div>
                      )}
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}

        </div>
      </div>
    </div>
  );
}

export default JobSuggester;
