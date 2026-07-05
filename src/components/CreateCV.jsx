import React, { useState, useRef, useCallback } from 'react';
import {
  User, Mail, Phone, MapPin, Globe,
  Briefcase, GraduationCap, Wrench, FolderOpen, Award,
  Plus, Trash2, Download, Eye, ChevronDown, ChevronUp,
  FileText, CheckCircle, ArrowRight, Sparkles, AlignLeft,
} from 'lucide-react';

const Linkedin = (props) => (
  <svg
    xmlns="http://www.w3.org/2000/svg"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
    {...props}
  >
    <path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z" />
    <rect width="4" height="12" x="2" y="9" />
    <circle cx="4" cy="4" r="2" />
  </svg>
);


/* ─────────────────────────────────────────────
   INITIAL STATE
───────────────────────────────────────────── */
const EMPTY_EXP = () => ({
  id: Date.now() + Math.random(),
  company: '', role: '', location: '', startDate: '', endDate: '',
  current: false, bullets: [''],
});

const EMPTY_EDU = () => ({
  id: Date.now() + Math.random(),
  institution: '', degree: '', field: '', startDate: '', endDate: '',
  gpa: '', honors: '',
});

const EMPTY_PROJ = () => ({
  id: Date.now() + Math.random(),
  name: '', tech: '', url: '', desc: '',
});

const EMPTY_CERT = () => ({
  id: Date.now() + Math.random(),
  name: '', issuer: '', date: '', credentialId: '',
});

const INITIAL_CV = {
  personal: {
    name: '', title: '', email: '', phone: '',
    location: '', linkedin: '', website: '', summary: '', photo: '',
  },
  experience: [],
  education: [],
  skills: { technical: '', soft: '', languages: '' },
  projects: [],
  certifications: [],
};

/* ─────────────────────────────────────────────
   SECTION NAV ITEMS
───────────────────────────────────────────── */
const SECTIONS = [
  { id: 'personal',       label: 'Personal Info',    icon: User },
  { id: 'experience',     label: 'Experience',        icon: Briefcase },
  { id: 'education',      label: 'Education',         icon: GraduationCap },
  { id: 'skills',         label: 'Skills',            icon: Wrench },
  { id: 'projects',       label: 'Projects',          icon: FolderOpen },
  { id: 'certifications', label: 'Certifications',    icon: Award },
];

/* ─────────────────────────────────────────────
   HELPER — COLLAPSIBLE SECTION
───────────────────────────────────────────── */
function CollapsibleSection({ title, icon: Icon, children, defaultOpen = true }) {
  const [open, setOpen] = useState(defaultOpen);
  return (
    <div className="cv-form-section">
      <button className="cv-section-toggle" onClick={() => setOpen(o => !o)}>
        <span className="cv-section-toggle-left">
          <span className="cv-section-icon"><Icon style={{ width: '0.875rem', height: '0.875rem' }} /></span>
          <span className="cv-section-label">{title}</span>
        </span>
        {open
          ? <ChevronUp style={{ width: '0.875rem', height: '0.875rem', color: 'var(--text-l)' }} />
          : <ChevronDown style={{ width: '0.875rem', height: '0.875rem', color: 'var(--text-l)' }} />}
      </button>
      {open && <div className="cv-section-body">{children}</div>}
    </div>
  );
}

/* ─────────────────────────────────────────────
   HELPER — FORM FIELD
───────────────────────────────────────────── */
function Field({ label, children, required }) {
  return (
    <div className="cv-field">
      <label className="form-label">
        {label}{required && <span className="required-star">*</span>}
      </label>
      {children}
    </div>
  );
}

