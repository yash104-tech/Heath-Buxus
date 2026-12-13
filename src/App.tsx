import { useEffect, useState } from "react";
import { AnimatePresence, motion } from "motion/react";
import {
  Activity,
  ArrowLeft,
  Bell,
  BookOpen,
  Building2,
  Calendar,
  ChevronRight,
  CreditCard,
  FileText,
  Heart,
  HeartPulse,
  Home,
  LayoutGrid,
  Lock,
  LogOut,
  Monitor,
  Settings,
  Shield,
  ShieldCheck,
  Smartphone,
  Sparkles,
  TrendingUp,
  Users,
} from "lucide-react";
import { AuthFlowPanel } from "./components/AuthFlowPanel";
import { BrandMark } from "./components/BrandMark";
import {
  AssistantScreen,
  FamilyScreen,
  RecordsScreen,
} from "./components/CareAndRecordsScreens";
import {
  HomeScreen,
  MyHealthScreen,
} from "./components/HomeAndHealthScreens";
import {
  AppointmentsScreen,
  BookAppointmentScreen,
  HealthEducationScreen,
  HealthcareNetworkScreen,
  HealthInsightsScreen,
  HealthMapScreen,
  InsuranceScreen,
  MoreHubScreen,
  NotificationsScreen,
  PhysicalActivitiesScreen,
  PreventiveCareScreen,
  SettingsScreen,
  SubscriptionScreen,
} from "./components/MoreAndSubScreens";
import {
  DEFAULT_PATIENT_PROFILE,
  EDUCATION_ARTICLES,
  INITIAL_APPOINTMENTS,
  INITIAL_FAMILY,
  INITIAL_HABITS,
  INITIAL_INSIGHTS,
  INITIAL_INSURANCE,
  INITIAL_MEDICATIONS,
  INITIAL_NOTIFICATIONS,
  INITIAL_RECORDS,
  INITIAL_SCREENINGS,
  INITIAL_SESSIONS,
  INITIAL_VITAL_SERIES,
  NETWORK_PROVIDERS,
} from "./data/healthPresets";
import type {
  ActivitySession,
  AppScreenId,
  AppointmentItem,
  AuthStep,
  FamilyConnection,
  InsurancePolicy,
  MedicalRecordItem,
  MedicationDose,
  NotificationItem,
  PatientProfile,
  PatientSession,
  PreventiveScreening,
  SignInMode,
  VitalPoint,
} from "./types/health";

const STORAGE_KEYS = {
  session: "hb_v2_session",
  profile: "hb_v2_profile",
  meds: "hb_v2_meds",
  appointments: "hb_v2_appointments",
  records: "hb_v2_records",
  family: "hb_v2_family",
  sessions: "hb_v2_activity_sessions",
  screenings: "hb_v2_screenings",
  vitals: "hb_v2_vitals",
  insurance: "hb_v2_insurance",
  notifications: "hb_v2_notifications",
};

function loadStored<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(key);
    return raw ? (JSON.parse(raw) as T) : fallback;
  } catch {
    return fallback;
  }
}

const PRIMARY_MOBILE_TABS: {
  id: AppScreenId;
  label: string;
  icon: typeof Home;
}[] = [
  { id: "home", label: "Home", icon: Home },
  { id: "my_health", label: "Health", icon: Heart },
  { id: "assistant", label: "Assistant", icon: Sparkles },
  { id: "records", label: "Records", icon: FileText },
  { id: "more", label: "More", icon: LayoutGrid },
];

const SCREEN_TITLES: Record<AppScreenId, string> = {
  home: "Home",
  my_health: "My Health",
  assistant: "Care Assistant",
  records: "Medical Records",
  family: "Family & Care Team",
  more: "More",
  appointments: "Appointments",
  book_appointment: "Book Appointment",
  activities: "Physical Activities",
  health_map: "Health Map",
  preventive: "Preventive Care",
  insights: "Health Insights",
  network: "Healthcare Network",
  education: "Health Education",
  insurance: "Insurance",
  subscription: "Subscription",
  notifications: "Notifications",
  settings: "Settings",
  login: "Sign In & Verification",
};

