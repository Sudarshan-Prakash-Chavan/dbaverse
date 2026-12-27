
import { useEffect, useMemo, useState } from "react";
import type { ReactNode } from "react";
import {
  Activity, ArrowRight, ArrowUpRight, Award, BookOpen, Boxes,
  BriefcaseBusiness, CheckCircle2, ChevronDown, Cloud, Code2,
  Database, FileText, GraduationCap, LayoutDashboard, LifeBuoy,
  LogIn, Menu, MessageSquare, Network, Search, Settings,
  ShieldCheck, Sparkles, Target, Terminal, Trophy, UserCircle,
  X, Zap
} from "lucide-react";
import type { LucideIcon } from "lucide-react";
import { isSupabaseConfigured, supabase } from "./lib/supabase";

type Page =
  | "dashboard" | "learning" | "databases" | "cloud"
  | "architecture" | "migration" | "operations" | "incidents"
  | "blogs" | "labs" | "interviews" | "profile" | "feedback";

type NavItem = {
  id: Page;
  label: string;
  icon: LucideIcon;
};

const navigation: { heading: string; items: NavItem[] }[] = [
  {
    heading: "WORKSPACE",
    items: [
      { id: "dashboard", label: "Dashboard", icon: LayoutDashboard },
      { id: "learning", label: "Learning paths", icon: GraduationCap }
    ]
  },
  {
    heading: "DATABASE KNOWLEDGE",
    items: [
      { id: "databases", label: "Database systems", icon: Database },
      { id: "cloud", label: "Cloud platforms", icon: Cloud },
      { id: "architecture", label: "Architecture explorer", icon: Network },
      { id: "migration", label: "Migration academy", icon: Boxes }
    ]
  },
  {
    heading: "REAL-WORLD DBA",
    items: [
      { id: "operations", label: "DBA operations", icon: Activity },
      { id: "incidents", label: "Troubleshooting", icon: LifeBuoy },
      { id: "labs", label: "Interactive labs", icon: Terminal }
    ]
  },
  {
    heading: "GROWTH",
    items: [
      { id: "blogs", label: "Technical blogs", icon: FileText },
      { id: "interviews", label: "Interview preparation", icon: Trophy },
      { id: "profile", label: "My profile", icon: UserCircle },
      { id: "feedback", label: "Feedback", icon: MessageSquare }
    ]
  }
];

const databaseItems = [
  {
    name: "PostgreSQL",
    category: "Open source",
    description: "Relational database internals, administration, tuning, replication and high availability.",
    color: "blue"
  },
  {
    name: "MySQL",
    category: "Open source",
    description: "MySQL architecture, InnoDB, replication, backup, recovery and performance.",
    color: "orange"
  },
  {
    name: "Microsoft SQL Server",
    category: "Enterprise",
    description: "SQL Server engine, Always On, indexing, backup, recovery and administration.",
    color: "purple"
  },
  {
    name: "Oracle Database",
    category: "Enterprise",
    description: "Oracle architecture, RMAN, RAC, Data Guard, ASM and performance tuning.",
    color: "red"
  }
];

const cloudItems = [
  {
    name: "Amazon Web Services",
    short: "AWS",
    description: "RDS, Aurora, DMS, EC2 and database infrastructure.",
    color: "orange"
  },
  {
    name: "Microsoft Azure",
    short: "AZ",
    description: "Azure SQL, PostgreSQL Flexible Server, monitoring and migration.",
    color: "blue"
  },
  {
    name: "Oracle Cloud Infrastructure",
    short: "OCI",
    description: "Autonomous Database, Base Database Service and OCI migration.",
    color: "red"
  },
  {
    name: "Google Cloud Platform",
    short: "GCP",
    description: "Cloud SQL, AlloyDB, Database Migration Service and Datastream.",
    color: "green"
  }
];

const learningTopics = [
  {
    title: "Database fundamentals",
    detail: "Start with database concepts, SQL, storage and relational design.",
    level: "Beginner",
    icon: Database
  },
  {
    title: "Database administration",
    detail: "Learn backups, recovery, security, monitoring and daily DBA work.",
    level: "Intermediate",
    icon: Settings
  },
  {
    title: "Performance engineering",
    detail: "Investigate query plans, indexing, waits and bottlenecks.",
    level: "Advanced",
    icon: Zap
  },
  {
    title: "Cloud database engineering",
    detail: "Understand managed database services and cloud operations.",
    level: "Advanced",
    icon: Cloud
  },
  {
    title: "Database migration",
    detail: "Plan, assess, migrate, validate and cut over production databases.",
    level: "Advanced",
    icon: Network
  },
  {
    title: "Production troubleshooting",
    detail: "Build a systematic approach to diagnose real incidents.",
    level: "All levels",
    icon: LifeBuoy
  }
];

