import React, { useState, useEffect } from 'react';
import Home from './components/Home';
import ResumeAnalyzerTab from './components/ResumeAnalyzerTab';
import STAROptimizer from './components/STAROptimizer';
import JobSuggester from './components/JobSuggester';
import CreateCV from './components/CreateCV';

import {
  LayoutGrid, FileSearch, Sparkles, Cpu,
  Compass, Menu, X, Zap, ChevronDown, FilePlus,
} from 'lucide-react';

const NAV_ITEMS = [
  { id: 'home', label: 'Home', icon: LayoutGrid },
  { id: 'analyzer', label: 'Resume Analyzer', icon: FileSearch, badge: 'AI' },
  { id: 'createcv', label: 'Create CV', icon: FilePlus, badge: 'NEW' },
  { id: 'jobsuggester', label: 'Job Finder', icon: Compass },
  { id: 'star', label: 'STAR Optimizer', icon: Sparkles },
];

export default function App() {
  const [activePage, setActivePage] = useState('home');
  const [mobileOpen, setMobileOpen] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const [preloadedData, setPreloadedData] = useState(null);

  const [apiKey] = useState(() => {
    try {
      return (
        (typeof process !== 'undefined' && process.env &&
          (process.env.REACT_APP_GEMINI_API_KEY || process.env.VITE_GEMINI_API_KEY)) ||
        import.meta.env.VITE_GEMINI_API_KEY ||
        localStorage.getItem('gemini_resume_key') || ''
      );
    } catch { return ''; }
  });

  /* Shrink topbar on scroll */
  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 8);
    window.addEventListener('scroll', onScroll, { passive: true });
    return () => window.removeEventListener('scroll', onScroll);
  }, []);

  /* Close mobile menu on resize */
  useEffect(() => {
    const onResize = () => { if (window.innerWidth >= 768) setMobileOpen(false); };
    window.addEventListener('resize', onResize);
    return () => window.removeEventListener('resize', onResize);
  }, []);

  const navigate = (id) => {
    setActivePage(id);
    setMobileOpen(false);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleSelectSample = (sampleObj) => {
    setPreloadedData(sampleObj);
    navigate('analyzer');
  };

  /* CreateCV can send plain text straight into analyzer */
  const handleCVAnalyze = (tabId, preloadedText) => {
    if (preloadedText) {
      setPreloadedData({ resume: preloadedText, jobDescription: '' });
    }
    navigate(tabId || 'analyzer');
  };

  const currentPage = NAV_ITEMS.find(n => n.id === activePage);

  return (
    <div className="app-root">

      {/* ══════════════════════════════════════════
          TOP NAVIGATION BAR
      ══════════════════════════════════════════ */}
      <header className={`topbar${scrolled ? ' topbar--scrolled' : ''}`}>
        <div className="topbar-inner">

          {/* Brand */}
          <button className="topbar-brand" onClick={() => navigate('home')}>
            <div className="topbar-brand-icon">
              <Cpu style={{ width: '1rem', height: '1rem', color: '#fff' }} />
            </div>
            <span className="topbar-brand-name">CV<span>Analyzer</span></span>
          </button>

          {/* Desktop Nav Links */}
          <nav className="topbar-nav" aria-label="Main navigation">
            {NAV_ITEMS.map(({ id, label, icon: Icon, badge }) => (
              <button
                key={id}
                className={`topbar-link${activePage === id ? ' topbar-link--active' : ''}`}
                onClick={() => navigate(id)}
              >
                <Icon style={{ width: '0.9rem', height: '0.9rem' }} />
                <span>{label}</span>
                {badge && <span className="topbar-link-badge">{badge}</span>}
              </button>
            ))}
          </nav>

          {/* Right side */}
          <div className="topbar-right">
            <div className={`topbar-status${apiKey ? ' live' : ' local'}`}>
              <span className="topbar-status-dot" />
              <span>{apiKey ? 'Live AI' : 'Local'}</span>
            </div>

            <button
              className="topbar-cta"
              onClick={() => navigate('analyzer')}
            >
              <Zap style={{ width: '0.875rem', height: '0.875rem' }} />
              <span>Analyse Now</span>
            </button>

            {/* Mobile hamburger */}
            <button
              className="topbar-hamburger"
              onClick={() => setMobileOpen(o => !o)}
              aria-label="Toggle menu"
              aria-expanded={mobileOpen}
            >
              {mobileOpen
                ? <X style={{ width: '1.25rem', height: '1.25rem' }} />
                : <Menu style={{ width: '1.25rem', height: '1.25rem' }} />}
            </button>
          </div>
        </div>

        {/* Mobile dropdown menu */}
        <div className={`topbar-mobile-menu${mobileOpen ? ' open' : ''}`}>
          {NAV_ITEMS.map(({ id, label, icon: Icon, badge }) => (
            <button
              key={id}
              className={`topbar-mobile-link${activePage === id ? ' active' : ''}`}
              onClick={() => navigate(id)}
            >
              <Icon style={{ width: '1rem', height: '1rem' }} />
              <span>{label}</span>
              {badge && <span className="topbar-link-badge">{badge}</span>}
              {activePage === id && <span className="topbar-mobile-active-dot" />}
            </button>
          ))}

          {/* Mobile status */}
          <div className="topbar-mobile-footer">
            <div className={`topbar-status${apiKey ? ' live' : ' local'}`}>
              <span className="topbar-status-dot" />
              <span>{apiKey ? 'Live AI Active' : 'Running Local Mode'}</span>
            </div>
          </div>
        </div>
      </header>

      {/* ══════════════════════════════════════════
          PAGE BREADCRUMB STRIP
      ══════════════════════════════════════════ */}
      <div className="page-breadcrumb-bar">
        <div className="page-breadcrumb-inner">
          <span className="breadcrumb-home" onClick={() => navigate('home')}>Home</span>
          <ChevronDown style={{ width: '0.75rem', height: '0.75rem', transform: 'rotate(-90deg)', color: 'var(--text-l)' }} />
          <span className="breadcrumb-current">{currentPage?.label}</span>
        </div>
      </div>

      {/* ══════════════════════════════════════════
          PAGE CONTENT
      ══════════════════════════════════════════ */}
      <main className="page-main">
        <div className="page-container">

          {activePage === 'home' && (
            <Home
              onSelectSample={handleSelectSample}
              setActiveTab={navigate}
            />
          )}

          {activePage === 'analyzer' && (
            <ResumeAnalyzerTab
              apiKey={apiKey}
              preloadedData={preloadedData}
              onClearPreloaded={() => setPreloadedData(null)}
            />
          )}

          {activePage === 'createcv' && (
            <CreateCV setActiveTab={handleCVAnalyze} />
          )}

          {activePage === 'jobsuggester' && (
            <JobSuggester apiKey={apiKey} />
          )}

          {activePage === 'star' && (
            <STAROptimizer apiKey={apiKey} />
          )}

        </div>
      </main>

      {/* ══════════════════════════════════════════
          FOOTER
      ══════════════════════════════════════════ */}
      <footer className="site-footer">
        <div className="site-footer-inner">
          <div className="footer-brand">
            <div className="topbar-brand-icon" style={{ width: '1.625rem', height: '1.625rem' }}>
              <Cpu style={{ width: '0.75rem', height: '0.75rem', color: '#fff' }} />
            </div>
            <span className="footer-brand-name">CVAnalyzer</span>
          </div>
          <p className="footer-copy">© 2026 CVAnalyzer · Powered by Gemini AI · All resume data stays in your browser.</p>
          <nav className="footer-links">
            {NAV_ITEMS.map(n => (
              <button key={n.id} className="footer-link" onClick={() => navigate(n.id)}>{n.label}</button>
            ))}
          </nav>
        </div>
      </footer>

    </div>
  );
}