export default function App() {
  const [signInMode, setSignInMode] = useState<SignInMode>("phone_email");
  const [authStep, setAuthStep] = useState<AuthStep>("credentials");
  const [previewAuthStep, setPreviewAuthStep] = useState<AuthStep>("credentials");
  const [activeScreen, setActiveScreen] = useState<AppScreenId>("home");
  const [mobileFramePreview, setMobileFramePreview] = useState(false);

  const [savedPasskeyUser, setSavedPasskeyUser] =
    useState<PatientSession | null>(() => loadStored(STORAGE_KEYS.session, null));

  const [activeSession, setActiveSession] = useState<PatientSession | null>(
    () => {
      const saved = loadStored<PatientSession | null>(STORAGE_KEYS.session, null);
      return saved && saved.rememberDevice ? saved : null;
    }
  );

  const [profile, setProfile] = useState<PatientProfile>(() =>
    loadStored(STORAGE_KEYS.profile, DEFAULT_PATIENT_PROFILE)
  );
  const [medications, setMedications] = useState<MedicationDose[]>(() =>
    loadStored(STORAGE_KEYS.meds, INITIAL_MEDICATIONS)
  );
  const [appointments, setAppointments] = useState<AppointmentItem[]>(() =>
    loadStored(STORAGE_KEYS.appointments, INITIAL_APPOINTMENTS)
  );
  const [records, setRecords] = useState<MedicalRecordItem[]>(() =>
    loadStored(STORAGE_KEYS.records, INITIAL_RECORDS)
  );
  const [family, setFamily] = useState<FamilyConnection[]>(() =>
    loadStored(STORAGE_KEYS.family, INITIAL_FAMILY)
  );
  const [activitySessions, setActivitySessions] = useState<ActivitySession[]>(
    () => loadStored(STORAGE_KEYS.sessions, INITIAL_SESSIONS)
  );
  const [screenings, setScreenings] = useState<PreventiveScreening[]>(() =>
    loadStored(STORAGE_KEYS.screenings, INITIAL_SCREENINGS)
  );
  const [vitalSeries, setVitalSeries] = useState<VitalPoint[]>(() =>
    loadStored(STORAGE_KEYS.vitals, INITIAL_VITAL_SERIES)
  );
  const [insurance, setInsurance] = useState<InsurancePolicy[]>(() =>
    loadStored(STORAGE_KEYS.insurance, INITIAL_INSURANCE)
  );
  const [notifications, setNotifications] = useState<NotificationItem[]>(() =>
    loadStored(STORAGE_KEYS.notifications, INITIAL_NOTIFICATIONS)
  );

  useEffect(() => {
    if (activeSession) {
      setAuthStep("authenticated");
    }
  }, [activeSession]);

  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEYS.profile, JSON.stringify(profile));
      localStorage.setItem(STORAGE_KEYS.meds, JSON.stringify(medications));
      localStorage.setItem(STORAGE_KEYS.appointments, JSON.stringify(appointments));
      localStorage.setItem(STORAGE_KEYS.records, JSON.stringify(records));
      localStorage.setItem(STORAGE_KEYS.family, JSON.stringify(family));
      localStorage.setItem(STORAGE_KEYS.sessions, JSON.stringify(activitySessions));
      localStorage.setItem(STORAGE_KEYS.screenings, JSON.stringify(screenings));
      localStorage.setItem(STORAGE_KEYS.vitals, JSON.stringify(vitalSeries));
      localStorage.setItem(STORAGE_KEYS.insurance, JSON.stringify(insurance));
      localStorage.setItem(STORAGE_KEYS.notifications, JSON.stringify(notifications));
    } catch {
      // ignore storage quota errors
    }
  }, [
    profile,
    medications,
    appointments,
    records,
    family,
    activitySessions,
    screenings,
    vitalSeries,
    insurance,
    notifications,
  ]);

  const handleAuthenticated = (session: PatientSession) => {
    setActiveSession(session);
    setSavedPasskeyUser(session);
    try {
      localStorage.setItem(STORAGE_KEYS.session, JSON.stringify(session));
    } catch {
      // ignore storage errors
    }
    setActiveScreen("home");
  };

  const handleSignOut = () => {
    setActiveSession(null);
    setAuthStep("credentials");
    setActiveScreen("home");
    try {
      const raw = localStorage.getItem(STORAGE_KEYS.session);
      if (raw) {
        const parsed = JSON.parse(raw) as PatientSession;
        localStorage.setItem(
          STORAGE_KEYS.session,
          JSON.stringify({ ...parsed, rememberDevice: false })
        );
      }
    } catch {
      // ignore
    }
  };

  const handleExplorePortalGuest = () => {
    const guestSession: PatientSession = {
      id: "aditya-narayan",
      phone: "+91 98765 43210",
      email: "aditya.narayan@example.com",
      mode: "phone_email",
      verifiedAt: new Date().toISOString(),
      rememberDevice: false,
    };
    handleAuthenticated(guestSession);
    setAuthStep("authenticated");
  };

  const unreadCount = notifications.filter((n) => n.unread).length;

  const isPrimaryTab = PRIMARY_MOBILE_TABS.some((t) => t.id === activeScreen);

  const renderActiveScreen = () => {
    switch (activeScreen) {
      case "home":
        return (
          <HomeScreen
            profile={profile}
            medications={medications}
            onToggleMedication={(id) =>
              setMedications((prev) =>
                prev.map((m) =>
                  m.id === id ? { ...m, takenToday: !m.takenToday } : m
                )
              )
            }
            appointments={appointments}
            unreadCount={unreadCount}
            onNavigate={setActiveScreen}
          />
        );
      case "my_health":
        return (
          <MyHealthScreen
            profile={profile}
            onUpdateProfile={setProfile}
            vitalSeries={vitalSeries}
            onAddVital={(pt) => setVitalSeries((prev) => [...prev, pt])}
          />
        );
      case "assistant":
        return (
          <AssistantScreen
            contextSummary={`Patient: ${profile.fullName}, Age: ${profile.age}, Blood Type: ${profile.bloodType}, Conditions: ${profile.conditions}, Medications: ${medications
              .map((m) => `${m.name} ${m.dosage}`)
              .join(", ")}`}
          />
        );
      case "records":
        return (
          <RecordsScreen
            records={records}
            onAddRecord={(rec) => setRecords((prev) => [rec, ...prev])}
          />
        );
      case "family":
        return (
          <FamilyScreen
            connections={family}
            onToggleAccess={(id) =>
              setFamily((prev) =>
                prev.map((c) =>
                  c.id === id ? { ...c, sharedAccess: !c.sharedAccess } : c
                )
              )
            }
            onAddConnection={(conn) => setFamily((prev) => [...prev, conn])}
          />
        );
      case "more":
        return <MoreHubScreen onNavigate={setActiveScreen} />;
      case "appointments":
        return (
          <AppointmentsScreen
            appointments={appointments}
            onBookNew={() => setActiveScreen("book_appointment")}
          />
        );
      case "book_appointment":
        return (
          <BookAppointmentScreen
            onBack={() => setActiveScreen("appointments")}
            onCreate={(apt) => {
              setAppointments((prev) => [apt, ...prev]);
              setActiveScreen("appointments");
            }}
          />
        );
      case "activities":
        return (
          <PhysicalActivitiesScreen
            habits={INITIAL_HABITS}
            sessions={activitySessions}
            onAddSession={(s) => setActivitySessions((prev) => [s, ...prev])}
            onDeleteSession={(id) =>
              setActivitySessions((prev) => prev.filter((s) => s.id !== id))
            }
          />
        );
      case "health_map":
        return <HealthMapScreen />;
      case "preventive":
        return (
          <PreventiveCareScreen
            screenings={screenings}
            onToggleScreening={(id) =>
              setScreenings((prev) =>
                prev.map((s) =>
                  s.id === id ? { ...s, completed: !s.completed } : s
                )
              )
            }
          />
        );
      case "insights":
        return <HealthInsightsScreen insights={INITIAL_INSIGHTS} />;
      case "network":
        return <HealthcareNetworkScreen providers={NETWORK_PROVIDERS} />;
      case "education":
        return <HealthEducationScreen articles={EDUCATION_ARTICLES} />;
      case "insurance":
        return (
          <InsuranceScreen
            policies={insurance}
            onAddPolicy={(p) => setInsurance((prev) => [p, ...prev])}
          />
        );
      case "subscription":
        return <SubscriptionScreen />;
      case "notifications":
        return (
          <NotificationsScreen
            notifications={notifications}
            onMarkAllRead={() =>
              setNotifications((prev) =>
                prev.map((n) => ({ ...n, unread: false }))
              )
            }
          />
        );
      case "settings":
        return (
          <SettingsScreen
            profile={profile}
            onUpdateProfile={setProfile}
            onNavigate={setActiveScreen}
            onSignOut={handleSignOut}
          />
        );
      case "login": {
        const flowSteps: { id: AuthStep; label: string }[] = [
          { id: "credentials", label: "01. Sign In" },
          { id: "verify_otp", label: "02. OTP" },
          { id: "onboarding_profile", label: "03. Profile" },
          { id: "onboarding_consent", label: "04. Consent" },
        ];
        const safeStep: AuthStep =
          previewAuthStep === "authenticated" ? "credentials" : previewAuthStep;
        return (
          <div className="space-y-5">
            {/* Compact Brand Banner harmonized with Vitality Heart Wellness logo */}
            <section className="rounded-3xl bg-gradient-to-br from-[#0B5E5A] via-[#0F766E] to-[#0284C7] text-white p-5 sm:p-6 shadow-xs">
              <div className="flex flex-wrap items-center justify-between gap-4">
                <div className="flex items-center gap-3.5">
                  <BrandMark size={44} className="shadow-md" />
                  <div>
                    <h1 className="font-display text-xl sm:text-2xl font-bold tracking-tight">
                      Health Buxus
                    </h1>
                    <p className="text-xs sm:text-sm text-[#CFFAFE]">
                      {safeStep === "verify_otp"
                        ? "Enter the 6-digit verification code"
                        : safeStep === "onboarding_profile"
                        ? "Personalize your health profile"
                        : safeStep === "onboarding_consent"
                        ? "Confirm privacy & data consent"
                        : "Sign in to your health record"}
                    </p>
                  </div>
                </div>

                {/* Single-line step switcher */}
                <div
                  role="tablist"
                  aria-label="Login and onboarding flow steps"
                  className="flex items-center gap-1 p-1 rounded-xl bg-white/15 backdrop-blur-xs overflow-x-auto max-w-full"
                >
                  {flowSteps.map((s) => {
                    const active = safeStep === s.id;
                    return (
                      <button
                        key={s.id}
                        type="button"
                        role="tab"
                        aria-selected={active}
                        onClick={() => setPreviewAuthStep(s.id)}
                        className={`min-h-[34px] px-2.5 sm:px-3 rounded-lg text-xs font-medium whitespace-nowrap shrink-0 transition-colors ${
                          active
                            ? "bg-white text-[#0F766E] font-semibold"
                            : "text-[#E0F2FE] hover:bg-white/10"
                        }`}
                      >
                        {s.label}
                      </button>
                    );
                  })}
                </div>
              </div>
            </section>

            <div className={mobileFramePreview ? "" : "max-w-xl mx-auto"}>
              <AuthFlowPanel
                embedded
                mode={signInMode}
                onModeChange={setSignInMode}
                step={safeStep}
                onStepChange={(nextStep) => {
                  if (nextStep === "authenticated") {
                    setPreviewAuthStep("credentials");
                    setActiveScreen("home");
                  } else {
                    setPreviewAuthStep(nextStep);
                  }
                }}
                onAuthenticated={(session) => {
                  setActiveSession(session);
                  setSavedPasskeyUser(session);
                  try {
                    localStorage.setItem(
                      STORAGE_KEYS.session,
                      JSON.stringify(session)
                    );
                  } catch {
                    // ignore storage errors
                  }
                  setPreviewAuthStep("credentials");
                  setActiveScreen("home");
                }}
                savedPasskeyUser={savedPasskeyUser}
                medicalProfile={profile}
                onUpdateProfile={setProfile}
              />
            </div>
          </div>
        );
      }
    }
  };

  /* ---------------- UNAUTHENTICATED: LOGIN + OTP + ONBOARDING FLOW ---------------- */
  if (!activeSession || authStep !== "authenticated") {
    return (
      <div className="min-h-screen flex flex-col bg-[#F7FAF9] text-[#0E2421]">
        {/* Top Bar Contract */}
        <header className="sticky top-0 z-40 h-14 sm:h-16 bg-[#F7FAF9]/95 backdrop-blur-md border-b border-[#D4E3DF]">
          <div className="max-w-7xl mx-auto h-full px-4 sm:px-6 lg:px-8 flex items-center justify-between gap-4 lg:gap-8">
            <div className="flex items-center gap-2.5 whitespace-nowrap shrink-0">
              <BrandMark size={32} />
              <span className="font-display text-lg font-bold tracking-tight text-[#0E2421]">
                Health Buxus
              </span>
            </div>

            <nav
              aria-label="Authentication steps"
              className="hidden md:flex items-center gap-5 text-sm font-medium text-[#4A6660]"
            >
              <button
                type="button"
                onClick={() => setAuthStep("credentials")}
                className={`whitespace-nowrap shrink-0 ${
                  authStep === "credentials"
                    ? "text-[#0F766E] font-semibold"
                    : "hover:text-[#0E2421]"
                }`}
              >
                01. Sign In
              </button>
              <button
                type="button"
                onClick={() => setAuthStep("verify_otp")}
                className={`whitespace-nowrap shrink-0 ${
                  authStep === "verify_otp"
                    ? "text-[#0F766E] font-semibold"
                    : "hover:text-[#0E2421]"
                }`}
              >
                02. OTP
              </button>
              <button
                type="button"
                onClick={() => setAuthStep("onboarding_profile")}
                className={`whitespace-nowrap shrink-0 ${
                  authStep === "onboarding_profile"
                    ? "text-[#0F766E] font-semibold"
                    : "hover:text-[#0E2421]"
                }`}
              >
                03. Profile
              </button>
              <button
                type="button"
                onClick={() => setAuthStep("onboarding_consent")}
                className={`whitespace-nowrap shrink-0 ${
                  authStep === "onboarding_consent"
                    ? "text-[#0F766E] font-semibold"
                    : "hover:text-[#0E2421]"
                }`}
              >
                04. Consent
              </button>
            </nav>

            <div className="flex items-center gap-2.5 shrink-0">
              <button
                type="button"
                onClick={() => setMobileFramePreview((prev) => !prev)}
                className="hidden lg:inline-flex items-center gap-1.5 min-h-[38px] px-3 rounded-xl border border-[#D4E3DF] bg-white hover:bg-[#EFF6F3] text-xs font-medium text-[#0E2421] whitespace-nowrap"
              >
                {mobileFramePreview ? (
                  <>
                    <Monitor className="w-3.5 h-3.5 text-[#0F766E]" />
                    <span>Full Desktop</span>
                  </>
                ) : (
                  <>
                    <Smartphone className="w-3.5 h-3.5 text-[#0F766E]" />
                    <span>Mobile Preview</span>
                  </>
                )}
              </button>

              <button
                type="button"
                onClick={handleExplorePortalGuest}
                className="px-4 py-2 rounded-xl bg-[#0F766E] hover:bg-[#0B5A54] text-white text-xs sm:text-sm font-semibold transition-colors whitespace-nowrap shrink-0 inline-flex items-center gap-1.5"
              >
                <span>Open App Preview</span>
                <ChevronRight className="w-4 h-4" />
              </button>
            </div>
          </div>
        </header>

        <main
          className={`flex-1 w-full mx-auto px-4 sm:px-6 lg:px-8 py-6 sm:py-10 flex items-center ${
            mobileFramePreview ? "justify-center" : "max-w-7xl"
          }`}
        >
          {mobileFramePreview ? (
            <div className="w-full max-w-[420px] bg-[#F4F8F7] rounded-[36px] border-[6px] border-[#0E2421] shadow-xl overflow-y-auto max-h-[820px] p-4 space-y-4">
              <section className="rounded-2xl bg-gradient-to-br from-[#0B5E5A] via-[#0F766E] to-[#0284C7] text-white p-5 flex items-center gap-3.5">
                <BrandMark size={40} className="shadow-md" />
                <div>
                  <span className="font-display text-lg font-bold tracking-tight block">
                    Health Buxus
                  </span>
                  <span className="text-xs text-[#CFFAFE]">
                    {authStep === "verify_otp"
                      ? "Enter the verification code sent to you"
                      : authStep === "onboarding_profile"
                      ? "Tell us about you"
                      : authStep === "onboarding_consent"
                      ? "Privacy & consent"
                      : "Sign in to your health record"}
                  </span>
                </div>
              </section>
              <AuthFlowPanel
                embedded
                mode={signInMode}
                onModeChange={setSignInMode}
                step={authStep}
                onStepChange={setAuthStep}
                onAuthenticated={handleAuthenticated}
                savedPasskeyUser={savedPasskeyUser}
                medicalProfile={profile}
                onUpdateProfile={setProfile}
              />
            </div>
          ) : (
            <div className="w-full grid grid-cols-1 lg:grid-cols-12 gap-6 lg:gap-12 items-stretch">
              {/* Brand Hero Panel harmonized with the Vitality Heart Wellness logo */}
              <section className="lg:col-span-6 rounded-3xl bg-gradient-to-br from-[#0B5E5A] via-[#0F766E] to-[#0284C7] text-white p-6 sm:p-10 flex flex-col justify-between gap-8">
              <div className="space-y-6">
                <div className="flex items-center justify-between gap-4">
                  <div className="flex items-center gap-3.5">
                    <BrandMark size={48} className="shadow-md" />
                    <div>
                      <span className="font-display text-xl font-bold tracking-tight block">
                        Health Buxus
                      </span>
                      <span className="text-xs text-[#CFFAFE]">
                        Connected Patient Care
                      </span>
                    </div>
                  </div>
                </div>

                <div className="space-y-3 pt-2">
                  <h1 className="text-3xl sm:text-4xl lg:text-[42px] font-semibold tracking-tight leading-[1.12] [text-wrap:balance]">
                    Your complete health record, unified and private.
                  </h1>
                  <p className="text-sm sm:text-base text-[#E0F2FE] leading-relaxed max-w-lg">
                    Passwordless OTP sign-in, personalized onboarding, live vitals tracking, medication reminders, family sharing, and preventive care in one cohesive app.
                  </p>
                </div>
              </div>

              <div className="hidden lg:block space-y-6">
                {/* Calm Animated Heartbeat Card */}
                <div className="rounded-2xl bg-white/10 backdrop-blur-xs border border-white/15 p-5">
                  <div className="flex items-center justify-between text-xs text-[#CFFAFE] mb-3">
                    <span>End-to-End Encrypted Session</span>
                    <span className="font-mono tabular-nums">
                      TLS 1.3 · AES-256
                    </span>
                  </div>
                  <svg viewBox="0 0 420 72" className="w-full h-16" fill="none" aria-hidden="true">
                    <path
                      d="M0 40 H112 L134 18 L156 60 L178 10 L200 52 L220 30 L240 40 H420"
                      stroke="#FFFFFF"
                      strokeOpacity="0.28"
                      strokeWidth="2"
                    />
                    <path
                      d="M0 40 H112 L134 18 L156 60 L178 10 L200 52 L220 30 L240 40 H325"
                      stroke="#E85D3F"
                      strokeWidth="2.75"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                    />
                    <circle cx="325" cy="40" r="4.5" fill="#FFFFFF" />
                  </svg>
                </div>

                <div className="grid grid-cols-3 gap-4 pt-3 border-t border-white/15 text-xs">
                  <div>
                    <p className="font-semibold text-white">6-Digit OTP</p>
                    <p className="text-[#CFFAFE] mt-1 leading-relaxed">
                      Auto-advancing entry with SMS &amp; voice fallback.
                    </p>
                  </div>
                  <div>
                    <p className="font-semibold text-white">Family Access</p>
                    <p className="text-[#CFFAFE] mt-1 leading-relaxed">
                      Granular record permissions for loved ones &amp; doctors.
                    </p>
                  </div>
                  <div>
                    <p className="font-semibold text-white">All-Device Ready</p>
                    <p className="text-[#CFFAFE] mt-1 leading-relaxed">
                      Seamless ergonomics on mobile, tablet, and desktop.
                    </p>
                  </div>
                </div>
              </div>
            </section>

              <section className="lg:col-span-6 flex items-center">
                <AuthFlowPanel
                  mode={signInMode}
                  onModeChange={setSignInMode}
                  step={authStep}
                  onStepChange={setAuthStep}
                  onAuthenticated={handleAuthenticated}
                  savedPasskeyUser={savedPasskeyUser}
                  medicalProfile={profile}
                  onUpdateProfile={setProfile}
                />
              </section>
            </div>
          )}
        </main>
      </div>
    );
  }

  /* ---------------- AUTHENTICATED: FULL MULTI-PAGE HEALTH BUXUS APP ---------------- */
  const sidebarGroups: {
    heading: string;
    items: { id: AppScreenId; label: string; icon: typeof Home }[];
  }[] = [
    {
      heading: "Core",
      items: [
        { id: "home", label: "Home", icon: Home },
        { id: "my_health", label: "My Health", icon: Heart },
        { id: "assistant", label: "Care Assistant", icon: Sparkles },
        { id: "records", label: "Medical Records", icon: FileText },
        { id: "family", label: "Family & Doctors", icon: Users },
      ],
    },
    {
      heading: "Care & Wellness",
      items: [
        { id: "appointments", label: "Appointments", icon: Calendar },
        { id: "activities", label: "Physical Activities", icon: Activity },
        { id: "health_map", label: "Health Map", icon: HeartPulse },
        { id: "preventive", label: "Preventive Care", icon: Shield },
        { id: "insights", label: "Health Insights", icon: TrendingUp },
      ],
    },
    {
      heading: "Explore & Account",
      items: [
        { id: "network", label: "Healthcare Network", icon: Building2 },
        { id: "education", label: "Health Education", icon: BookOpen },
        { id: "insurance", label: "Insurance", icon: ShieldCheck },
        { id: "subscription", label: "Subscription", icon: CreditCard },
        { id: "login", label: "Login & OTP Flow", icon: Lock },
        { id: "settings", label: "Settings", icon: Settings },
      ],
    },
  ];

  return (
    <div className="min-h-screen flex bg-[#F4F8F7] text-[#0E2421]">
      {/* Desktop Persistent Sidebar */}
      <aside className="hidden lg:flex lg:flex-col lg:w-64 lg:fixed lg:inset-y-0 bg-white border-r border-[#D4E3DF] z-30">
        <div className="h-16 px-5 border-b border-[#E4EFEA] flex items-center gap-3 shrink-0">
          <BrandMark size={34} />
          <span className="font-display text-lg font-bold tracking-tight text-[#0E2421] whitespace-nowrap">
            Health Buxus
          </span>
        </div>

        <div className="flex-1 overflow-y-auto px-3 py-4 space-y-5">
          {sidebarGroups.map((group) => (
            <div key={group.heading} className="space-y-1">
              <p className="px-3 text-[11px] font-semibold uppercase tracking-wider text-[#6E8781]">
                {group.heading}
              </p>
              {group.items.map((item) => {
                const Icon = item.icon;
                const active = activeScreen === item.id;
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => setActiveScreen(item.id)}
                    className={`w-full min-h-[40px] px-3 py-2 rounded-xl text-sm font-medium flex items-center gap-2.5 transition-colors whitespace-nowrap ${
                      active
                        ? "bg-[#EBF7F4] text-[#0F766E] font-semibold"
                        : "text-[#4A6660] hover:bg-[#F7FAF9] hover:text-[#0E2421]"
                    }`}
                  >
                    <Icon className="w-4 h-4 shrink-0" aria-hidden="true" />
                    <span className="truncate">{item.label}</span>
                  </button>
                );
              })}
            </div>
          ))}
        </div>

        <div className="p-3 border-t border-[#E4EFEA]">
          <button
            type="button"
            onClick={handleSignOut}
            className="w-full min-h-[42px] px-3 rounded-xl text-sm font-medium text-[#4A6660] hover:bg-[#FDF2F0] hover:text-[#9F2D19] flex items-center gap-2.5 transition-colors"
          >
            <LogOut className="w-4 h-4 shrink-0" />
            <span>Sign out</span>
          </button>
        </div>
      </aside>

      {/* Main Content Shell */}
      <div className="flex-1 lg:pl-64 flex flex-col min-w-0">
        {/* Top Bar (Mobile <= 56px, Desktop 64px) */}
        <header className="sticky top-0 z-30 h-14 sm:h-16 bg-white/90 backdrop-blur-md border-b border-[#D4E3DF] px-4 sm:px-6 lg:px-8 flex items-center justify-between gap-4">
          <div className="flex items-center gap-3 min-w-0">
            {!isPrimaryTab ? (
              <button
                type="button"
                onClick={() =>
                  setActiveScreen(
                    activeScreen === "book_appointment" ? "appointments" : "more"
                  )
                }
                aria-label="Go back"
                className="lg:hidden min-h-[40px] min-w-[40px] flex items-center justify-center rounded-xl hover:bg-[#EFF6F3] text-[#0E2421]"
              >
                <ArrowLeft className="w-5 h-5" />
              </button>
            ) : (
              <div className="lg:hidden flex items-center gap-2 shrink-0">
                <BrandMark size={28} />
              </div>
            )}
            <span className="font-display font-semibold text-base sm:text-lg text-[#0E2421] truncate">
              {SCREEN_TITLES[activeScreen]}
            </span>
          </div>

          <div className="flex items-center gap-2.5 shrink-0">
            <button
              type="button"
              onClick={() => {
                setPreviewAuthStep("credentials");
                setActiveScreen("login");
              }}
              className={`hidden md:inline-flex items-center gap-1.5 min-h-[38px] px-3 rounded-xl border text-xs font-medium whitespace-nowrap transition-colors ${
                activeScreen === "login"
                  ? "border-[#0F766E] bg-[#EBF7F4] text-[#0F766E] font-semibold"
                  : "border-[#D4E3DF] bg-[#F7FAF9] hover:bg-[#EFF6F3] text-[#0E2421]"
              }`}
            >
              <Lock className="w-3.5 h-3.5 text-[#0F766E]" />
              <span>Login Screen</span>
            </button>

            {/* Desktop Responsive Frame Switcher */}
            <button
              type="button"
              onClick={() => setMobileFramePreview((prev) => !prev)}
              className="hidden lg:inline-flex items-center gap-1.5 min-h-[38px] px-3 rounded-xl border border-[#D4E3DF] bg-[#F7FAF9] hover:bg-[#EFF6F3] text-xs font-medium text-[#0E2421] whitespace-nowrap"
            >
              {mobileFramePreview ? (
                <>
                  <Monitor className="w-3.5 h-3.5 text-[#0F766E]" />
                  <span>Full Desktop</span>
                </>
              ) : (
                <>
                  <Smartphone className="w-3.5 h-3.5 text-[#0F766E]" />
                  <span>Mobile Preview</span>
                </>
              )}
            </button>

            <button
              type="button"
              onClick={() => setActiveScreen("notifications")}
              aria-label={`Notifications, ${unreadCount} unread`}
              className="relative min-h-[40px] min-w-[40px] rounded-xl bg-[#F7FAF9] hover:bg-[#EFF6F3] border border-[#D4E3DF] flex items-center justify-center text-[#0E2421]"
            >
              <Bell className="w-4 h-4" />
              {unreadCount > 0 && (
                <span className="absolute -top-1 -right-1 min-w-[18px] h-[18px] px-1 rounded-full bg-[#E85D3F] text-white text-[10px] font-mono font-semibold flex items-center justify-center">
                  {unreadCount}
                </span>
              )}
            </button>

            <button
              type="button"
              onClick={() => setActiveScreen("settings")}
              className="hidden sm:flex items-center gap-2 pl-2 pr-3 py-1.5 rounded-xl bg-[#F7FAF9] hover:bg-[#EFF6F3] border border-[#D4E3DF] text-xs font-semibold text-[#0E2421] whitespace-nowrap"
            >
              <span className="w-6 h-6 rounded-lg bg-[#0F766E] text-white flex items-center justify-center font-mono text-[11px]">
                {profile.firstName[0] || "A"}
              </span>
              <span>{profile.firstName}</span>
            </button>
          </div>
        </header>

        {/* Scrollable Screen Viewport */}
        <main
          className={`flex-1 w-full mx-auto px-4 sm:px-6 lg:px-8 py-6 pb-24 lg:pb-10 ${
            mobileFramePreview
              ? "max-w-[430px] my-6 bg-[#F4F8F7] rounded-[36px] border-[6px] border-[#0E2421] shadow-xl overflow-y-auto max-h-[820px]"
              : "max-w-5xl"
          }`}
        >
          <AnimatePresence mode="wait">
            <motion.div
              key={activeScreen}
              initial={{ opacity: 0, y: 6 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -4 }}
              transition={{ duration: 0.16, ease: [0.16, 1, 0.3, 1] }}
            >
              {renderActiveScreen()}
            </motion.div>
          </AnimatePresence>
        </main>
      </div>

      {/* Fixed 5-Tab Mobile Bottom Navigation Bar — Zero line wrapping, zero truncation */}
      <nav
        aria-label="Mobile navigation"
        className={`${
          mobileFramePreview ? "fixed bottom-4 left-1/2 -translate-x-1/2 w-[390px] rounded-2xl border" : "lg:hidden fixed bottom-0 left-0 right-0 border-t"
        } z-40 bg-white/95 backdrop-blur-md border-[#D4E3DF]`}
      >
        <div className="grid grid-cols-5 items-center h-16 px-1">
          {PRIMARY_MOBILE_TABS.map((tab) => {
            const Icon = tab.icon;
            const active =
              activeScreen === tab.id ||
              (tab.id === "more" && !isPrimaryTab);
            return (
              <button
                key={tab.id}
                type="button"
                onClick={() => setActiveScreen(tab.id)}
                className={`min-h-[44px] flex flex-col items-center justify-center gap-1 rounded-xl transition-colors ${
                  active ? "text-[#0F766E]" : "text-[#5D7A73] hover:text-[#0E2421]"
                }`}
              >
                <div
                  className={`px-3 py-1 rounded-full transition-colors ${
                    active ? "bg-[#EBF7F4]" : ""
                  }`}
                >
                  <Icon className="w-[18px] h-[18px]" aria-hidden="true" />
                </div>
                <span className="text-[11px] font-medium leading-none whitespace-nowrap">
                  {tab.label}
                </span>
              </button>
            );
          })}
        </div>
      </nav>
    </div>
  );
}