const operations = [
  {
    title: "Daily DBA checklist",
    detail: "Review availability, failed jobs, backups, alerts and capacity.",
    tag: "Daily"
  },
  {
    title: "Weekly database health check",
    detail: "Review performance trends, storage, replication and maintenance.",
    tag: "Weekly"
  },
  {
    title: "Monthly maintenance",
    detail: "Review patching, access, recovery readiness and capacity plans.",
    tag: "Monthly"
  },
  {
    title: "Backup and recovery validation",
    detail: "Verify backup completion and periodically test restore procedures.",
    tag: "Critical"
  }
];

const incidents = [
  {
    code: "PG-CONN-001",
    title: "PostgreSQL connection exhaustion",
    system: "PostgreSQL",
    severity: "High",
    detail: "Investigate connection usage, application pools, idle sessions and connection limits."
  },
  {
    code: "DB-PERF-001",
    title: "Slow database queries",
    system: "Multi-platform",
    severity: "High",
    detail: "Inspect query plans, waits, indexes, statistics and workload patterns."
  },
  {
    code: "DB-REPL-001",
    title: "Replication lag",
    system: "Multi-platform",
    severity: "Medium",
    detail: "Check replica health, network delays, long-running transactions and apply queues."
  },
  {
    code: "DB-BKP-001",
    title: "Backup job failure",
    system: "Multi-platform",
    severity: "High",
    detail: "Inspect job history, storage capacity, permissions and backup logs."
  }
];

const migrationSteps = [
  "Discovery and inventory",
  "Compatibility assessment",
  "Target architecture design",
  "Migration strategy selection",
  "Schema and data preparation",
  "Initial data load",
  "Change data capture and synchronization",
  "Testing and validation",
  "Cutover planning",
  "Production cutover",
  "Post-migration optimization"
];

const interviewTopics = [
  "Database fundamentals and SQL",
  "Backup, recovery and disaster recovery",
  "High availability and replication",
  "Performance tuning and query plans",
  "Cloud database services",
  "Migration strategy and cutover",
  "Production incident scenarios"
];

const pageTitles: Record<Page, string> = {
  dashboard: "Your DBA workspace",
  learning: "Learning paths",
  databases: "Database systems",
  cloud: "Cloud platforms",
  architecture: "Architecture explorer",
  migration: "Migration academy",
  operations: "DBA operations",
  incidents: "Production troubleshooting",
  blogs: "Technical blogs",
  labs: "Interactive labs",
  interviews: "Interview preparation",
  profile: "My profile",
  feedback: "Share feedback"
};

