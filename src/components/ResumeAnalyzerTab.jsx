import React, { useState, useEffect } from 'react';
import {
  Upload as UploadIcon,
  Sparkles as SparklesIcon,
  AlertCircle as AlertIcon,
  Cpu as CpuIcon,
  ShieldCheck as ShieldIcon,
  FileSearch as SearchIcon,
  FileText,
  X,
  Zap,
} from 'lucide-react';
import { analyzeResume } from '../utils/geminiService';
import AnalysisReport from './AnalysisReport';

const loadingSteps = [
  'Reading and parsing resume content…',
  'Scanning job description requirements…',
  'Cross-referencing core skills & technical stack…',
  'Assessing sentence complexity & readability indices…',
  'Performing layout, section, and contact audits…',
  'Formulating optimisation suggestions & action plans…',
];

function ResumeAnalyzerTab({ apiKey, preloadedData, onClearPreloaded }) {
  const [resumeText, setResumeText]   = useState('');
  const [jobDescription, setJobDescription] = useState('');
  const [file, setFile]               = useState(null);
  const [loading, setLoading]         = useState(false);
  const [loadingStep, setLoadingStep] = useState(0);
  const [error, setError]             = useState('');
  const [report, setReport]           = useState(null);
  const [dragActive, setDragActive]   = useState(false);

  useEffect(() => {
    let timer;
    if (loading) {
      timer = setInterval(() => {
        setLoadingStep(prev => prev < loadingSteps.length - 1 ? prev + 1 : prev);
      }, 2200);
    } else {
      setLoadingStep(0);
    }
    return () => clearInterval(timer);
  }, [loading]);

  useEffect(() => {
    if (preloadedData) {
      setResumeText(preloadedData.resume || '');
      setJobDescription(preloadedData.jobDescription || '');
      setFile(null);
      setReport(null);
      onClearPreloaded();

      const autoAnalyze = async () => {
        setLoading(true);
        setError('');
        try {
          const result = await analyzeResume(preloadedData.resume, preloadedData.jobDescription, apiKey);
          setReport(result);
        } catch (err) {
          setError(err.message || 'Analysis failed.');
        } finally {
          setLoading(false);
        }
      };
      autoAnalyze();
    }
  }, [preloadedData, onClearPreloaded, apiKey]);

  const loadScript = (url) => new Promise((resolve, reject) => {
    if (document.querySelector(`script[src="${url}"]`)) { resolve(); return; }
    const s = document.createElement('script');
    s.src = url;
    s.onload = resolve;
    s.onerror = () => reject(new Error(`Failed to load ${url}`));
    document.head.appendChild(s);
  });

  const extractTextFromFile = (fileObj) => new Promise((resolve, reject) => {
    const reader = new FileReader();
    const ext = fileObj.name.split('.').pop().toLowerCase();
    if (['txt','json','md'].includes(ext)) {
      reader.onload = e => resolve(e.target.result);
      reader.onerror = () => reject(new Error('Failed to read text file.'));
      reader.readAsText(fileObj);
    } else if (ext === 'pdf') {
      reader.onload = async e => {
        try {
          const typed = new Uint8Array(e.target.result);
          if (!window.pdfjsLib) await loadScript('https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.4.120/pdf.min.js');
          const lib = window.pdfjsLib;
          lib.GlobalWorkerOptions.workerSrc = 'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.4.120/pdf.worker.min.js';
          const pdf = await lib.getDocument({ data: typed }).promise;
          let text = '';
          for (let i = 1; i <= pdf.numPages; i++) {
            const page = await pdf.getPage(i);
            const content = await page.getTextContent();
            text += content.items.map(item => item.str).join(' ') + '\n';
          }
          resolve(text);
        } catch (err) {
          reject(new Error('Failed to parse PDF: ' + err.message));
        }
      };
      reader.onerror = () => reject(new Error('Failed to load PDF binary data.'));
      reader.readAsArrayBuffer(fileObj);
    } else {
      reject(new Error(`Unsupported file type (.${ext}). Please upload .txt or .pdf.`));
    }
  });

  const handleFileChange = async (fileObj) => {
    if (!fileObj) return;
    setFile(fileObj);
    setError('');
    try {
      const text = await extractTextFromFile(fileObj);
      if (text?.trim().length > 100) {
        setResumeText(text);
      } else {
        throw new Error('Extracted text is too short. Please check file contents or paste manually.');
      }
    } catch (err) {
      setError(err.message || 'Failed to read file.');
      setFile(null);
    }
  };

  const handleDrag = (e) => {
    e.preventDefault(); e.stopPropagation();
    if (e.type === 'dragenter' || e.type === 'dragover') setDragActive(true);
    else if (e.type === 'dragleave') setDragActive(false);
  };

  const handleDrop = async (e) => {
    e.preventDefault(); e.stopPropagation();
    setDragActive(false);
    if (e.dataTransfer.files?.[0]) await handleFileChange(e.dataTransfer.files[0]);
  };

  const handleAnalyze = async (e) => {
    e.preventDefault();
    if (!resumeText.trim()) {
      setError('Please provide your resume text or upload a file.');
      return;
    }
    setError('');
    setLoading(true);
    setReport(null);
    try {
      const result = await analyzeResume(resumeText, jobDescription, apiKey);
      setReport(result);
    } catch (err) {
      setError(err.message || 'Analysis failed. Please check your connection and try again.');
    } finally {
      setLoading(false);
    }
  };

  const progress = ((loadingStep + 1) / loadingSteps.length) * 100;

  return (
    <div className="flex-col-gap">

      {/* ── Page Header ── */}
      <div className="page-header">
        <div className="page-header-left">
          <div className="page-eyebrow">
            <CpuIcon style={{ width: '0.75rem', height: '0.75rem' }} className="pulsing-icon" />
            AI-Powered
          </div>
          <h1 className="page-title">Resume Analyzer</h1>
          <p className="page-subtitle">
            Audit your resume for ATS systems, verify keyword alignment, and fix formatting errors.
          </p>
        </div>
        <div className="page-header-badge" style={{ display: report ? 'flex' : 'none' }}>
          <SparklesIcon style={{ width: '0.875rem', height: '0.875rem' }} />
          Report Ready
        </div>
      </div>

      {/* ── Split Layout ── */}
      <div className="layout-split">

        {/* Left: Input Panel */}
        <div className="col-inputs panel">

          {/* Section label */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '1.25rem' }}>
            <div style={{
              width: '1.75rem', height: '1.75rem', borderRadius: '0.375rem',
              background: 'var(--teal-light)', color: 'var(--teal)',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
            }}>
              <FileText style={{ width: '0.875rem', height: '0.875rem' }} />
            </div>
            <span style={{ fontSize: '0.875rem', fontWeight: 700, color: 'var(--text-h)' }}>Input Resume</span>
          </div>

          <form onSubmit={handleAnalyze} style={{ display: 'flex', flexDirection: 'column', gap: '1.125rem' }}>

            {/* File Upload */}
            <div className="form-group">
              <label className="form-label">Upload File</label>
              <div
                className={`file-upload-zone ${dragActive ? 'drag-active' : ''} ${file ? 'has-file' : ''}`}
                onDragEnter={handleDrag} onDragOver={handleDrag}
                onDragLeave={handleDrag} onDrop={handleDrop}
              >
                <input
                  type="file" id="resume-file-input" className="hidden"
                  accept=".txt,.pdf"
                  onChange={e => handleFileChange(e.target.files[0])}
                  style={{ display: 'none' }}
                />
                <label htmlFor="resume-file-input" style={{ width: '100%', display: 'flex', flexDirection: 'column', alignItems: 'center', cursor: 'pointer' }}>
                  <UploadIcon className="upload-icon" style={{ width: '1.375rem', height: '1.375rem' }} />
                  {file ? (
                    <div style={{ textAlign: 'center' }}>
                      <span className="upload-text" style={{ color: 'var(--teal)' }}>{file.name}</span>
                      <p className="upload-subtext">Click or drag to replace</p>
                    </div>
                  ) : (
                    <div style={{ textAlign: 'center' }}>
                      <span className="upload-text">Drop your resume here</span>
                      <p className="upload-subtext">PDF or TXT · up to 10 MB</p>
                    </div>
                  )}
                </label>
              </div>
            </div>

            {/* Resume Text */}
            <div className="form-group">
              <label htmlFor="resumeText" className="form-label">
                Resume Content <span className="required-star">*</span>
              </label>
              <textarea
                id="resumeText"
                className="form-input form-textarea"
                placeholder="Paste your full resume text here…"
                value={resumeText}
                onChange={e => setResumeText(e.target.value)}
              />
            </div>

            {/* Job Description */}
            <div className="form-group">
              <label htmlFor="jobDescription" className="form-label">
                Job Description
                <span style={{ fontSize: '0.5625rem', fontWeight: 600, color: 'var(--text-l)', textTransform: 'none', letterSpacing: 0, marginLeft: '0.375rem', background: 'var(--surface-2)', padding: '0.125rem 0.5rem', borderRadius: '0.25rem', border: '1px solid var(--border)' }}>
                  Recommended
                </span>
              </label>
              <textarea
                id="jobDescription"
                className="form-input form-textarea"
                style={{ minHeight: '7rem' }}
                placeholder="Paste the target job description to run keyword match…"
                value={jobDescription}
                onChange={e => setJobDescription(e.target.value)}
              />
            </div>

            {/* Error */}
            {error && (
              <div className="alert alert-danger">
                <AlertIcon style={{ width: '1.125rem', height: '1.125rem', flexShrink: 0 }} />
                <span>{error}</span>
              </div>
            )}

            {/* Submit */}
            <button
              type="submit"
              className="btn btn-primary"
              style={{ justifyContent: 'center', width: '100%' }}
              disabled={loading}
            >
              {loading ? (
                <>
                  <div className="spinner-blue" style={{ width: '1rem', height: '1rem', borderWidth: '2px', margin: 0 }} />
                  <span>Analysing…</span>
                </>
              ) : (
                <>
                  <Zap style={{ width: '1rem', height: '1rem' }} />
                  <span>Analyse Resume</span>
                </>
              )}
            </button>
          </form>

          {/* Privacy notice */}
          <div className="alert alert-info-box" style={{ marginTop: '1.25rem' }}>
            <div className="alert-title-inline green">
              <ShieldIcon style={{ width: '0.875rem', height: '0.875rem', flexShrink: 0 }} />
              <span>Secure & Private</span>
            </div>
            <p style={{ fontSize: '0.6875rem', color: 'rgba(255,255,255,0.45)', lineHeight: 1.65, marginTop: '0.25rem' }}>
              Your resume is parsed in your browser. Without a Gemini API key, analysis runs offline.
              No data is stored or transmitted.
            </p>
          </div>
        </div>

        {/* Right: Results Panel */}
        <div className="col-results panel" style={{ minHeight: '26rem' }}>

          {loading && (
            <div className="loader-overlay">
              <div className="spinner-blue" />
              <h3 className="loader-title">Running AI Analysis</h3>
              <p className="loader-desc">{loadingSteps[loadingStep]}</p>
              <div className="progress-bar-bg">
                <div className="progress-bar-fill" style={{ width: `${progress}%` }} />
              </div>
              <p style={{ fontSize: '0.6875rem', color: 'var(--text-l)', marginTop: '0.75rem' }}>
                Step {loadingStep + 1} of {loadingSteps.length}
              </p>
            </div>
          )}

          {!loading && !report && (
            <div className="results-empty-state">
              <div style={{
                width: '4rem', height: '4rem', borderRadius: '1rem',
                background: 'var(--teal-light)', display: 'flex',
                alignItems: 'center', justifyContent: 'center',
                marginBottom: '1.25rem',
                animation: 'float 3s ease-in-out infinite',
              }}>
                <SearchIcon style={{ width: '1.75rem', height: '1.75rem', color: 'var(--teal)' }} />
              </div>
              <h3 className="empty-state-title">Awaiting Resume Analysis</h3>
              <p className="empty-state-desc">
                Provide your resume on the left and click <strong>Analyse Resume</strong> to see
                full ATS scoring, keyword gaps, and actionable improvements here.
              </p>
              <div style={{ display: 'flex', gap: '0.75rem', marginTop: '1.5rem', flexWrap: 'wrap', justifyContent: 'center' }}>
                {['ATS Score', 'Keywords', 'Formatting', 'Bullet Rewrites'].map(tag => (
                  <span key={tag} style={{
                    fontSize: '0.6875rem', fontWeight: 700,
                    padding: '0.3125rem 0.75rem', borderRadius: '9999px',
                    background: 'var(--teal-light)', color: 'var(--teal-dark)',
                    border: '1px solid rgba(16,185,129,0.2)',
                  }}>{tag}</span>
                ))}
              </div>
            </div>
          )}

          {!loading && report && (
            <AnalysisReport report={report} hasJd={!!jobDescription.trim()} />
          )}

        </div>
      </div>
    </div>
  );
}

export default ResumeAnalyzerTab;
