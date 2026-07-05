class SampleProfile {
  final String title;
  final String resume;
  final String jobDescription;

  const SampleProfile({
    required this.title,
    required this.resume,
    required this.jobDescription,
  });
}

const Map<String, SampleProfile> samples = {
  'softwareEngineer': SampleProfile(
    title: "Software Engineer (Web/Full-Stack)",
    resume: """Alex Rivera
alex.rivera@email.com | (555) 019-2834 | Seattle, WA | github.com/alexrivera

SUMMARY
Motivated Software Engineer with 3 years of experience in front-end and back-end web development. Experienced in building pages, writing JavaScript, and working with databases. Good team player looking to join a high-performing engineering group.

EXPERIENCE
Software Developer | TechSolutions Inc. | Jan 2024 - Present
- Responsible for maintaining code quality in the company's main web app.
- Worked with React and CSS to update UI pages based on wireframes.
- Helped build a new dashboard page for client tracking metrics.
- Did database query optimization to improve load times.
- Fixed front-end and back-end bugs reported by users in Jira.
- Participated in daily standups and weekly team meetings.

Junior Programmer | DevCorp | Jun 2023 - Dec 2023
- Assisted in writing HTML, CSS, and basic JavaScript code for marketing landing pages.
- Worked on integrating REST APIs with front-end pages.
- Handled simple SQL database tables and wrote updates.
- Checked code for syntax errors and fixed layout bugs.

EDUCATION
B.S. in Computer Science | State University | Graduated 2023

SKILLS
JavaScript, React, HTML, CSS, Node.js, SQL, Git, Jira, Teamwork""",
    jobDescription: """Senior Full-Stack Engineer (React & Cloud)

We are looking for a Senior Full-Stack Engineer to drive the development of our customer-facing SaaS applications. You will design, build, and optimize high-throughput web applications using modern web technologies.

Requirements:
- 5+ years of software development experience.
- Deep expertise in React, TypeScript, and Node.js.
- Strong experience with cloud platforms, specifically AWS (Lambda, ECS, RDS).
- Hands-on experience with containerization (Docker, Kubernetes).
- Strong track record of optimizing database performance in PostgreSQL.
- Experience setting up CI/CD pipelines (GitHub Actions, Jenkins).
- Solid understanding of software architecture, microservices, and system design.
- Proven ability to write high-impact, clean, and testable code.
- Strong communication skills and leadership experience.""",
  ),
  'productManager': SampleProfile(
    title: "Product Manager (SaaS/B2B)",
    resume: """Jordan Chen
jordan.chen@email.com | (555) 482-1903 | Austin, TX

PROFESSIONAL SUMMARY
Product Manager with experience in managing SaaS software projects. Skilled at working with designers, developers, and marketing to release software updates. Able to write product requirements and define roadmap items.

PROFESSIONAL EXPERIENCE
Product Manager | CloudScale Software | Sep 2024 - Present
- Managed the lifecycle of two major SaaS product features.
- Responsible for writing Product Requirement Documents (PRDs) for engineering teams.
- Collaborated with UX designers to build user wireframes and flows.
- Held agile ceremonies, including sprint planning, retrospectives, and standups.
- Answered questions from customers and resolved feature requests.
- Tracked project progress and reported updates to senior management.

Associate Product Manager | BizTools Inc | Jul 2023 - Aug 2024
- Assisted the product team in defining the feature backlog.
- Gathered feedback from customers to identify product improvement areas.
- Worked with developers to make sure releases went out on schedule.
- Set up Jira boards to track development progress.

EDUCATION
B.A. in Business Administration | University of Texas | 2023

SKILLS
Agile, Scrum, Jira, Product Roadmap, PRDs, UX Wireframes, Market Research, Communication""",
    jobDescription: """Lead Product Manager - Core Platform

We are seeking a metrics-driven Lead Product Manager to own the strategy and execution of our core B2B platform. In this role, you will define the roadmap, drive user acquisition, and optimize activation metrics.

Qualifications:
- 4+ years of product management experience, preferably in a B2B SaaS environment.
- Strong analytical skills: experience using SQL, Tableau, and Mixpanel to drive decisions.
- Proven history of driving business growth (conversion rates, revenue, or active users) with quantifiable results.
- Experience conducting A/B testing and user research to validate hypotheses.
- Deep understanding of agile product development methodologies.
- Experience with APIs, developer tools, or database architectures.
- Outstanding communication skills and experience presenting to executive stakeholders.""",
  ),
  'dataAnalyst': SampleProfile(
    title: "Data Analyst (BI/Analytics)",
    resume: """Taylor Smith
taylor.smith@email.com | (555) 832-7741 | Chicago, IL

SUMMARY
Data Analyst with 2 years of experience. Skilled in querying databases, compiling reports, and building dashboards. Looking for an analytical role to help companies make data-driven business decisions.

EXPERIENCE
Data Analyst | RetailGenius Corp | Feb 2024 - Present
- Created retail performance dashboards in Power BI.
- Wrote SQL queries to extract sales data for marketing teams.
- Maintained weekly spreadsheets with performance metrics.
- Responsible for clean database imports from external vendors.
- Worked with Excel to clean and filter raw data.
- Prepared slide presentations for monthly department syncs.

Data Intern | FinanceEdge | Sep 2023 - Jan 2024
- Supported senior analysts by running SQL scripts and exporting csv files.
- Cleaned client transaction records to remove duplicates.
- Gathered industry statistics for research briefs.

EDUCATION
B.S. in Statistics | DePaul University | 2023

SKILLS
SQL, Excel, Power BI, Tableau, Data Cleaning, Reports, Slides, Communication""",
    jobDescription: """Senior Business Intelligence Analyst

We are hiring a Senior Business Intelligence Analyst to convert raw data into actionable insights for our leadership. You will architect data pipelines, create executive dashboards, and conduct statistical analysis.

What we look for:
- 3+ years of experience in data analytics or business intelligence.
- Expert-level SQL (window functions, query tuning, CTEs).
- Strong proficiency in Python (Pandas, NumPy, Scikit-learn) or R.
- Extensive experience designing dashboards in Tableau or Power BI.
- Experience with cloud data warehouses like Snowflake, BigQuery, or Redshift.
- Ability to perform complex cohort analysis, customer churn modeling, and predictive analytics.
- Strong presentation skills; ability to tell a compelling story with data to C-level executives.""",
  ),
};