function App() {
  const [page, setPage] = useState<Page>("dashboard");
  const [mobileMenu, setMobileMenu] = useState(false);
  const [search, setSearch] = useState("");
  const [userEmail, setUserEmail] = useState("");
  const [emailInput, setEmailInput] = useState("");
  const [authMessage, setAuthMessage] = useState("");
  const [authBusy, setAuthBusy] = useState(false);
  const [feedbackMessage, setFeedbackMessage] = useState("");
  const [feedbackCategory, setFeedbackCategory] = useState("General");
  const [feedbackRating, setFeedbackRating] = useState(5);
  const [feedbackStatus, setFeedbackStatus] = useState("");
  const [expanded, setExpanded] = useState<string | null>(null);

  useEffect(() => {
    if (!supabase) return;

    supabase.auth.getSession().then(({ data }) => {
      setUserEmail(data.session?.user.email ?? "");
    });

    const { data } = supabase.auth.onAuthStateChange(
      (_event, session) => {
        setUserEmail(session?.user.email ?? "");
      }
    );

    return () => data.subscription.unsubscribe();
  }, []);

  const filteredLearning = useMemo(
    () =>
      learningTopics.filter(item =>
        `${item.title} ${item.detail} ${item.level}`
          .toLowerCase()
          .includes(search.toLowerCase())
      ),
    [search]
  );

  function navigate(next: Page) {
    setPage(next);
    setMobileMenu(false);
    setSearch("");
    setExpanded(null);
    window.scrollTo({ top: 0, behavior: "smooth" });
  }

  async function signIn() {
    if (!supabase) {
      setAuthMessage(
        "Supabase is not configured yet. Add your project environment variables first."
      );
      return;
    }

    if (!emailInput.includes("@")) {
      setAuthMessage("Enter a valid email address.");
      return;
    }

    setAuthBusy(true);
    setAuthMessage("");

    const { error } = await supabase.auth.signInWithOtp({
      email: emailInput.trim(),
      options: {
        emailRedirectTo: window.location.origin
      }
    });

    setAuthBusy(false);

    setAuthMessage(
      error
        ? error.message
        : "Check your email for the secure sign-in link."
    );
  }

  async function signOut() {
    if (!supabase) return;

    const { error } = await supabase.auth.signOut();

    if (error) {
      setAuthMessage(error.message);
      return;
    }

    setAuthMessage("You have signed out.");
  }

  async function submitFeedback() {
    if (!supabase) {
      setFeedbackStatus("Connect Supabase before submitting feedback.");
      return;
    }

    if (feedbackMessage.trim().length < 5) {
      setFeedbackStatus("Please enter at least 5 characters.");
      return;
    }

    setFeedbackStatus("Submitting...");

    const { error } = await supabase.rpc("submit_feedback", {
      p_message: feedbackMessage.trim(),
      p_rating: feedbackRating,
      p_category: feedbackCategory,
      p_page_path: `/${page}`
    });

    if (error) {
      setFeedbackStatus(`Could not submit: ${error.message}`);
      return;
    }

    setFeedbackMessage("");
    setFeedbackStatus("Thank you! Your feedback has been submitted.");
  }

  function renderHeader() {
    return (
      <header className="topbar">
        <button
          className="mobile-menu-button"
          onClick={() => setMobileMenu(!mobileMenu)}
          aria-label="Toggle navigation"
        >
          {mobileMenu ? <X size={21} /> : <Menu size={21} />}
        </button>

        <div className="breadcrumb">
          <span>DBAverse</span>
          <span className="breadcrumb-divider">/</span>
          <strong>{pageTitles[page]}</strong>
        </div>

        <div className="topbar-actions">
          <div className="connection-indicator">
            <span className={`status-dot ${isSupabaseConfigured ? "online" : "offline"}`} />
            <span>{isSupabaseConfigured ? "Connected" : "Setup required"}</span>
          </div>

          <button
            className="icon-button"
            title="Search learning topics"
            onClick={() =>
              navigate("learning")
            }
          >
            <Search size={18} />
          </button>

          <button
            className="avatar-button"
            onClick={() => navigate("profile")}
            title="My profile"
          >
            <UserCircle size={20} />
          </button>
        </div>
      </header>
    );
  }

  function renderDashboard() {
    return (
      <>
        <section className="hero-panel">
          <div className="hero-content">
            <div className="eyebrow">
              <Sparkles size={14} />
              YOUR DATABASE LEARNING UNIVERSE
            </div>

            <h1>
              Become the DBA
              <br />
              <span>who solves the hard problems.</span>
            </h1>

            <p>
              Build real-world database and cloud skills. Learn architecture,
              migration, operations and production troubleshooting in one place.
            </p>

            <div className="hero-actions">
              <button className="primary-button" onClick={() => navigate("learning")}>
                Explore learning paths <ArrowRight size={17} />
              </button>

              <button className="secondary-button" onClick={() => navigate("incidents")}>
                Explore real incidents
              </button>
            </div>
          </div>

          <div className="hero-art">
            <div className="orbit orbit-one" />
            <div className="orbit orbit-two" />
            <div className="hero-core"><Database size={46} /></div>
            <div className="orbit-node node-one"><Cloud size={21} /></div>
            <div className="orbit-node node-two"><ShieldCheck size={21} /></div>
            <div className="orbit-node node-three"><Activity size={21} /></div>
            <div className="orbit-node node-four"><Code2 size={21} /></div>
          </div>
        </section>

        <div className="section-heading">
          <div>
            <span className="section-kicker">YOUR LEARNING ENVIRONMENT</span>
            <h2>Explore DBAverse</h2>
          </div>
          <span className="muted-text">Choose where to begin</span>
        </div>

        <div className="stats-grid">
          <StatCard icon={Database} value="4" label="Database systems" tone="blue" />
          <StatCard icon={Cloud} value="4" label="Cloud providers" tone="teal" />
          <StatCard icon={Network} value="11" label="Migration stages" tone="purple" />
          <StatCard icon={LifeBuoy} value="Real" label="Production scenarios" tone="orange" />
        </div>

        <div className="feature-grid">
          <FeatureCard icon={GraduationCap} title="Structured learning" detail="Follow guided paths from fundamentals to advanced DBA engineering." onClick={() => navigate("learning")} />
          <FeatureCard icon={Database} title="Database systems" detail="Explore PostgreSQL, MySQL, SQL Server and Oracle." onClick={() => navigate("databases")} />
          <FeatureCard icon={Cloud} title="Cloud ecosystem" detail="Understand AWS, Azure, OCI and Google Cloud database services." onClick={() => navigate("cloud")} />
          <FeatureCard icon={Network} title="Migration academy" detail="Learn migration planning, execution, validation and cutover." onClick={() => navigate("migration")} />
          <FeatureCard icon={Activity} title="DBA operations" detail="Use practical daily, weekly and monthly operational checklists." onClick={() => navigate("operations")} />
          <FeatureCard icon={LifeBuoy} title="Incident room" detail="Learn structured diagnosis and resolution of production issues." onClick={() => navigate("incidents")} />
        </div>

        <section className="bottom-callout">
          <div className="callout-icon"><Target size={24} /></div>
          <div>
            <h3>Learn by solving real problems</h3>
            <p>Don't just memorize commands. Understand symptoms, evidence, root causes and safe fixes.</p>
          </div>
          <button className="text-button" onClick={() => navigate("incidents")}>
            Open incident room <ArrowUpRight size={16} />
          </button>
        </section>
      </>
    );
  }

  function renderLearning() {
    return (
      <>
        <PageIntro
          kicker="BUILD YOUR SKILLS"
          title="Choose your learning journey"
          description="Structured topics designed to take you from database fundamentals to real-world cloud and production DBA work."
        />

        <div className="search-box">
          <Search size={18} />
          <input
            value={search}
            onChange={e => setSearch(e.target.value)}
            placeholder="Search learning topics..."
          />
        </div>

        <div className="content-grid">
          {filteredLearning.map(item => (
            <ContentCard
              key={item.title}
              icon={item.icon}
              title={item.title}
              detail={item.detail}
              tag={item.level}
              onClick={() => setExpanded(expanded === item.title ? null : item.title)}
              expanded={expanded === item.title}
            >
              <p className="expanded-copy">
                This learning area will contain lessons, practical examples,
                knowledge checks and progress tracking as the curriculum is added.
              </p>
            </ContentCard>
          ))}

          {filteredLearning.length === 0 && (
            <p className="notice">No matching learning topics found.</p>
          )}
        </div>
      </>
    );
  }

  function renderDatabases() {
    return (
      <>
        <PageIntro
          kicker="DATABASE TECHNOLOGY"
          title="Database systems"
          description="Explore the four major database platforms and build the skills required to administer them in production."
        />

        <div className="content-grid">
          {databaseItems.map(item => (
            <ContentCard
              key={item.name}
              icon={Database}
              title={item.name}
              detail={item.description}
              tag={item.category}
              tone={item.color}
              onClick={() => setExpanded(expanded === item.name ? null : item.name)}
              expanded={expanded === item.name}
            >
              <div className="detail-list">
                <span>Architecture and internals</span>
                <span>Installation and configuration</span>
                <span>Backup and recovery</span>
                <span>Performance and high availability</span>
              </div>
            </ContentCard>
          ))}
        </div>
      </>
    );
  }

  function renderCloud() {
    return (
      <>
        <PageIntro
          kicker="CLOUD DATABASE ENGINEERING"
          title="Cloud platforms"
          description="Understand managed database services, cloud architecture, monitoring, security and operational responsibilities."
        />

        <div className="content-grid">
          {cloudItems.map(item => (
            <ContentCard
              key={item.short}
              icon={Cloud}
              title={item.name}
              detail={item.description}
              tag={item.short}
              tone={item.color}
              onClick={() => setExpanded(expanded === item.short ? null : item.short)}
              expanded={expanded === item.short}
            >
              <div className="detail-list">
                <span>Managed database services</span>
                <span>Networking and security</span>
                <span>Monitoring and maintenance</span>
                <span>Cost and reliability</span>
              </div>
            </ContentCard>
          ))}
        </div>
      </>
    );
  }

  function renderArchitecture() {
    return (
      <>
        <PageIntro
          kicker="UNDERSTAND THE ENGINE"
          title="Architecture explorer"
          description="Explore how database and cloud services fit together. Detailed interactive architecture walkthroughs will be added in the architecture module."
        />

        <div className="architecture-panel">
          <div className="architecture-node">
            <Cloud size={24} />
            <strong>Cloud platform</strong>
            <small>Infrastructure and network</small>
          </div>

          <div className="architecture-arrow">↓</div>

          <div className="architecture-row">
            <div className="architecture-node">
              <ShieldCheck size={23} />
              <strong>Security layer</strong>
              <small>Identity and access</small>
            </div>
            <div className="architecture-node">
              <Activity size={23} />
              <strong>Observability</strong>
              <small>Logs and metrics</small>
            </div>
          </div>

          <div className="architecture-arrow">↓</div>

          <div className="architecture-node main-node">
            <Database size={28} />
            <strong>Database service</strong>
            <small>Compute · Storage · Engine</small>
          </div>

          <div className="architecture-arrow">↓</div>

          <div className="architecture-row">
            <div className="architecture-node">
              <Code2 size={23} />
              <strong>Applications</strong>
              <small>Connections and queries</small>
            </div>
            <div className="architecture-node">
              <BriefcaseBusiness size={23} />
              <strong>DBA operations</strong>
              <small>Backup and performance</small>
            </div>
          </div>
        </div>

        <p className="notice">
          <Sparkles size={16} />
          This is the starter architecture map. Detailed provider-specific
          clickable components will be built in the architecture module.
        </p>
      </>
    );
  }

  function renderMigration() {
    return (
      <>
        <PageIntro
          kicker="PLAN · MOVE · VALIDATE"
          title="Migration academy"
          description="A practical framework for on-premises to cloud, cloud-to-cloud, homogeneous and heterogeneous database migrations."
        />

        <div className="migration-banner">
          <Network size={28} />
          <div>
            <strong>End-to-end migration lifecycle</strong>
            <p>Use this sequence as the foundation for migration planning and execution.</p>
          </div>
        </div>

        <div className="timeline">
          {migrationSteps.map((step, index) => (
            <div className="timeline-item" key={step}>
              <div className="timeline-marker">{index + 1}</div>
              <div className="timeline-card">
                <strong>{step}</strong>
                <span>
                  {index === 0
                    ? "Identify databases, dependencies, workloads and business requirements."
                    : index === 1
                    ? "Check compatibility, unsupported features and conversion requirements."
                    : index === 2
                    ? "Design the target environment, availability, security and networking."
                    : "Detailed practical lessons, checklists and validation activities will be added in this stage."}
                </span>
              </div>
            </div>
          ))}
        </div>
      </>
    );
  }

  function renderOperations() {
    return (
      <>
        <PageIntro
          kicker="PRODUCTION READINESS"
          title="DBA operations"
          description="Practical routines to help keep database environments healthy, secure, recoverable and performant."
        />

        <div className="content-grid">
          {operations.map(item => (
            <ContentCard
              key={item.title}
              icon={CheckCircle2}
              title={item.title}
              detail={item.detail}
              tag={item.tag}
              onClick={() => setExpanded(expanded === item.title ? null : item.title)}
              expanded={expanded === item.title}
            >
              <div className="detail-list">
                <span>Review the evidence</span>
                <span>Record findings and exceptions</span>
                <span>Escalate critical risks</span>
                <span>Track corrective actions</span>
              </div>
            </ContentCard>
          ))}
        </div>
      </>
    );
  }

  function renderIncidents() {
    return (
      <>
        <PageIntro
          kicker="PRODUCTION INCIDENT ROOM"
          title="Troubleshooting library"
          description="Learn to diagnose incidents using symptoms, diagnostic commands, expected observations, root cause and safe remediation."
        />

        <div className="incident-list">
          {incidents.map(item => (
            <div className="incident-card" key={item.code}>
              <div className="incident-top">
                <span className="incident-code">{item.code}</span>
                <span className={`severity ${item.severity.toLowerCase()}`}>
                  {item.severity} severity
                </span>
              </div>

              <h3>{item.title}</h3>
              <p>{item.detail}</p>

              <div className="incident-footer">
                <span>{item.system}</span>
                <button
                  className="text-button"
                  onClick={() => setExpanded(expanded === item.code ? null : item.code)}
                >
                  {expanded === item.code ? "Close details" : "View diagnosis"}
                  <ArrowRight size={15} />
                </button>
              </div>

              {expanded === item.code && (
                <div className="diagnosis-panel">
                  <strong>Investigation workflow</strong>
                  <ol>
                    <li>Confirm the impact and scope.</li>
                    <li>Collect diagnostic evidence before making changes.</li>
                    <li>Identify the root cause and evaluate remediation risk.</li>
                    <li>Apply the approved fix and verify service recovery.</li>
                    <li>Document prevention and follow-up actions.</li>
                  </ol>
                  <p>
                    Platform-specific commands and expected outputs will be
                    added in the troubleshooting content module.
                  </p>
                </div>
              )}
            </div>
          ))}
        </div>
      </>
    );
  }

  function renderBlogs() {
    return (
      <>
        <PageIntro
          kicker="DBA KNOWLEDGE HUB"
          title="Technical blogs"
          description="Technical explainers, practical guides and database engineering insights."
        />

        <div className="blog-card">
          <div className="blog-category">MIGRATION · FUNDAMENTALS</div>
          <h2>Database Migration: Full Load vs Change Data Capture</h2>
          <p>
            Understand the difference between an initial bulk data load and
            ongoing change synchronization, and how they work together during migration.
          </p>

          <div className="blog-meta">
            <span>DBAverse starter article</span>
            <span>Learning resource</span>
          </div>

          <button
            className="secondary-button"
            onClick={() => setExpanded(expanded === "blog1" ? null : "blog1")}
          >
            {expanded === "blog1" ? "Hide overview" : "Read overview"}
            <ArrowRight size={16} />
          </button>

          {expanded === "blog1" && (
            <div className="diagnosis-panel">
              <strong>Key concepts</strong>
              <p>
                Full load copies the existing dataset. Change Data Capture
                (CDC) captures ongoing changes so the target can catch up
                with the source. A migration plan must account for consistency,
                lag, validation and cutover.
              </p>
            </div>
          )}
        </div>

        <p className="notice">
          <BookOpen size={16} />
          More technical blogs will appear here as the content library grows.
        </p>
      </>
    );
  }

  function renderLabs() {
    return (
      <>
        <PageIntro
          kicker="PRACTICE AND EXPERIMENT"
          title="Interactive labs"
          description="Build confidence with guided exercises, practical SQL tasks and production-style simulations."
        />

        <div className="content-grid">
          <ContentCard icon={Terminal} title="SQL practice lab" tag="Planned" detail="Practice SQL statements, joins, filtering, grouping and database fundamentals." />
          <ContentCard icon={Activity} title="Performance investigation" tag="Planned" detail="Work through query performance symptoms and interpret execution plans." />
          <ContentCard icon={ShieldCheck} title="Backup and recovery drill" tag="Planned" detail="Understand backup strategy, restore workflows and recovery verification." />
          <ContentCard icon={Cloud} title="Cloud migration simulation" tag="Planned" detail="Walk through a migration scenario, choose a strategy and validate a target." />
        </div>

        <p className="notice">
          <Sparkles size={16} />
          Labs will be interactive and guided. No real production database will be modified by these exercises.
        </p>
      </>
    );
  }

  function renderInterviews() {
    return (
      <>
        <PageIntro
          kicker="CAREER DEVELOPMENT"
          title="Interview preparation"
          description="Prepare for DBA and cloud database roles with topic-based practice and real-world scenario questions."
        />

        <div className="content-grid">
          {interviewTopics.map((topic, index) => (
            <ContentCard
              key={topic}
              icon={GraduationCap}
              title={topic}
              tag={`Topic ${index + 1}`}
              detail="Question bank, model answers and scenario-based practice will be added here."
              onClick={() => setExpanded(expanded === topic ? null : topic)}
              expanded={expanded === topic}
            >
              <p className="expanded-copy">
                This section will include beginner, intermediate and advanced questions with explanations.
              </p>
            </ContentCard>
          ))}
        </div>
      </>
    );
  }

  function renderProfile() {
    return (
      <>
        <PageIntro
          kicker="YOUR ACCOUNT"
          title="My profile"
          description="Your account, learning activity and progress will be available here."
        />

        <div className="profile-card">
          <div className="profile-avatar"><UserCircle size={42} /></div>

          <div>
            <h2>{userEmail || "Guest learner"}</h2>
            <p>
              {userEmail
                ? "Signed in to DBAverse"
                : "Sign in to associate learning progress with your account."}
            </p>
          </div>

          <span className="profile-status">
            {userEmail ? "Authenticated" : "Guest"}
          </span>
        </div>

        {!userEmail ? (
          <div className="auth-card">
            <h3>Sign in with email</h3>
            <p>We will send you a secure sign-in link. No password is required.</p>

            <input
              className="form-input"
              type="email"
              value={emailInput}
              onChange={e => setEmailInput(e.target.value)}
              placeholder="Enter your email address"
            />

            <button
              className="primary-button"
              onClick={signIn}
              disabled={authBusy}
            >
              {authBusy ? "Sending..." : "Send sign-in link"}
              <LogIn size={16} />
            </button>

            {authMessage && <p className="form-status">{authMessage}</p>}
          </div>
        ) : (
          <div className="auth-card">
            <h3>Account actions</h3>
            <p>Your account is connected.</p>
            <button className="secondary-button" onClick={signOut}>
              Sign out
            </button>
            {authMessage && <p className="form-status">{authMessage}</p>}
          </div>
        )}

        <div className="notice">
          <Award size={17} />
          Learning progress and achievements will be connected to your Supabase profile in the progress module.
        </div>
      </>
    );
  }

  function renderFeedback() {
    return (
      <>
        <PageIntro
          kicker="HELP US IMPROVE"
          title="Share your feedback"
          description="Report an issue, suggest a feature or tell us what would make DBAverse more useful."
        />

        <div className="feedback-card">
          <label>Feedback category</label>

          <select
            value={feedbackCategory}
            onChange={e => setFeedbackCategory(e.target.value)}
          >
            <option>General</option>
            <option>Bug report</option>
            <option>Feature request</option>
            <option>Learning content</option>
            <option>Design and usability</option>
          </select>

          <label>Your rating</label>

          <div className="rating-row">
            {[1, 2, 3, 4, 5].map(value => (
              <button
                key={value}
                className={feedbackRating >= value ? "rating-star selected" : "rating-star"}
                onClick={() => setFeedbackRating(value)}
                aria-label={`${value} stars`}
              >
                ★
              </button>
            ))}
            <span>{feedbackRating} / 5</span>
          </div>

          <label>Your message</label>

          <textarea
            value={feedbackMessage}
            onChange={e => setFeedbackMessage(e.target.value)}
            rows={6}
            maxLength={5000}
            placeholder="Tell us what you think or describe the issue..."
          />

          <div className="feedback-bottom">
            <span>{feedbackMessage.length}/5000 characters</span>
            <button className="primary-button" onClick={submitFeedback}>
              Submit feedback <ArrowRight size={16} />
            </button>
          </div>

          {feedbackStatus && <p className="form-status">{feedbackStatus}</p>}
        </div>
      </>
    );
  }

  function renderPage() {
    switch (page) {
      case "dashboard": return renderDashboard();
      case "learning": return renderLearning();
      case "databases": return renderDatabases();
      case "cloud": return renderCloud();
      case "architecture": return renderArchitecture();
      case "migration": return renderMigration();
      case "operations": return renderOperations();
      case "incidents": return renderIncidents();
      case "blogs": return renderBlogs();
      case "labs": return renderLabs();
      case "interviews": return renderInterviews();
      case "profile": return renderProfile();
      case "feedback": return renderFeedback();
      default: return renderDashboard();
    }
  }

  return (
    <div className="app-shell">
      {mobileMenu && (
        <button
          className="mobile-overlay"
          onClick={() => setMobileMenu(false)}
          aria-label="Close menu"
        />
      )}

      <aside className={`sidebar ${mobileMenu ? "sidebar-open" : ""}`}>
        <div className="brand">
          <div className="brand-mark"><Database size={23} /></div>

          <div>
            <strong>DBA<span>verse</span></strong>
            <small>DATABASE KNOWLEDGE HUB</small>
          </div>

          <button
            className="sidebar-close"
            onClick={() => setMobileMenu(false)}
            aria-label="Close sidebar"
          >
            <X size={19} />
          </button>
        </div>

        <div className="workspace-label">
          YOUR WORKSPACE <ChevronDown size={13} />
        </div>

        <nav>
          {navigation.map(group => (
            <div className="nav-group" key={group.heading}>
              <div className="nav-heading">{group.heading}</div>

              {group.items.map(item => {
                const Icon = item.icon;

                return (
                  <button
                    key={item.id}
                    className={`nav-link ${page === item.id ? "active" : ""}`}
                    onClick={() => navigate(item.id)}
                  >
                    <Icon size={18} strokeWidth={1.8} />
                    <span>{item.label}</span>
                    {page === item.id && <span className="active-indicator" />}
                  </button>
                );
              })}
            </div>
          ))}
        </nav>

        <div className="sidebar-bottom">
          <div className="sidebar-tip">
            <Sparkles size={16} />
            <div>
              <strong>Keep learning</strong>
              <p>Small steps. Strong foundations.</p>
            </div>
          </div>

          <div className="sidebar-user">
            <div className="mini-avatar"><UserCircle size={20} /></div>

            <div className="sidebar-user-text">
              <strong>{userEmail ? userEmail.split("@")[0] : "Guest learner"}</strong>
              <small>{userEmail ? "Member" : "Not signed in"}</small>
            </div>

            <button
              title="Open profile"
              onClick={() => navigate("profile")}
            >
              <Settings size={17} />
            </button>
          </div>
        </div>
      </aside>

      <main className="main-area">
        {renderHeader()}

        <div className="page-content">
          {renderPage()}

          <footer className="footer">
            <span>© {new Date().getFullYear()} DBAverse</span>
            <span>Learn · Build · Troubleshoot · Grow</span>
          </footer>
        </div>
      </main>
    </div>
  );
}