/* ─────────────────────────────────────────────
   LIVE CV PREVIEW
───────────────────────────────────────────── */
function CVPreview({ cv }) {
  const { personal, experience, education, skills, projects, certifications } = cv;

  const techSkills  = skills.technical.split(',').map(s => s.trim()).filter(Boolean);
  const softSkills  = skills.soft.split(',').map(s => s.trim()).filter(Boolean);
  const langs       = skills.languages.split(',').map(s => s.trim()).filter(Boolean);

  return (
    <div className="cv-preview-doc" id="cv-print-area">
      {/* Header */}
      <div className="cvp-header">
        {personal.photo && (
          <div className="cvp-photo-wrap">
            <img src={personal.photo} className="cvp-photo" alt="Profile" />
          </div>
        )}
        <h1 className="cvp-name">{personal.name || 'Your Full Name'}</h1>
        {personal.title && <p className="cvp-title">{personal.title}</p>}
        <div className="cvp-contacts">
          {personal.email    && (
            <span className="cvp-contact-item">
              <Mail style={{ width: '0.8rem', height: '0.8rem' }} />
              <span>{personal.email}</span>
            </span>
          )}
          {personal.phone    && (
            <span className="cvp-contact-item">
              <Phone style={{ width: '0.8rem', height: '0.8rem' }} />
              <span>{personal.phone}</span>
            </span>
          )}
          {personal.location && (
            <span className="cvp-contact-item">
              <MapPin style={{ width: '0.8rem', height: '0.8rem' }} />
              <span>{personal.location}</span>
            </span>
          )}
          {personal.linkedin && (
            <span className="cvp-contact-item">
              <Linkedin style={{ width: '0.8rem', height: '0.8rem' }} />
              <span>{personal.linkedin}</span>
            </span>
          )}
          {personal.website  && (
            <span className="cvp-contact-item">
              <Globe style={{ width: '0.8rem', height: '0.8rem' }} />
              <span>{personal.website}</span>
            </span>
          )}
        </div>
      </div>

      {/* Summary */}
      {personal.summary && (
        <div className="cvp-section">
          <div className="cvp-section-title">Professional Summary</div>
          <p className="cvp-summary">{personal.summary}</p>
        </div>
      )}

      {/* Experience */}
      {experience.length > 0 && (
        <div className="cvp-section">
          <div className="cvp-section-title">Work Experience</div>
          {experience.map(exp => (
            <div key={exp.id} className="cvp-entry">
              <div className="cvp-entry-header">
                <div>
                  <span className="cvp-role">{exp.role || 'Job Title'}</span>
                  {exp.company && <span className="cvp-company"> · {exp.company}</span>}
                </div>
                <span className="cvp-date">
                  {exp.startDate}{exp.startDate && (exp.current ? ' – Present' : exp.endDate ? ` – ${exp.endDate}` : '')}
                  {exp.location && ` · ${exp.location}`}
                </span>
              </div>
              <ul className="cvp-bullets">
                {exp.bullets.filter(Boolean).map((b, i) => (
                  <li key={i}>{b}</li>
                ))}
              </ul>
            </div>
          ))}
        </div>
      )}

      {/* Education */}
      {education.length > 0 && (
        <div className="cvp-section">
          <div className="cvp-section-title">Education</div>
          {education.map(edu => (
            <div key={edu.id} className="cvp-entry">
              <div className="cvp-entry-header">
                <div>
                  <span className="cvp-role">{edu.degree}{edu.field ? ` in ${edu.field}` : ''}</span>
                  {edu.institution && <span className="cvp-company"> · {edu.institution}</span>}
                </div>
                <span className="cvp-date">
                  {edu.startDate}{edu.startDate && edu.endDate ? ` – ${edu.endDate}` : ''}
                  {edu.gpa ? ` · GPA: ${edu.gpa}` : ''}
                </span>
              </div>
              {edu.honors && <p className="cvp-honors">{edu.honors}</p>}
            </div>
          ))}
        </div>
      )}

      {/* Skills */}
      {(techSkills.length > 0 || softSkills.length > 0 || langs.length > 0) && (
        <div className="cvp-section">
          <div className="cvp-section-title">Skills</div>
          {techSkills.length > 0 && (
            <div className="cvp-skill-row">
              <span className="cvp-skill-cat">Technical:</span>
              <div className="cvp-tags">{techSkills.map((s, i) => <span key={i} className="cvp-tag">{s}</span>)}</div>
            </div>
          )}
          {softSkills.length > 0 && (
            <div className="cvp-skill-row">
              <span className="cvp-skill-cat">Soft Skills:</span>
              <div className="cvp-tags">{softSkills.map((s, i) => <span key={i} className="cvp-tag">{s}</span>)}</div>
            </div>
          )}
          {langs.length > 0 && (
            <div className="cvp-skill-row">
              <span className="cvp-skill-cat">Languages:</span>
              <div className="cvp-tags">{langs.map((s, i) => <span key={i} className="cvp-tag">{s}</span>)}</div>
            </div>
          )}
        </div>
      )}

      {/* Projects */}
      {projects.length > 0 && (
        <div className="cvp-section">
          <div className="cvp-section-title">Projects</div>
          {projects.map(p => (
            <div key={p.id} className="cvp-entry">
              <div className="cvp-entry-header">
                <span className="cvp-role">{p.name || 'Project Name'}</span>
                {p.url && <span className="cvp-date">{p.url}</span>}
              </div>
              {p.tech && <p className="cvp-honors">Stack: {p.tech}</p>}
              {p.desc && <p style={{ fontSize: '0.8rem', color: '#374940', marginTop: '0.2rem', lineHeight: 1.5 }}>{p.desc}</p>}
            </div>
          ))}
        </div>
      )}

      {/* Certifications */}
      {certifications.length > 0 && (
        <div className="cvp-section">
          <div className="cvp-section-title">Certifications</div>
          {certifications.map(c => (
            <div key={c.id} className="cvp-entry" style={{ marginBottom: '0.5rem' }}>
              <div className="cvp-entry-header">
                <div>
                  <span className="cvp-role">{c.name || 'Certification Name'}</span>
                  {c.issuer && <span className="cvp-company"> · {c.issuer}</span>}
                </div>
                <span className="cvp-date">{c.date}{c.credentialId ? ` · ID: ${c.credentialId}` : ''}</span>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

/* ─────────────────────────────────────────────
   MAIN COMPONENT
───────────────────────────────────────────── */
export default function CreateCV({ setActiveTab }) {
  const [cv, setCV]           = useState(INITIAL_CV);
  const [activeSection, setActiveSection] = useState('personal');
  const [previewMode, setPreviewMode]     = useState(false);
  const [saved, setSaved]     = useState(false);
  const printRef              = useRef();
  const fileInputRef          = useRef(null);

  const handlePhotoChange = (e) => {
    const file = e.target.files[0];
    if (file) {
      const reader = new FileReader();
      reader.onloadend = () => {
        setPersonal('photo', reader.result);
      };
      reader.readAsDataURL(file);
    }
  };

  /* ── Updaters ── */
  const setPersonal = useCallback((field, val) =>
    setCV(c => ({ ...c, personal: { ...c.personal, [field]: val } })), []);

  const setSkills = useCallback((field, val) =>
    setCV(c => ({ ...c, skills: { ...c.skills, [field]: val } })), []);

  /* ── Experience ── */
  const addExp    = () => setCV(c => ({ ...c, experience: [...c.experience, EMPTY_EXP()] }));
  const removeExp = id => setCV(c => ({ ...c, experience: c.experience.filter(e => e.id !== id) }));
  const updateExp = (id, field, val) =>
    setCV(c => ({ ...c, experience: c.experience.map(e => e.id === id ? { ...e, [field]: val } : e) }));
  const addBullet = id =>
    setCV(c => ({ ...c, experience: c.experience.map(e => e.id === id ? { ...e, bullets: [...e.bullets, ''] } : e) }));
  const updateBullet = (id, idx, val) =>
    setCV(c => ({ ...c, experience: c.experience.map(e => e.id === id ? { ...e, bullets: e.bullets.map((b, i) => i === idx ? val : b) } : e) }));
  const removeBullet = (id, idx) =>
    setCV(c => ({ ...c, experience: c.experience.map(e => e.id === id ? { ...e, bullets: e.bullets.filter((_, i) => i !== idx) } : e) }));

  /* ── Education ── */
  const addEdu    = () => setCV(c => ({ ...c, education: [...c.education, EMPTY_EDU()] }));
  const removeEdu = id => setCV(c => ({ ...c, education: c.education.filter(e => e.id !== id) }));
  const updateEdu = (id, field, val) =>
    setCV(c => ({ ...c, education: c.education.map(e => e.id === id ? { ...e, [field]: val } : e) }));

  /* ── Projects ── */
  const addProj    = () => setCV(c => ({ ...c, projects: [...c.projects, EMPTY_PROJ()] }));
  const removeProj = id => setCV(c => ({ ...c, projects: c.projects.filter(p => p.id !== id) }));
  const updateProj = (id, field, val) =>
    setCV(c => ({ ...c, projects: c.projects.map(p => p.id === id ? { ...p, [field]: val } : p) }));

  /* ── Certs ── */
  const addCert    = () => setCV(c => ({ ...c, certifications: [...c.certifications, EMPTY_CERT()] }));
  const removeCert = id => setCV(c => ({ ...c, certifications: c.certifications.filter(x => x.id !== id) }));
  const updateCert = (id, field, val) =>
    setCV(c => ({ ...c, certifications: c.certifications.map(x => x.id === id ? { ...x, [field]: val } : x) }));

  /* ── Download PDF ── */
  const handleDownload = () => {
    const style = document.createElement('style');
    style.id = 'cv-print-style';
    style.textContent = `
      @media print {
        body > *:not(#cv-print-root) { display: none !important; }
        #cv-print-root { display: block !important; }
        .cv-preview-doc { box-shadow: none !important; border: none !important; margin: 0 !important; max-width: 100% !important; }
        @page { margin: 1.5cm; size: A4; }
      }
    `;
    document.head.appendChild(style);

    const wrap = document.createElement('div');
    wrap.id = 'cv-print-root';
    wrap.style.cssText = 'display:none;position:fixed;inset:0;background:#fff;z-index:99999;padding:0;';
    wrap.innerHTML = document.getElementById('cv-print-area')?.outerHTML || '';
    document.body.appendChild(wrap);
    wrap.style.display = 'block';

    window.print();

    setTimeout(() => {
      document.body.removeChild(wrap);
      document.head.removeChild(style);
    }, 1000);
  };

  /* ── Use This CV in Analyzer ── */
  const handleAnalyze = () => {
    const text = buildPlainText(cv);
    if (setActiveTab) setActiveTab('analyzer', text);
  };

  const completedSections = (() => {
    let n = 0;
    if (cv.personal.name && cv.personal.email) n++;
    if (cv.personal.summary) n++;
    if (cv.experience.length > 0) n++;
    if (cv.education.length > 0) n++;
    if (cv.skills.technical) n++;
    return n;
  })();

  return (
    <div className="cv-builder">

      {/* ── Page Header ── */}
      <div className="page-header">
        <div>
          <div className="page-eyebrow">
            <FileText style={{ width: '0.75rem', height: '0.75rem' }} />
            CV Builder
          </div>
          <h1 className="page-title">Create Your CV</h1>
          <p className="page-subtitle">
            Fill in your details on the left and see your professional CV update live on the right.
          </p>
        </div>
        <div style={{ display: 'flex', gap: '0.75rem', flexWrap: 'wrap', alignItems: 'center' }}>
          <div className="cv-progress-pill">
            <CheckCircle style={{ width: '0.875rem', height: '0.875rem' }} />
            {completedSections} / 5 sections complete
          </div>
          <button
            className="btn btn-secondary btn-sm"
            onClick={() => setPreviewMode(m => !m)}
          >
            <Eye style={{ width: '0.875rem', height: '0.875rem' }} />
            {previewMode ? 'Edit Mode' : 'Full Preview'}
          </button>
          <button className="btn btn-primary btn-sm" onClick={handleDownload}>
            <Download style={{ width: '0.875rem', height: '0.875rem' }} />
            Download PDF
          </button>
        </div>
      </div>

      {/* ── Builder Layout ── */}
      <div className={`cv-layout${previewMode ? ' preview-only' : ''}`}>

        {/* LEFT: Form */}
        {!previewMode && (
          <div className="cv-form-col">

            {/* Section quick-nav */}
            <div className="cv-section-nav">
              {SECTIONS.map(({ id, label, icon: Icon }) => (
                <button
                  key={id}
                  className={`cv-section-nav-btn${activeSection === id ? ' active' : ''}`}
                  onClick={() => setActiveSection(id)}
                >
                  <Icon style={{ width: '0.8rem', height: '0.8rem' }} />
                  <span>{label}</span>
                </button>
              ))}
            </div>

            {/* ── Personal Info ── */}
            {activeSection === 'personal' && (
              <div className="cv-form-body">
                <CollapsibleSection title="Personal Info" icon={User}>
                  <div style={{ marginBottom: '1.5rem', display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
                    <label className="form-label">Profile Photo</label>
                    <input
                      type="file"
                      accept="image/*"
                      ref={fileInputRef}
                      onChange={handlePhotoChange}
                      style={{ display: 'none' }}
                    />
                    {cv.personal.photo ? (
                      <div className="cv-photo-preview-wrap">
                        <div className="cv-photo-thumbnail-container" onClick={() => fileInputRef.current?.click()} title="Change Photo">
                          <img src={cv.personal.photo} className="cv-photo-preview" alt="Profile" />
                          <div className="cv-photo-overlay">
                            <span>Change</span>
                          </div>
                        </div>
                        <div style={{ display: 'flex', gap: '0.5rem' }}>
                          <button type="button" className="btn btn-secondary btn-sm" onClick={() => fileInputRef.current?.click()}>
                            Change Photo
                          </button>
                          <button type="button" className="btn btn-ghost danger btn-sm" onClick={() => setPersonal('photo', '')}>
                            <Trash2 style={{ width: '0.875rem', height: '0.875rem' }} /> Remove
                          </button>
                        </div>
                      </div>
                    ) : (
                      <button type="button" className="cv-photo-upload-btn" onClick={() => fileInputRef.current?.click()}>
                        <Plus style={{ width: '1.25rem', height: '1.25rem' }} />
                        <span>Upload Photo</span>
                      </button>
                    )}
                  </div>
                  <div className="cv-grid-2">
                    <Field label="Full Name" required>
                      <input className="form-input" placeholder="e.g. Sarah Johnson"
                        value={cv.personal.name} onChange={e => setPersonal('name', e.target.value)} />
                    </Field>
                    <Field label="Job Title">
                      <input className="form-input" placeholder="e.g. Senior Software Engineer"
                        value={cv.personal.title} onChange={e => setPersonal('title', e.target.value)} />
                    </Field>
                    <Field label="Email" required>
                      <input className="form-input" type="email" placeholder="you@email.com"
                        value={cv.personal.email} onChange={e => setPersonal('email', e.target.value)} />
                    </Field>
                    <Field label="Phone">
                      <input className="form-input" placeholder="+1 (555) 000-0000"
                        value={cv.personal.phone} onChange={e => setPersonal('phone', e.target.value)} />
                    </Field>
                    <Field label="Location">
                      <input className="form-input" placeholder="City, Country"
                        value={cv.personal.location} onChange={e => setPersonal('location', e.target.value)} />
                    </Field>
                    <Field label="LinkedIn">
                      <input className="form-input" placeholder="linkedin.com/in/username"
                        value={cv.personal.linkedin} onChange={e => setPersonal('linkedin', e.target.value)} />
                    </Field>
                    <Field label="Website / Portfolio">
                      <input className="form-input" placeholder="yourportfolio.com"
                        value={cv.personal.website} onChange={e => setPersonal('website', e.target.value)} />
                    </Field>
                  </div>
                </CollapsibleSection>

                <CollapsibleSection title="Professional Summary" icon={AlignLeft}>
                  <Field label="Summary">
                    <textarea className="form-input form-textarea" style={{ minHeight: '7rem' }}
                      placeholder="Write 2–4 sentences highlighting your experience, key skills, and career goals…"
                      value={cv.personal.summary}
                      onChange={e => setPersonal('summary', e.target.value)} />
                  </Field>
                  <p className="cv-hint">💡 Tip: Mention years of experience, top 2–3 skills, and a specific achievement.</p>
                </CollapsibleSection>
              </div>
            )}

            {/* ── Experience ── */}
            {activeSection === 'experience' && (
              <div className="cv-form-body">
                {cv.experience.length === 0 && (
                  <div className="cv-empty-prompt">
                    <Briefcase style={{ width: '2rem', height: '2rem', color: 'var(--teal)', opacity: 0.5 }} />
                    <p>No experience added yet.</p>
                    <p style={{ fontSize: '0.8rem', color: 'var(--text-l)' }}>Add your work history below.</p>
                  </div>
                )}
                {cv.experience.map((exp, idx) => (
                  <CollapsibleSection
                    key={exp.id}
                    title={exp.role || exp.company || `Experience ${idx + 1}`}
                    icon={Briefcase}
                    defaultOpen={idx === cv.experience.length - 1}
                  >
                    <div className="cv-entry-card">
                      <div className="cv-grid-2">
                        <Field label="Job Title" required>
                          <input className="form-input" placeholder="Software Engineer"
                            value={exp.role} onChange={e => updateExp(exp.id, 'role', e.target.value)} />
                        </Field>
                        <Field label="Company" required>
                          <input className="form-input" placeholder="Google Inc."
                            value={exp.company} onChange={e => updateExp(exp.id, 'company', e.target.value)} />
                        </Field>
                        <Field label="Location">
                          <input className="form-input" placeholder="Remote / New York, NY"
                            value={exp.location} onChange={e => updateExp(exp.id, 'location', e.target.value)} />
                        </Field>
                        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.625rem' }}>
                          <Field label="Start Date">
                            <input className="form-input" placeholder="Jan 2022"
                              value={exp.startDate} onChange={e => updateExp(exp.id, 'startDate', e.target.value)} />
                          </Field>
                          <Field label="End Date">
                            <input className="form-input" placeholder="Present"
                              disabled={exp.current}
                              value={exp.current ? 'Present' : exp.endDate}
                              onChange={e => updateExp(exp.id, 'endDate', e.target.value)} />
                          </Field>
                        </div>
                      </div>
                      <label className="cv-checkbox-row">
                        <input type="checkbox" checked={exp.current}
                          onChange={e => updateExp(exp.id, 'current', e.target.checked)} />
                        <span>I currently work here</span>
                      </label>

                      <div className="cv-bullets-section">
                        <label className="form-label" style={{ marginBottom: '0.5rem' }}>Bullet Points</label>
                        {exp.bullets.map((b, bi) => (
                          <div key={bi} className="cv-bullet-row">
                            <span className="cv-bullet-dot">•</span>
                            <input
                              className="form-input"
                              placeholder="Describe an achievement with a result metric…"
                              value={b}
                              onChange={e => updateBullet(exp.id, bi, e.target.value)}
                            />
                            {exp.bullets.length > 1 && (
                              <button className="cv-icon-btn danger" onClick={() => removeBullet(exp.id, bi)}>
                                <Trash2 style={{ width: '0.875rem', height: '0.875rem' }} />
                              </button>
                            )}
                          </div>
                        ))}
                        <button className="cv-add-bullet-btn" onClick={() => addBullet(exp.id)}>
                          <Plus style={{ width: '0.75rem', height: '0.75rem' }} /> Add Bullet
                        </button>
                      </div>

                      <button className="cv-remove-btn" onClick={() => removeExp(exp.id)}>
                        <Trash2 style={{ width: '0.75rem', height: '0.75rem' }} /> Remove this experience
                      </button>
                    </div>
                  </CollapsibleSection>
                ))}
                <button className="cv-add-btn" onClick={addExp}>
                  <Plus style={{ width: '0.875rem', height: '0.875rem' }} />
                  Add Work Experience
                </button>
              </div>
            )}

            {/* ── Education ── */}
            {activeSection === 'education' && (
              <div className="cv-form-body">
                {cv.education.length === 0 && (
                  <div className="cv-empty-prompt">
                    <GraduationCap style={{ width: '2rem', height: '2rem', color: 'var(--teal)', opacity: 0.5 }} />
                    <p>No education added yet.</p>
                  </div>
                )}
                {cv.education.map((edu, idx) => (
                  <CollapsibleSection
                    key={edu.id}
                    title={edu.institution || edu.degree || `Education ${idx + 1}`}
                    icon={GraduationCap}
                    defaultOpen={idx === cv.education.length - 1}
                  >
                    <div className="cv-entry-card">
                      <div className="cv-grid-2">
                        <Field label="Institution" required>
                          <input className="form-input" placeholder="MIT"
                            value={edu.institution} onChange={e => updateEdu(edu.id, 'institution', e.target.value)} />
                        </Field>
                        <Field label="Degree">
                          <input className="form-input" placeholder="Bachelor of Science"
                            value={edu.degree} onChange={e => updateEdu(edu.id, 'degree', e.target.value)} />
                        </Field>
                        <Field label="Field of Study">
                          <input className="form-input" placeholder="Computer Science"
                            value={edu.field} onChange={e => updateEdu(edu.id, 'field', e.target.value)} />
                        </Field>
                        <Field label="GPA">
                          <input className="form-input" placeholder="3.9 / 4.0"
                            value={edu.gpa} onChange={e => updateEdu(edu.id, 'gpa', e.target.value)} />
                        </Field>
                        <Field label="Start Date">
                          <input className="form-input" placeholder="Sep 2019"
                            value={edu.startDate} onChange={e => updateEdu(edu.id, 'startDate', e.target.value)} />
                        </Field>
                        <Field label="End Date">
                          <input className="form-input" placeholder="May 2023"
                            value={edu.endDate} onChange={e => updateEdu(edu.id, 'endDate', e.target.value)} />
                        </Field>
                      </div>
                      <Field label="Honors / Achievements">
                        <input className="form-input" placeholder="Dean's List, Summa Cum Laude…"
                          value={edu.honors} onChange={e => updateEdu(edu.id, 'honors', e.target.value)} />
                      </Field>
                      <button className="cv-remove-btn" onClick={() => removeEdu(edu.id)}>
                        <Trash2 style={{ width: '0.75rem', height: '0.75rem' }} /> Remove
                      </button>
                    </div>
                  </CollapsibleSection>
                ))}
                <button className="cv-add-btn" onClick={addEdu}>
                  <Plus style={{ width: '0.875rem', height: '0.875rem' }} />
                  Add Education
                </button>
              </div>
            )}

            {/* ── Skills ── */}
            {activeSection === 'skills' && (
              <div className="cv-form-body">
                <CollapsibleSection title="Skills" icon={Wrench}>
                  <Field label="Technical Skills">
                    <textarea className="form-input form-textarea" style={{ minHeight: '5rem' }}
                      placeholder="React, Node.js, Python, AWS, Docker, PostgreSQL…  (comma-separated)"
                      value={cv.skills.technical}
                      onChange={e => setSkills('technical', e.target.value)} />
                  </Field>
                  <Field label="Soft Skills">
                    <textarea className="form-input form-textarea" style={{ minHeight: '4rem' }}
                      placeholder="Leadership, Communication, Problem Solving…  (comma-separated)"
                      value={cv.skills.soft}
                      onChange={e => setSkills('soft', e.target.value)} />
                  </Field>
                  <Field label="Languages">
                    <input className="form-input" placeholder="English (Native), Urdu (Native), French (B2)…"
                      value={cv.skills.languages}
                      onChange={e => setSkills('languages', e.target.value)} />
                  </Field>
                  <p className="cv-hint">💡 Tip: Separate each skill with a comma. They'll appear as neat tags in your CV.</p>
                </CollapsibleSection>
              </div>
            )}

            {/* ── Projects ── */}
            {activeSection === 'projects' && (
              <div className="cv-form-body">
                {cv.projects.length === 0 && (
                  <div className="cv-empty-prompt">
                    <FolderOpen style={{ width: '2rem', height: '2rem', color: 'var(--teal)', opacity: 0.5 }} />
                    <p>No projects added yet.</p>
                  </div>
                )}
                {cv.projects.map((p, idx) => (
                  <CollapsibleSection
                    key={p.id}
                    title={p.name || `Project ${idx + 1}`}
                    icon={FolderOpen}
                    defaultOpen={idx === cv.projects.length - 1}
                  >
                    <div className="cv-entry-card">
                      <div className="cv-grid-2">
                        <Field label="Project Name" required>
                          <input className="form-input" placeholder="E-commerce Platform"
                            value={p.name} onChange={e => updateProj(p.id, 'name', e.target.value)} />
                        </Field>
                        <Field label="Tech Stack">
                          <input className="form-input" placeholder="React, FastAPI, PostgreSQL"
                            value={p.tech} onChange={e => updateProj(p.id, 'tech', e.target.value)} />
                        </Field>
                        <Field label="URL / GitHub">
                          <input className="form-input" placeholder="github.com/you/project"
                            value={p.url} onChange={e => updateProj(p.id, 'url', e.target.value)} />
                        </Field>
                      </div>
                      <Field label="Description">
                        <textarea className="form-input form-textarea" style={{ minHeight: '5rem' }}
                          placeholder="Describe what you built, the problem it solved, and key metrics…"
                          value={p.desc} onChange={e => updateProj(p.id, 'desc', e.target.value)} />
                      </Field>
                      <button className="cv-remove-btn" onClick={() => removeProj(p.id)}>
                        <Trash2 style={{ width: '0.75rem', height: '0.75rem' }} /> Remove
                      </button>
                    </div>
                  </CollapsibleSection>
                ))}
                <button className="cv-add-btn" onClick={addProj}>
                  <Plus style={{ width: '0.875rem', height: '0.875rem' }} /> Add Project
                </button>
              </div>
            )}

            {/* ── Certifications ── */}
            {activeSection === 'certifications' && (
              <div className="cv-form-body">
                {cv.certifications.length === 0 && (
                  <div className="cv-empty-prompt">
                    <Award style={{ width: '2rem', height: '2rem', color: 'var(--teal)', opacity: 0.5 }} />
                    <p>No certifications added yet.</p>
                  </div>
                )}
                {cv.certifications.map((c, idx) => (
                  <CollapsibleSection
                    key={c.id}
                    title={c.name || `Certification ${idx + 1}`}
                    icon={Award}
                    defaultOpen={idx === cv.certifications.length - 1}
                  >
                    <div className="cv-entry-card">
                      <div className="cv-grid-2">
                        <Field label="Certificate Name" required>
                          <input className="form-input" placeholder="AWS Solutions Architect"
                            value={c.name} onChange={e => updateCert(c.id, 'name', e.target.value)} />
                        </Field>
                        <Field label="Issuing Organisation">
                          <input className="form-input" placeholder="Amazon Web Services"
                            value={c.issuer} onChange={e => updateCert(c.id, 'issuer', e.target.value)} />
                        </Field>
                        <Field label="Issue Date">
                          <input className="form-input" placeholder="March 2024"
                            value={c.date} onChange={e => updateCert(c.id, 'date', e.target.value)} />
                        </Field>
                        <Field label="Credential ID">
                          <input className="form-input" placeholder="ABC-12345"
                            value={c.credentialId} onChange={e => updateCert(c.id, 'credentialId', e.target.value)} />
                        </Field>
                      </div>
                      <button className="cv-remove-btn" onClick={() => removeCert(c.id)}>
                        <Trash2 style={{ width: '0.75rem', height: '0.75rem' }} /> Remove
                      </button>
                    </div>
                  </CollapsibleSection>
                ))}
                <button className="cv-add-btn" onClick={addCert}>
                  <Plus style={{ width: '0.875rem', height: '0.875rem' }} /> Add Certification
                </button>
              </div>
            )}

            {/* Bottom action bar */}
            <div className="cv-form-actions">
              <button className="btn btn-ghost btn-sm" style={{ color: 'var(--text-m)', borderColor: 'var(--border)' }}
                onClick={() => { if (window.confirm('Clear all CV data?')) setCV(INITIAL_CV); }}>
                Clear All
              </button>
              <button className="btn btn-secondary btn-sm" onClick={handleAnalyze}>
                <Sparkles style={{ width: '0.875rem', height: '0.875rem' }} />
                Analyse This CV
              </button>
              <button className="btn btn-primary btn-sm" onClick={handleDownload}>
                <Download style={{ width: '0.875rem', height: '0.875rem' }} />
                Download PDF
              </button>
            </div>
          </div>
        )}

        {/* RIGHT: Live Preview */}
        <div className={`cv-preview-col${previewMode ? ' full-width' : ''}`}>
          <div className="cv-preview-header">
            <span className="cv-preview-label">
              <Eye style={{ width: '0.75rem', height: '0.75rem' }} /> Live Preview
            </span>
            <div style={{ display: 'flex', gap: '0.5rem' }}>
              <button className="btn btn-primary btn-sm" onClick={handleDownload}>
                <Download style={{ width: '0.75rem', height: '0.75rem' }} /> PDF
              </button>
            </div>
          </div>
          <div className="cv-preview-scroll" ref={printRef}>
            <CVPreview cv={cv} />
          </div>
        </div>

      </div>
    </div>
  );
}

/* ── Plain text export for analyzer ── */
function buildPlainText(cv) {
  const { personal, experience, education, skills, projects, certifications } = cv;
  let t = '';
  if (personal.name)    t += `${personal.name}\n`;
  if (personal.title)   t += `${personal.title}\n`;
  if (personal.email)   t += `Email: ${personal.email}\n`;
  if (personal.phone)   t += `Phone: ${personal.phone}\n`;
  if (personal.location)t += `Location: ${personal.location}\n`;
  if (personal.linkedin)t += `LinkedIn: ${personal.linkedin}\n`;
  if (personal.website) t += `Website: ${personal.website}\n`;
  if (personal.summary) t += `\nSUMMARY\n${personal.summary}\n`;

  if (experience.length) {
    t += '\nEXPERIENCE\n';
    experience.forEach(e => {
      t += `${e.role} at ${e.company} | ${e.startDate} – ${e.current ? 'Present' : e.endDate}\n`;
      e.bullets.filter(Boolean).forEach(b => t += `• ${b}\n`);
    });
  }
  if (education.length) {
    t += '\nEDUCATION\n';
    education.forEach(e => {
      t += `${e.degree} in ${e.field} — ${e.institution} | ${e.startDate} – ${e.endDate}\n`;
      if (e.gpa)    t += `GPA: ${e.gpa}\n`;
      if (e.honors) t += `${e.honors}\n`;
    });
  }
  if (skills.technical) t += `\nTECHNICAL SKILLS\n${skills.technical}\n`;
  if (skills.soft)      t += `\nSOFT SKILLS\n${skills.soft}\n`;
  if (skills.languages) t += `\nLANGUAGES\n${skills.languages}\n`;

  if (projects.length) {
    t += '\nPROJECTS\n';
    projects.forEach(p => {
      t += `${p.name} | ${p.tech}\n${p.desc}\n`;
    });
  }
  if (certifications.length) {
    t += '\nCERTIFICATIONS\n';
    certifications.forEach(c => {
      t += `${c.name} — ${c.issuer} (${c.date})\n`;
    });
  }
  return t;
}