function PageIntro({
  kicker,
  title,
  description
}: {
  kicker: string;
  title: string;
  description: string;
}) {
  return (
    <div className="page-intro">
      <span className="section-kicker">{kicker}</span>
      <h1>{title}</h1>
      <p>{description}</p>
    </div>
  );
}

function StatCard({
  icon: Icon,
  value,
  label,
  tone
}: {
  icon: LucideIcon;
  value: string;
  label: string;
  tone: string;
}) {
  return (
    <div className="stat-card">
      <div className={`stat-icon ${tone}`}><Icon size={20} /></div>
      <div>
        <strong>{value}</strong>
        <span>{label}</span>
      </div>
    </div>
  );
}

function FeatureCard({
  icon: Icon,
  title,
  detail,
  onClick
}: {
  icon: LucideIcon;
  title: string;
  detail: string;
  onClick: () => void;
}) {
  return (
    <button className="feature-card" onClick={onClick}>
      <div className="feature-icon"><Icon size={21} /></div>
      <div>
        <h3>{title}</h3>
        <p>{detail}</p>
        <span className="feature-link">
          Explore <ArrowUpRight size={14} />
        </span>
      </div>
    </button>
  );
}

function ContentCard({
  icon: Icon,
  title,
  detail,
  tag,
  tone = "blue",
  onClick,
  expanded = false,
  children
}: {
  icon: LucideIcon;
  title: string;
  detail: string;
  tag?: string;
  tone?: string;
  onClick?: () => void;
  expanded?: boolean;
  children?: ReactNode;
}) {
  return (
    <div className={`content-card ${expanded ? "expanded" : ""}`}>
      <div className="content-card-top">
        <div className={`content-icon ${tone}`}><Icon size={21} /></div>
        {tag && <span className="content-tag">{tag}</span>}
      </div>

      <h3>{title}</h3>
      <p>{detail}</p>

      {expanded && children}

      {onClick && (
        <button className="card-action" onClick={onClick}>
          {expanded ? "Show less" : "Explore"}
          <ArrowRight size={15} />
        </button>
      )}
    </div>
  );
}

export default App;
