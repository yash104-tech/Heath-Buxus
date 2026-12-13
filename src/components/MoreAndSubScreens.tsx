import React, { useState } from "react";
import {
  Activity,
  AlertTriangle,
  ArrowLeft,
  Bell,
  BookOpen,
  Building2,
  Calendar,
  Check,
  CheckCheck,
  ChevronRight,
  Clock,
  CreditCard,
  FileText,
  Fingerprint,
  Heart,
  HeartPulse,
  Info,
  Lock,
  LogOut,
  MapPin,
  MessageSquare,
  Pill,
  Plus,
  Repeat,
  Search,
  Shield,
  ShieldCheck,
  Sparkles,
  Stethoscope,
  Syringe,
  Trash2,
  TrendingUp,
  User,
  Users,
  X,
} from "lucide-react";
import type {
  ActivityHabit,
  ActivitySession,
  AppScreenId,
  AppointmentItem,
  EducationArticle,
  HealthInsightMetric,
  InsurancePolicy,
  NetworkProvider,
  NotificationItem,
  PatientProfile,
  PreventiveScreening,
} from "../types/health";

/* ---------------- MORE HUB ---------------- */
export const MoreHubScreen: React.FC<{
  onNavigate: (screen: AppScreenId) => void;
}> = ({ onNavigate }) => {
  const sections = [
    {
      title: "Care",
      accent: "text-[#0F766E]",
      iconBg: "bg-[#EBF7F4] text-[#0F766E]",
      items: [
        { id: "appointments" as AppScreenId, label: "Appointments", sub: "Upcoming & past visits", icon: Calendar },
        { id: "book_appointment" as AppScreenId, label: "Book Appointment", sub: "Schedule doctor visit", icon: Plus },
        { id: "home" as AppScreenId, label: "Medications", sub: "Daily schedule & refills", icon: Pill },
        { id: "records" as AppScreenId, label: "Immunizations & Labs", sub: "Vaccines & reports", icon: Syringe },
      ],
    },
    {
      title: "Wellness",
      accent: "text-[#E85D3F]",
      iconBg: "bg-[#FDF2F0] text-[#E85D3F]",
      items: [
        { id: "activities" as AppScreenId, label: "Physical Activities", sub: "Habits, goals & logs", icon: Activity },
        { id: "health_map" as AppScreenId, label: "Health Map", sub: "Body systems & screenings", icon: HeartPulse },
        { id: "preventive" as AppScreenId, label: "Preventive Care", sub: "Age-guided checkups", icon: Shield },
        { id: "insights" as AppScreenId, label: "Health Insights", sub: "Weight, BP, glucose & sleep", icon: TrendingUp },
      ],
    },
    {
      title: "Explore & Account",
      accent: "text-[#0284C7]",
      iconBg: "bg-[#EEF6FB] text-[#0284C7]",
      items: [
        { id: "network" as AppScreenId, label: "Healthcare Network", sub: "Hospitals, clinics & doctors", icon: Building2 },
        { id: "education" as AppScreenId, label: "Health Education", sub: "Doctor-authored guides", icon: BookOpen },
        { id: "insurance" as AppScreenId, label: "Insurance", sub: "Policies & coverage", icon: ShieldCheck },
        { id: "subscription" as AppScreenId, label: "Subscription & Billing", sub: "Free & Cloud plans", icon: CreditCard },
        { id: "login" as AppScreenId, label: "Login & OTP Flow", sub: "Sign-in, 6-digit OTP & onboarding", icon: Lock },
        { id: "settings" as AppScreenId, label: "Settings", sub: "Profile, privacy & biometric lock", icon: User },
      ],
    },
  ];

  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          More
        </h1>
        <p className="text-sm text-[#4A6660]">
          Care management, preventive wellness tools, coverage, and account settings.
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {sections.map((sec) => (
          <section
            key={sec.title}
            className="bg-white border border-[#D4E3DF] rounded-2xl p-5 space-y-3"
          >
            <h2 className={`text-xs font-semibold uppercase tracking-wide ${sec.accent}`}>
              {sec.title}
            </h2>
            <div className="divide-y divide-[#E8F0ED]">
              {sec.items.map((item) => {
                const Icon = item.icon;
                return (
                  <button
                    key={item.label}
                    type="button"
                    onClick={() => onNavigate(item.id)}
                    className="w-full py-3 first:pt-1 last:pb-1 flex items-center justify-between gap-3 text-left hover:opacity-80 transition-opacity"
                  >
                    <div className="flex items-center gap-3 min-w-0">
                      <div
                        className={`w-9 h-9 rounded-xl flex items-center justify-center shrink-0 ${sec.iconBg}`}
                      >
                        <Icon className="w-4 h-4" aria-hidden="true" />
                      </div>
                      <div className="min-w-0">
                        <p className="text-sm font-semibold text-[#0E2421] truncate">
                          {item.label}
                        </p>
                        <p className="text-xs text-[#5D7A73] truncate">
                          {item.sub}
                        </p>
                      </div>
                    </div>
                    <ChevronRight className="w-4 h-4 text-[#5D7A73] shrink-0" />
                  </button>
                );
              })}
            </div>
          </section>
        ))}
      </div>
    </div>
  );
};

/* ---------------- APPOINTMENTS & BOOK APPOINTMENT ---------------- */
export const AppointmentsScreen: React.FC<{
  appointments: AppointmentItem[];
  onBookNew: () => void;
}> = ({ appointments, onBookNew }) => {
  const upcoming = appointments.filter((a) => a.status === "Scheduled");
  const history = appointments.filter((a) => a.status === "Completed");

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div className="space-y-1">
          <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
            Appointments
          </h1>
          <p className="text-sm text-[#4A6660]">
            Upcoming consultations and completed visit history.
          </p>
        </div>
        <button
          type="button"
          onClick={onBookNew}
          className="min-h-[44px] px-4 py-2 rounded-xl bg-[#E85D3F] hover:bg-[#D64B2E] text-white text-sm font-semibold inline-flex items-center gap-1.5 whitespace-nowrap shrink-0"
        >
          <Plus className="w-4 h-4" />
          <span>Book visit</span>
        </button>
      </div>

      <section className="space-y-3">
        <h2 className="text-sm font-semibold text-[#0F766E] flex items-center gap-2">
          <Calendar className="w-4 h-4" />
          <span>Upcoming ({upcoming.length})</span>
        </h2>
        <div className="space-y-3">
          {upcoming.map((apt) => (
            <div
              key={apt.id}
              className="bg-white border border-[#D4E3DF] rounded-2xl p-4 sm:p-5 flex items-center gap-4"
            >
              <div className="w-14 h-14 rounded-2xl bg-[#EBF7F4] text-[#0F766E] flex flex-col items-center justify-center shrink-0">
                <span className="text-[10px] font-semibold uppercase">{apt.monthShort}</span>
                <span className="text-xl font-bold font-mono tabular-nums leading-none mt-0.5">
                  {apt.dayNum}
                </span>
              </div>
              <div className="flex-1 min-w-0 space-y-1">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <p className="text-base font-semibold text-[#0E2421] truncate">
                    {apt.doctor} · {apt.specialty}
                  </p>
                  <span className="text-xs font-semibold text-[#0F766E]">
                    {apt.status}
                  </span>
                </div>
                <p className="text-xs sm:text-sm text-[#4A6660] flex items-center gap-1.5">
                  <MapPin className="w-3.5 h-3.5 shrink-0" />
                  <span>{apt.clinic}</span>
                  <span aria-hidden="true">·</span>
                  <Clock className="w-3.5 h-3.5 shrink-0" />
                  <span className="font-mono tabular-nums">{apt.timeLabel}</span>
                </p>
              </div>
            </div>
          ))}
        </div>
      </section>

      <section className="space-y-3">
        <h2 className="text-sm font-semibold text-[#4A6660] flex items-center gap-2">
          <Clock className="w-4 h-4" />
          <span>History ({history.length})</span>
        </h2>
        <div className="space-y-3">
          {history.map((apt) => (
            <div
              key={apt.id}
              className="bg-white border border-[#D4E3DF] rounded-2xl p-4 sm:p-5 flex items-center gap-4"
            >
              <div className="w-14 h-14 rounded-2xl bg-[#F4F8F7] text-[#4A6660] flex flex-col items-center justify-center shrink-0">
                <span className="text-[10px] font-semibold uppercase">{apt.monthShort}</span>
                <span className="text-xl font-bold font-mono tabular-nums leading-none mt-0.5">
                  {apt.dayNum}
                </span>
              </div>
              <div className="flex-1 min-w-0 space-y-1">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <p className="text-base font-semibold text-[#0E2421] truncate">
                    {apt.doctor} · {apt.specialty}
                  </p>
                  <span className="text-xs font-medium text-[#5D7A73]">
                    {apt.status}
                  </span>
                </div>
                <p className="text-xs sm:text-sm text-[#4A6660]">
                  {apt.clinic} · <span className="font-mono tabular-nums">{apt.timeLabel}</span>
                </p>
              </div>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
};

export const BookAppointmentScreen: React.FC<{
  onBack: () => void;
  onCreate: (apt: AppointmentItem) => void;
}> = ({ onBack, onCreate }) => {
  const [doctor, setDoctor] = useState("");
  const [specialty, setSpecialty] = useState("");
  const [clinic, setClinic] = useState("");
  const [dateTime, setDateTime] = useState("2026-12-22T10:30");
  const [remindMe, setRemindMe] = useState(true);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!doctor.trim()) return;
    const d = new Date(dateTime);
    const dayNum = Number.isNaN(d.getTime()) ? "22" : String(d.getDate()).padStart(2, "0");
    const monthShort = Number.isNaN(d.getTime())
      ? "DEC"
      : d.toLocaleDateString("en-US", { month: "short" }).toUpperCase();
    const dateLabel = Number.isNaN(d.getTime())
      ? "22 Dec 2026"
      : d.toLocaleDateString("en-GB", { day: "2-digit", month: "short", year: "numeric" });
    const timeLabel = Number.isNaN(d.getTime())
      ? "10:30 AM"
      : d.toLocaleTimeString("en-US", { hour: "2-digit", minute: "2-digit" });

    onCreate({
      id: `apt-${Date.now()}`,
      doctor: doctor.trim(),
      specialty: specialty.trim() || "General Consultation",
      clinic: clinic.trim() || "City Care Clinic",
      dateLabel,
      dayNum,
      monthShort,
      timeLabel,
      status: "Scheduled",
      remindMe,
    });
  };

  return (
    <div className="max-w-xl space-y-6">
      <button
        type="button"
        onClick={onBack}
        className="inline-flex items-center gap-1.5 text-sm font-medium text-[#0F766E] hover:underline min-h-[44px]"
      >
        <ArrowLeft className="w-4 h-4" />
        <span>Back to Appointments</span>
      </button>

      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          Book appointment
        </h1>
        <p className="text-sm text-[#4A6660]">
          Add an upcoming consultation and set an automatic reminder.
        </p>
      </div>

      <form
        onSubmit={handleSubmit}
        className="bg-white border border-[#D4E3DF] rounded-3xl p-6 space-y-4"
      >
        <div className="space-y-1.5">
          <label className="text-sm font-medium text-[#0E2421]">Doctor name</label>
          <input
            type="text"
            required
            value={doctor}
            onChange={(e) => setDoctor(e.target.value)}
            placeholder="Dr. Sharma"
            className="w-full h-12 px-4 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
          />
        </div>
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div className="space-y-1.5">
            <label className="text-sm font-medium text-[#0E2421]">Specialty</label>
            <input
              type="text"
              value={specialty}
              onChange={(e) => setSpecialty(e.target.value)}
              placeholder="Cardiology"
              className="w-full h-12 px-4 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
            />
          </div>
          <div className="space-y-1.5">
            <label className="text-sm font-medium text-[#0E2421]">Hospital / clinic</label>
            <input
              type="text"
              value={clinic}
              onChange={(e) => setClinic(e.target.value)}
              placeholder="Apollo Hospitals"
              className="w-full h-12 px-4 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
            />
          </div>
        </div>
        <div className="space-y-1.5">
          <label className="text-sm font-medium text-[#0E2421]">Date &amp; time</label>
          <input
            type="datetime-local"
            value={dateTime}
            onChange={(e) => setDateTime(e.target.value)}
            className="w-full h-12 px-4 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm font-mono"
          />
        </div>
        <label className="flex items-center justify-between py-2 cursor-pointer">
          <span className="text-sm font-medium text-[#0E2421]">Remind me</span>
          <input
            type="checkbox"
            checked={remindMe}
            onChange={(e) => setRemindMe(e.target.checked)}
            className="w-5 h-5 rounded text-[#0F766E] focus:ring-[#0F766E]"
          />
        </label>
        <button
          type="submit"
          className="w-full min-h-[48px] rounded-xl bg-[#0F766E] hover:bg-[#0B5A54] text-white font-semibold text-sm transition-colors"
        >
          Book appointment
        </button>
      </form>
    </div>
  );
};

/* ---------------- PHYSICAL ACTIVITIES ---------------- */
export const PhysicalActivitiesScreen: React.FC<{
  habits: ActivityHabit[];
  sessions: ActivitySession[];
  onAddSession: (s: ActivitySession) => void;
  onDeleteSession: (id: string) => void;
}> = ({ habits, sessions, onAddSession, onDeleteSession }) => {
  const [tab, setTab] = useState<"Log" | "Goals" | "Trends">("Log");
  const [showAdd, setShowAdd] = useState(false);
  const [title, setTitle] = useState("");
  const [category, setCategory] = useState<ActivitySession["category"]>("Aerobic");
  const [duration, setDuration] = useState("30");

  const totalMin = sessions.reduce((acc, s) => acc + s.durationMin, 0);

  const handleLog = (e: React.FormEvent) => {
    e.preventDefault();
    if (!title.trim()) return;
    onAddSession({
      id: `ses-${Date.now()}`,
      title: title.trim(),
      category,
      durationMin: Math.max(5, Number(duration) || 30),
      dateLabel: new Date().toLocaleDateString("en-GB", {
        day: "2-digit",
        month: "short",
        year: "numeric",
      }),
    });
    setTitle("");
    setShowAdd(false);
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div className="space-y-1">
          <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
            Physical Activities
          </h1>
          <p className="text-sm text-[#4A6660]">
            Weekly movement habits, targets, and logged workout sessions.
          </p>
        </div>
        <button
          type="button"
          onClick={() => setShowAdd(true)}
          className="min-h-[44px] px-4 py-2 rounded-xl bg-[#E85D3F] hover:bg-[#D64B2E] text-white text-sm font-semibold inline-flex items-center gap-1.5 whitespace-nowrap shrink-0"
        >
          <Plus className="w-4 h-4" />
          <span>Log activity</span>
        </button>
      </div>

      {/* Tabs */}
      <div className="grid grid-cols-3 gap-1 p-1 bg-[#EFF6F3] border border-[#DAE8E3] rounded-xl max-w-md">
        {(["Log", "Goals", "Trends"] as const).map((t) => (
          <button
            key={t}
            type="button"
            onClick={() => setTab(t)}
            className={`min-h-[40px] rounded-lg text-sm font-medium transition-colors whitespace-nowrap ${
              tab === t
                ? "bg-white text-[#0F766E] font-semibold shadow-xs"
                : "text-[#4A6660]"
            }`}
          >
            {t}
          </button>
        ))}
      </div>

      {tab === "Log" && (
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
          <section className="lg:col-span-5 space-y-3">
            <h2 className="text-base font-semibold text-[#0E2421]">
              Recurring habits
            </h2>
            <div className="space-y-3">
              {habits.map((h) => (
                <div
                  key={h.id}
                  className="bg-white border border-[#D4E3DF] rounded-2xl p-4 flex items-center gap-3.5"
                >
                  <div className="w-10 h-10 rounded-xl bg-[#EBF7F4] text-[#0F766E] flex items-center justify-center shrink-0">
                    <Repeat className="w-4 h-4" />
                  </div>
                  <div className="min-w-0">
                    <p className="text-sm font-semibold text-[#0E2421]">
                      {h.title}
                    </p>
                    <p className="text-xs text-[#4A6660]">
                      {h.category} · {h.cadence} · Since {h.since}
                    </p>
                  </div>
                </div>
              ))}
            </div>
          </section>

          <section className="lg:col-span-7 space-y-3">
            <h2 className="text-base font-semibold text-[#0E2421]">
              Session log ({sessions.length})
            </h2>
            <div className="space-y-3">
              {sessions.map((s) => (
                <div
                  key={s.id}
                  className="bg-white border border-[#D4E3DF] rounded-2xl p-4 flex items-center justify-between gap-3"
                >
                  <div className="flex items-center gap-3.5 min-w-0">
                    <div className="w-10 h-10 rounded-xl bg-[#FDF2F0] text-[#E85D3F] flex items-center justify-center shrink-0">
                      <Activity className="w-4 h-4" />
                    </div>
                    <div className="min-w-0">
                      <p className="text-sm font-semibold text-[#0E2421]">
                        {s.title}
                      </p>
                      <p className="text-xs text-[#4A6660] font-mono tabular-nums">
                        {s.category} · {s.durationMin} min · {s.dateLabel}
                      </p>
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() => onDeleteSession(s.id)}
                    aria-label={`Remove ${s.title}`}
                    className="min-h-[40px] min-w-[40px] flex items-center justify-center rounded-xl text-[#5D7A73] hover:text-[#9F2D19] hover:bg-[#FDF2F0] transition-colors shrink-0"
                  >
                    <Trash2 className="w-4 h-4" />
                  </button>
                </div>
              ))}
            </div>
          </section>
        </div>
      )}

      {tab === "Goals" && (
        <div className="bg-white border border-[#D4E3DF] rounded-2xl p-6 space-y-4 max-w-xl">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-semibold text-[#0E2421]">
              Weekly Cardio Target
            </h2>
            <span className="font-mono text-sm font-semibold text-[#0F766E] tabular-nums">
              {totalMin} / 150 min
            </span>
          </div>
          <div className="h-3 rounded-full bg-[#EFF6F3] overflow-hidden">
            <div
              className="h-full bg-[#0F766E] rounded-full transition-all"
              style={{ width: `${Math.min(100, Math.round((totalMin / 150) * 100))}%` }}
            />
          </div>
          <p className="text-xs text-[#4A6660]">
            WHO &amp; AHA preventive guideline recommends 150 minutes of moderate aerobic activity per week.
          </p>
        </div>
      )}

      {tab === "Trends" && (
        <div className="bg-white border border-[#D4E3DF] rounded-2xl p-6 space-y-3 max-w-xl">
          <h2 className="text-base font-semibold text-[#0E2421]">
            Consistency Summary
          </h2>
          <p className="text-sm text-[#4A6660]">
            You have logged <strong className="font-mono text-[#0E2421]">{totalMin} minutes</strong> across{" "}
            <strong className="font-mono text-[#0E2421]">{sessions.length} sessions</strong> this week, maintaining both Flexibility and Aerobic recurring habits.
          </p>
        </div>
      )}

      {showAdd && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 bg-[#0E2421]/45 backdrop-blur-xs flex items-center justify-center p-4"
        >
          <form
            onSubmit={handleLog}
            className="w-full max-w-md bg-white border border-[#D4E3DF] rounded-2xl p-6 shadow-xl space-y-4"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-semibold text-[#0E2421]">Log Session</h3>
              <button
                type="button"
                onClick={() => setShowAdd(false)}
                aria-label="Close modal"
                className="min-h-[44px] min-w-[44px] flex items-center justify-center rounded-lg text-[#4A6660]"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3">
              <input
                type="text"
                required
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="Activity name (e.g., Swimming)"
                className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
              />
              <div className="grid grid-cols-2 gap-3">
                <select
                  value={category}
                  onChange={(e) =>
                    setCategory(e.target.value as ActivitySession["category"])
                  }
                  className="h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                >
                  <option value="Aerobic">Aerobic</option>
                  <option value="Flexibility">Flexibility</option>
                  <option value="Strength">Strength</option>
                </select>
                <input
                  type="number"
                  min={5}
                  value={duration}
                  onChange={(e) => setDuration(e.target.value)}
                  placeholder="Minutes"
                  className="h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm font-mono"
                />
              </div>
            </div>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setShowAdd(false)}
                className="min-h-[44px] px-4 rounded-xl border border-[#D4E2DD] text-sm"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="min-h-[44px] px-5 rounded-xl bg-[#E85D3F] text-white text-sm font-semibold"
              >
                Save session
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
};

/* ---------------- HEALTH MAP SCREEN ---------------- */
export const HealthMapScreen: React.FC = () => {
  const [mode, setMode] = useState<"history" | "tests">("history");
  const [region, setRegion] = useState<"cardio" | "knee">("cardio");

  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          Health Map
        </h1>
        <p className="text-sm text-[#4A6660]">
          Organizes your recorded history and general screening guidance by body area.
        </p>
      </div>

      <div className="flex items-start gap-3 p-4 rounded-2xl bg-[#FEF7EC] border border-[#F3DFC1] text-xs sm:text-sm text-[#6B4B1F]">
        <Info className="w-4 h-4 mt-0.5 shrink-0" />
        <span>
          Informational body overview only — not a medical diagnosis. Discuss screening guidance with your clinician.
        </span>
      </div>

      {/* Single-line segmented toggle (never wraps "Recommended Tests"!) */}
      <div className="grid grid-cols-2 gap-1 p-1 bg-[#EFF6F3] border border-[#DAE8E3] rounded-xl max-w-md">
        <button
          type="button"
          onClick={() => setMode("history")}
          className={`min-h-[44px] px-3 rounded-lg text-xs sm:text-sm font-medium whitespace-nowrap transition-colors ${
            mode === "history"
              ? "bg-white text-[#0F766E] font-semibold shadow-xs"
              : "text-[#4A6660]"
          }`}
        >
          Medical History
        </button>
        <button
          type="button"
          onClick={() => setMode("tests")}
          className={`min-h-[44px] px-3 rounded-lg text-xs sm:text-sm font-medium whitespace-nowrap transition-colors ${
            mode === "tests"
              ? "bg-white text-[#0F766E] font-semibold shadow-xs"
              : "text-[#4A6660]"
          }`}
        >
          Recommended Tests
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-center">
        {/* Clean Anatomical Vector Silhouette */}
        <div className="lg:col-span-5 bg-white border border-[#D4E3DF] rounded-3xl p-6 flex items-center justify-center">
          <svg viewBox="0 0 220 340" className="w-52 h-auto" role="img" aria-label="Interactive body health map">
            {/* Head */}
            <circle cx="110" cy="36" r="22" fill="#D4ECE6" />
            {/* Torso */}
            <rect x="74" y="66" width="72" height="114" rx="22" fill="#D4ECE6" />
            {/* Left & Right Arms */}
            <rect x="40" y="70" width="24" height="96" rx="12" fill="#E4F3EF" />
            <rect x="156" y="70" width="24" height="96" rx="12" fill="#E4F3EF" />
            {/* Legs */}
            <rect x="76" y="188" width="28" height="132" rx="14" fill="#D4ECE6" />
            <rect x="116" y="188" width="28" height="132" rx="14" fill="#D4ECE6" />

            {/* Interactive Marker: Chest / Cardiovascular */}
            <g onClick={() => setRegion("cardio")} className="cursor-pointer">
              <circle
                cx="110"
                cy="108"
                r="16"
                fill={region === "cardio" ? "#E85D3F" : "#0F766E"}
                fillOpacity="0.18"
              />
              <circle
                cx="110"
                cy="108"
                r="8"
                fill={region === "cardio" ? "#E85D3F" : "#0F766E"}
                stroke="#FFFFFF"
                strokeWidth="2.5"
              />
            </g>

            {/* Interactive Marker: Right Knee / Mobility */}
            <g onClick={() => setRegion("knee")} className="cursor-pointer">
              <circle
                cx="90"
                cy="256"
                r="16"
                fill={region === "knee" ? "#E85D3F" : "#0F766E"}
                fillOpacity="0.18"
              />
              <circle
                cx="90"
                cy="256"
                r="8"
                fill={region === "knee" ? "#E85D3F" : "#0F766E"}
                stroke="#FFFFFF"
                strokeWidth="2.5"
              />
            </g>
          </svg>
        </div>

        {/* Region Details Panel */}
        <div className="lg:col-span-7 bg-white border border-[#D4E3DF] rounded-3xl p-6 space-y-4">
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => setRegion("cardio")}
              className={`min-h-[40px] px-3.5 rounded-xl text-xs font-semibold ${
                region === "cardio"
                  ? "bg-[#0F766E] text-white"
                  : "bg-[#EFF6F3] text-[#4A6660]"
              }`}
            >
              Chest &amp; Cardiovascular
            </button>
            <button
              type="button"
              onClick={() => setRegion("knee")}
              className={`min-h-[40px] px-3.5 rounded-xl text-xs font-semibold ${
                region === "knee"
                  ? "bg-[#0F766E] text-white"
                  : "bg-[#EFF6F3] text-[#4A6660]"
              }`}
            >
              Orthopedic &amp; Mobility
            </button>
          </div>

          {region === "cardio" ? (
            <div className="space-y-2">
              <h2 className="text-lg font-semibold text-[#0E2421]">
                {mode === "history"
                  ? "Cardiovascular & Chest History"
                  : "Recommended Heart Screenings"}
              </h2>
              <p className="text-sm text-[#4A6660] leading-relaxed">
                {mode === "history"
                  ? "Clear Chest X-Ray (Sep 15, 2026 · Fortis Imaging) and steady blood pressure improvement from 132/86 to 122/78 mmHg."
                  : "Annual resting blood pressure review, fasting lipid profile, and ECG checkup with Dr. Kavita Rao (Cardiology)."}
              </p>
            </div>
          ) : (
            <div className="space-y-2">
              <h2 className="text-lg font-semibold text-[#0E2421]">
                {mode === "history"
                  ? "Orthopedic Consultation History"
                  : "Mobility & Joint Guidance"}
              </h2>
              <p className="text-sm text-[#4A6660] leading-relaxed">
                {mode === "history"
                  ? "Completed orthopedic follow-up with Dr. Vikram Shah on Dec 04, 2026 at Narayana Health. Regular brisk walking and restorative yoga logged."
                  : "Maintain low-impact aerobic conditioning (walking, swimming) and annual Vitamin D3 level check."}
              </p>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

/* ---------------- PREVENTIVE CARE ---------------- */
export const PreventiveCareScreen: React.FC<{
  screenings: PreventiveScreening[];
  onToggleScreening: (id: string) => void;
}> = ({ screenings, onToggleScreening }) => {
  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          Preventive Care
        </h1>
        <p className="text-sm text-[#4A6660]">
          Routine screening reminders based on age and preventive health goals.
        </p>
      </div>

      <div className="flex items-start gap-3 p-4 rounded-2xl bg-[#FEF7EC] border border-[#F3DFC1] text-xs sm:text-sm text-[#6B4B1F]">
        <Info className="w-4 h-4 mt-0.5 shrink-0" />
        <span>
          General educational screening cadence — confirm your personalized schedule with your physician.
        </span>
      </div>

      <div className="space-y-3">
        {screenings.map((item) => (
          <div
            key={item.id}
            className="bg-white border border-[#D4E3DF] rounded-2xl p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4"
          >
            <div className="flex items-start gap-3.5 min-w-0">
              <div className="w-10 h-10 rounded-xl bg-[#EBF7F4] text-[#0F766E] flex items-center justify-center shrink-0">
                <Shield className="w-5 h-5" />
              </div>
              <div className="space-y-1 min-w-0">
                <p className="text-base font-semibold text-[#0E2421]">
                  {item.title}
                </p>
                <p className="text-sm text-[#4A6660] leading-relaxed">
                  {item.guidance} · <span className="font-medium text-[#0E2421]">{item.cadence}</span>
                </p>
              </div>
            </div>

            <button
              type="button"
              onClick={() => onToggleScreening(item.id)}
              className={`min-h-[44px] px-4 py-2 rounded-xl text-xs font-semibold inline-flex items-center justify-center gap-1.5 whitespace-nowrap shrink-0 self-start sm:self-center transition-colors ${
                item.completed
                  ? "bg-[#EFF6F3] text-[#0F766E] border border-[#CBE0D9]"
                  : "bg-[#0F766E] hover:bg-[#0B5A54] text-white"
              }`}
            >
              {item.completed && <Check className="w-3.5 h-3.5" />}
              <span>{item.completed ? "Completed" : "Mark done"}</span>
            </button>
          </div>
        ))}
      </div>
    </div>
  );
};

/* ---------------- HEALTH INSIGHTS ---------------- */
export const HealthInsightsScreen: React.FC<{
  insights: HealthInsightMetric[];
}> = ({ insights }) => {
  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          Health Insights
        </h1>
        <p className="text-sm text-[#4A6660]">
          Latest body composition, blood pressure, glucose, and sleep metrics.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        {insights.map((m) => {
          const min = Math.min(...m.trend);
          const max = Math.max(...m.trend);
          const range = max - min || 1;
          const pts = m.trend
            .map((val, idx) => {
              const x = (idx / (m.trend.length - 1)) * 96 + 4;
              const y = 30 - ((val - min) / range) * 22;
              return `${x},${y}`;
            })
            .join(" ");

          return (
            <div
              key={m.id}
              className="bg-white border border-[#D4E3DF] rounded-2xl p-5 flex items-center justify-between gap-4"
            >
              <div className="space-y-1.5 min-w-0">
                <div className="flex items-center gap-2 text-xs">
                  <span className="text-[#4A6660] font-medium">{m.label}</span>
                  <span aria-hidden="true" className="text-[#9CB3AD]">·</span>
                  <span
                    className={`font-semibold ${
                      m.status === "Watch"
                        ? "text-[#B45309]"
                        : "text-[#0F766E]"
                    }`}
                  >
                    {m.status}
                  </span>
                </div>
                <div className="flex items-baseline gap-1.5">
                  <span className="text-2xl font-semibold font-mono tabular-nums text-[#0E2421]">
                    {m.value}
                  </span>
                  <span className="text-xs text-[#5D7A73]">{m.unit}</span>
                </div>
                <p className="text-xs text-[#6E8781]">{m.dateLabel}</p>
              </div>

              <svg width="104" height="36" viewBox="0 0 104 36" className="shrink-0">
                <polyline
                  fill="none"
                  stroke={m.status === "Watch" ? "#D97706" : "#0F766E"}
                  strokeWidth="2.5"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  points={pts}
                />
              </svg>
            </div>
          );
        })}
      </div>
    </div>
  );
};

/* ---------------- HEALTHCARE NETWORK ---------------- */
export const HealthcareNetworkScreen: React.FC<{
  providers: NetworkProvider[];
}> = ({ providers }) => {
  const [search, setSearch] = useState("");
  const [filter, setFilter] = useState<"All" | NetworkProvider["type"]>("All");

  const visible = providers.filter((p) => {
    const matchType = filter === "All" || p.type === filter;
    const q = search.trim().toLowerCase();
    const matchText =
      !q || p.name.toLowerCase().includes(q) || p.detail.toLowerCase().includes(q);
    return matchType && matchText;
  });

  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          Healthcare Network
        </h1>
        <p className="text-sm text-[#4A6660]">
          Search accredited hospitals, neighborhood clinics, and specialists.
        </p>
      </div>

      <div className="space-y-3">
        <div className="relative">
          <Search className="w-4 h-4 text-[#5D7A73] absolute left-3.5 top-1/2 -translate-y-1/2" />
          <input
            type="search"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search hospitals, clinics, or doctors..."
            className="w-full h-12 pl-10 pr-4 bg-white border border-[#D4E3DF] rounded-xl text-sm"
          />
        </div>
        <div className="flex items-center gap-1.5 overflow-x-auto pb-1">
          {(["All", "Hospital", "Clinic", "Doctor"] as const).map((tab) => (
            <button
              key={tab}
              type="button"
              onClick={() => setFilter(tab)}
              className={`min-h-[40px] px-4 rounded-xl text-xs sm:text-sm font-medium whitespace-nowrap ${
                filter === tab
                  ? "bg-[#0F766E] text-white font-semibold"
                  : "bg-white border border-[#D4E3DF] text-[#4A6660]"
              }`}
            >
              {tab}
            </button>
          ))}
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {visible.map((item) => (
          <div
            key={item.id}
            className="bg-white border border-[#D4E3DF] rounded-2xl p-5 flex items-start gap-3.5"
          >
            <div className="w-10 h-10 rounded-xl bg-[#EBF7F4] text-[#0F766E] flex items-center justify-center shrink-0">
              {item.type === "Doctor" ? (
                <Stethoscope className="w-5 h-5" />
              ) : (
                <Building2 className="w-5 h-5" />
              )}
            </div>
            <div className="space-y-1 min-w-0">
              <p className="text-base font-semibold text-[#0E2421]">
                {item.name}
              </p>
              <p className="text-xs sm:text-sm text-[#4A6660]">{item.detail}</p>
              <p className="text-xs text-[#0F766E] font-medium">
                {item.type} · {item.distance}
              </p>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};

/* ---------------- HEALTH EDUCATION ---------------- */
export const HealthEducationScreen: React.FC<{
  articles: EducationArticle[];
}> = ({ articles }) => {
  const [tab, setTab] = useState<"Latest" | "Popular">("Popular");
  const [liked, setLiked] = useState<Record<string, boolean>>({});
  const [reading, setReading] = useState<EducationArticle | null>(null);

  const shown = articles.filter((a) => a.tab === tab);

  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          Health Education
        </h1>
        <p className="text-sm text-[#4A6660]">
          Clinician-reviewed wellness guides and preventive habit explainers.
        </p>
      </div>

      <div className="grid grid-cols-2 gap-1 p-1 bg-[#EFF6F3] border border-[#DAE8E3] rounded-xl max-w-xs">
        {(["Latest", "Popular"] as const).map((t) => (
          <button
            key={t}
            type="button"
            onClick={() => setTab(t)}
            className={`min-h-[40px] rounded-lg text-sm font-medium transition-colors ${
              tab === t
                ? "bg-white text-[#0F766E] font-semibold shadow-xs"
                : "text-[#4A6660]"
            }`}
          >
            {t}
          </button>
        ))}
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {shown.map((art) => {
          const isLiked = !!liked[art.id];
          return (
            <article
              key={art.id}
              className="bg-white border border-[#D4E3DF] rounded-3xl overflow-hidden flex flex-col"
            >
              {/* Bespoke Clinical Header Illustration (no empty broken placeholders!) */}
              <div className="h-36 bg-gradient-to-br from-[#EFF6F3] to-[#DCEEE8] p-5 flex items-center justify-between">
                <div className="space-y-1 max-w-[70%]">
                  <span className="text-xs font-semibold text-[#0F766E]">
                    {art.category}
                  </span>
                  <p className="text-xs text-[#4A6660]">{art.specialty}</p>
                </div>
                <svg width="72" height="72" viewBox="0 0 72 72" fill="none" aria-hidden="true">
                  <circle cx="36" cy="36" r="30" fill={art.accentColor} fillOpacity="0.14" />
                  <path
                    d="M16 38 H28 L33 24 L39 48 L44 33 L49 38 H56"
                    stroke={art.accentColor}
                    strokeWidth="3"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  />
                </svg>
              </div>

              <div className="p-5 flex-1 flex flex-col justify-between gap-4">
                <div className="space-y-2">
                  {/* Unboxed zero-overflow metadata */}
                  <p className="text-xs text-[#5D7A73]">
                    {art.category} · {art.dateLabel}
                  </p>
                  <h2
                    onClick={() => setReading(art)}
                    className="text-lg font-semibold text-[#0E2421] leading-snug cursor-pointer hover:text-[#0F766E]"
                  >
                    {art.title}
                  </h2>
                  <p className="text-sm text-[#4A6660] leading-relaxed">
                    {art.summary}
                  </p>
                </div>

                <div className="pt-3 border-t border-[#E8F0ED] flex items-center justify-between gap-2 text-xs text-[#4A6660]">
                  <span className="truncate font-medium">
                    {art.author} · {art.specialty}
                  </span>
                  <div className="flex items-center gap-3 shrink-0">
                    <button
                      type="button"
                      onClick={() =>
                        setLiked((prev) => ({ ...prev, [art.id]: !prev[art.id] }))
                      }
                      className={`inline-flex items-center gap-1 py-1 font-mono tabular-nums ${
                        isLiked ? "text-[#E85D3F] font-semibold" : "text-[#5D7A73]"
                      }`}
                    >
                      <Heart className={`w-3.5 h-3.5 ${isLiked ? "fill-current" : ""}`} />
                      <span>{art.likes + (isLiked ? 1 : 0)}</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => setReading(art)}
                      className="inline-flex items-center gap-1 text-[#0F766E] font-semibold"
                    >
                      <MessageSquare className="w-3.5 h-3.5" />
                      <span>Read</span>
                    </button>
                  </div>
                </div>
              </div>
            </article>
          );
        })}
      </div>

      {reading && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 bg-[#0E2421]/45 backdrop-blur-xs flex items-center justify-center p-4"
        >
          <div className="w-full max-w-lg bg-white border border-[#D4E3DF] rounded-2xl p-6 shadow-xl space-y-4">
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="text-xs text-[#0F766E] font-medium">
                  {reading.category} · {reading.dateLabel}
                </p>
                <h3 className="text-xl font-semibold text-[#0E2421] mt-1">
                  {reading.title}
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setReading(null)}
                aria-label="Close reader"
                className="min-h-[44px] min-w-[44px] flex items-center justify-center rounded-lg text-[#4A6660]"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <p className="text-xs text-[#5D7A73]">
              By {reading.author} · {reading.specialty}
            </p>
            <p className="text-sm text-[#354E48] leading-relaxed">
              {reading.summary} Consistent tracking over 4–6 weeks provides your care team with meaningful patterns rather than isolated single-day readings. Always review dosage or supplement changes at your next checkup.
            </p>
            <div className="flex justify-end">
              <button
                type="button"
                onClick={() => setReading(null)}
                className="min-h-[44px] px-5 rounded-xl bg-[#0F766E] text-white text-sm font-semibold"
              >
                Close
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

/* ---------------- INSURANCE ---------------- */
export const InsuranceScreen: React.FC<{
  policies: InsurancePolicy[];
  onAddPolicy: (p: InsurancePolicy) => void;
}> = ({ policies, onAddPolicy }) => {
  const [showAdd, setShowAdd] = useState(false);
  const [title, setTitle] = useState("");
  const [provider, setProvider] = useState("");
  const [policyNumber, setPolicyNumber] = useState("");
  const [sumInsured, setSumInsured] = useState("₹5,00,000");

  const handleAdd = (e: React.FormEvent) => {
    e.preventDefault();
    if (!title.trim() || !provider.trim()) return;
    onAddPolicy({
      id: `pol-${Date.now()}`,
      title: title.trim(),
      provider: provider.trim(),
      policyNumber: policyNumber.trim() || "HB-NEW-1001",
      sumInsured: sumInsured.trim() || "₹5,00,000",
      status: "Active",
    });
    setTitle("");
    setProvider("");
    setPolicyNumber("");
    setShowAdd(false);
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div className="space-y-1">
          <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
            Insurance
          </h1>
          <p className="text-sm text-[#4A6660]">
            Active health policies, policy IDs, and renewal alerts.
          </p>
        </div>
        <button
          type="button"
          onClick={() => setShowAdd(true)}
          className="min-h-[44px] px-4 py-2 rounded-xl bg-[#E85D3F] hover:bg-[#D64B2E] text-white text-sm font-semibold inline-flex items-center gap-1.5 whitespace-nowrap shrink-0"
        >
          <Plus className="w-4 h-4" />
          <span>Add policy</span>
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        {policies.map((p) => (
          <div
            key={p.id}
            className="bg-white border border-[#D4E3DF] rounded-2xl p-5 space-y-3"
          >
            <div className="flex items-start justify-between gap-3">
              <div className="space-y-0.5 min-w-0">
                <p className="text-base font-semibold text-[#0E2421]">
                  {p.title}
                </p>
                <p className="text-xs sm:text-sm text-[#4A6660]">{p.provider}</p>
              </div>
              <span
                className={`text-xs font-semibold whitespace-nowrap shrink-0 ${
                  p.status === "Active"
                    ? "text-[#0F766E]"
                    : p.status === "Expired"
                    ? "text-[#B91C1C]"
                    : "text-[#B45309]"
                }`}
              >
                {p.status}
              </span>
            </div>

            <div className="pt-3 border-t border-[#E8F0ED] flex items-center justify-between text-xs">
              <span className="font-mono text-[#5D7A73]">#{p.policyNumber}</span>
              <span className="font-mono font-semibold text-[#0E2421] tabular-nums">
                {p.sumInsured}
              </span>
            </div>
          </div>
        ))}
      </div>

      {showAdd && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 bg-[#0E2421]/45 backdrop-blur-xs flex items-center justify-center p-4"
        >
          <form
            onSubmit={handleAdd}
            className="w-full max-w-md bg-white border border-[#D4E3DF] rounded-2xl p-6 shadow-xl space-y-4"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-semibold text-[#0E2421]">Add Policy</h3>
              <button
                type="button"
                onClick={() => setShowAdd(false)}
                aria-label="Close modal"
                className="min-h-[44px] min-w-[44px] flex items-center justify-center rounded-lg text-[#4A6660]"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3">
              <input
                type="text"
                required
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="Plan name (e.g., Top-Up Health Cover)"
                className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
              />
              <input
                type="text"
                required
                value={provider}
                onChange={(e) => setProvider(e.target.value)}
                placeholder="Insurer (e.g., Niva Bupa)"
                className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
              />
              <div className="grid grid-cols-2 gap-3">
                <input
                  type="text"
                  value={policyNumber}
                  onChange={(e) => setPolicyNumber(e.target.value)}
                  placeholder="Policy #"
                  className="h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm font-mono"
                />
                <input
                  type="text"
                  value={sumInsured}
                  onChange={(e) => setSumInsured(e.target.value)}
                  placeholder="Sum insured"
                  className="h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm font-mono"
                />
              </div>
            </div>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setShowAdd(false)}
                className="min-h-[44px] px-4 rounded-xl border border-[#D4E2DD] text-sm"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="min-h-[44px] px-5 rounded-xl bg-[#E85D3F] text-white text-sm font-semibold"
              >
                Save policy
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
};

/* ---------------- SUBSCRIPTION & BILLING ---------------- */
export const SubscriptionScreen: React.FC = () => {
  const [plan, setPlan] = useState<"Free" | "Cloud">("Free");

  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          Subscription
        </h1>
        <p className="text-sm text-[#4A6660]">
          Choose the storage and family-sharing tier that fits your household.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div
          className={`bg-white rounded-3xl p-6 space-y-4 border ${
            plan === "Free" ? "border-[#0F766E] ring-2 ring-[#0F766E]/10" : "border-[#D4E3DF]"
          }`}
        >
          <div className="flex items-center justify-between">
            <h2 className="text-xl font-semibold text-[#0E2421]">Free</h2>
            <span className="text-xs font-semibold text-[#0F766E]">
              {plan === "Free" ? "Current plan" : "Personal"}
            </span>
          </div>
          <ul className="space-y-2.5 text-sm text-[#354E48]">
            <li className="flex items-center gap-2">
              <Check className="w-4 h-4 text-[#0F766E] shrink-0" />
              <span>Visits, records &amp; reminders</span>
            </li>
            <li className="flex items-center gap-2">
              <Check className="w-4 h-4 text-[#0F766E] shrink-0" />
              <span>Medication tracking &amp; adherence</span>
            </li>
            <li className="flex items-center gap-2">
              <Check className="w-4 h-4 text-[#0F766E] shrink-0" />
              <span>PDF export &amp; print summaries</span>
            </li>
          </ul>
        </div>

        <div
          className={`bg-white rounded-3xl p-6 space-y-4 border ${
            plan === "Cloud" ? "border-[#0F766E] ring-2 ring-[#0F766E]/10" : "border-[#D4E3DF]"
          }`}
        >
          <div className="flex items-center justify-between">
            <h2 className="text-xl font-semibold text-[#0E2421]">Cloud Family</h2>
            <span className="text-xs font-semibold text-[#0284C7]">
              {plan === "Cloud" ? "Active" : "Up to 5 members"}
            </span>
          </div>
          <ul className="space-y-2.5 text-sm text-[#354E48]">
            <li className="flex items-center gap-2">
              <Check className="w-4 h-4 text-[#0F766E] shrink-0" />
              <span>Up to 5 linked family members</span>
            </li>
            <li className="flex items-center gap-2">
              <Check className="w-4 h-4 text-[#0F766E] shrink-0" />
              <span>Unlimited encrypted cloud storage &amp; OCR</span>
            </li>
            <li className="flex items-center gap-2">
              <Check className="w-4 h-4 text-[#0F766E] shrink-0" />
              <span>Cross-device sync &amp; offline access</span>
            </li>
          </ul>
          <button
            type="button"
            onClick={() => setPlan(plan === "Cloud" ? "Free" : "Cloud")}
            className="w-full min-h-[44px] rounded-xl bg-[#0F766E] hover:bg-[#0B5A54] text-white text-sm font-semibold transition-colors"
          >
            {plan === "Cloud" ? "Switch to Free" : "Upgrade to Cloud"}
          </button>
        </div>
      </div>

      <section className="bg-white border border-[#D4E3DF] rounded-2xl p-5 space-y-3">
        <h3 className="text-sm font-semibold text-[#0E2421]">Billing History</h3>
        <div className="flex flex-wrap items-center justify-between gap-2 py-2 border-t border-[#E8F0ED] text-sm">
          <div>
            <p className="font-medium text-[#0E2421]">Cloud plan — Monthly</p>
            <p className="text-xs text-[#5D7A73] font-mono">05 Nov 2026 · Paid</p>
          </div>
          <span className="text-xs font-semibold text-[#0F766E]">Receipt ready</span>
        </div>
      </section>
    </div>
  );
};

/* ---------------- NOTIFICATIONS ---------------- */
export const NotificationsScreen: React.FC<{
  notifications: NotificationItem[];
  onMarkAllRead: () => void;
}> = ({ notifications, onMarkAllRead }) => {
  const unread = notifications.filter((n) => n.unread);
  const earlier = notifications.filter((n) => !n.unread);

  const getIcon = (cat: NotificationItem["category"]) => {
    if (cat === "medication") return <Pill className="w-4 h-4 text-[#0F766E]" />;
    if (cat === "visit") return <Calendar className="w-4 h-4 text-[#0284C7]" />;
    if (cat === "insight") return <TrendingUp className="w-4 h-4 text-[#0F766E]" />;
    return <Shield className="w-4 h-4 text-[#4A6660]" />;
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div className="space-y-1">
          <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
            Notifications
          </h1>
          <p className="text-sm text-[#4A6660]">
            Medication reminders, appointment alerts, and security updates.
          </p>
        </div>
        {unread.length > 0 && (
          <button
            type="button"
            onClick={onMarkAllRead}
            className="min-h-[44px] px-4 py-2 rounded-xl bg-white border border-[#D4E3DF] hover:bg-[#EFF6F3] text-[#0F766E] text-xs font-semibold inline-flex items-center gap-1.5 whitespace-nowrap shrink-0"
          >
            <CheckCheck className="w-4 h-4" />
            <span>Mark all read</span>
          </button>
        )}
      </div>

      {unread.length > 0 && (
        <section className="space-y-3">
          <h2 className="text-xs font-semibold uppercase tracking-wide text-[#0F766E]">
            Unread ({unread.length})
          </h2>
          <div className="space-y-2.5">
            {unread.map((n) => (
              <div
                key={n.id}
                className="bg-white border border-[#CBE0D9] rounded-2xl p-4 flex items-start justify-between gap-3"
              >
                <div className="flex items-start gap-3 min-w-0">
                  <div className="w-9 h-9 rounded-xl bg-[#EBF7F4] flex items-center justify-center shrink-0">
                    {getIcon(n.category)}
                  </div>
                  <div className="space-y-0.5 min-w-0">
                    <p className="text-sm font-semibold text-[#0E2421]">{n.title}</p>
                    <p className="text-xs sm:text-sm text-[#4A6660]">{n.detail}</p>
                    <p className="text-[11px] text-[#6E8781]">{n.timeLabel}</p>
                  </div>
                </div>
                <span className="w-2.5 h-2.5 rounded-full bg-[#0F766E] mt-2 shrink-0" />
              </div>
            ))}
          </div>
        </section>
      )}

      <section className="space-y-3">
        <h2 className="text-xs font-semibold uppercase tracking-wide text-[#5D7A73]">
          Earlier ({earlier.length})
        </h2>
        <div className="space-y-2.5">
          {earlier.map((n) => (
            <div
              key={n.id}
              className="bg-white border border-[#E4EFEA] rounded-2xl p-4 flex items-start gap-3 opacity-85"
            >
              <div className="w-9 h-9 rounded-xl bg-[#F4F8F7] flex items-center justify-center shrink-0">
                {getIcon(n.category)}
              </div>
              <div className="space-y-0.5 min-w-0">
                <p className="text-sm font-semibold text-[#0E2421]">{n.title}</p>
                <p className="text-xs sm:text-sm text-[#4A6660]">{n.detail}</p>
                <p className="text-[11px] text-[#6E8781]">{n.timeLabel}</p>
              </div>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
};

/* ---------------- SETTINGS ---------------- */
export const SettingsScreen: React.FC<{
  profile: PatientProfile;
  onUpdateProfile: (p: PatientProfile) => void;
  onNavigate: (screen: AppScreenId) => void;
  onSignOut: () => void;
}> = ({ profile, onUpdateProfile, onNavigate, onSignOut }) => {
  const [confirmDelete, setConfirmDelete] = useState(false);

  return (
    <div className="space-y-6 max-w-2xl">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          Settings
        </h1>
        <p className="text-sm text-[#4A6660]">
          Account details, family sharing permissions, and security controls.
        </p>
      </div>

      {/* Account Group */}
      <section className="bg-white border border-[#D4E3DF] rounded-3xl p-5 space-y-2">
        <h2 className="text-xs font-semibold uppercase tracking-wide text-[#5D7A73] px-1">
          Account
        </h2>
        <div className="divide-y divide-[#E8F0ED]">
          <button
            type="button"
            onClick={() => onNavigate("my_health")}
            className="w-full py-3.5 px-1 flex items-center justify-between gap-3 text-left"
          >
            <div className="flex items-center gap-3 min-w-0">
              <User className="w-5 h-5 text-[#4A6660] shrink-0" />
              <div>
                <p className="text-sm font-semibold text-[#0E2421]">My profile</p>
                <p className="text-xs text-[#5D7A73]">
                  Edit name, contact details, and medical basics
                </p>
              </div>
            </div>
            <ChevronRight className="w-4 h-4 text-[#5D7A73] shrink-0" />
          </button>

          <button
            type="button"
            onClick={() => onNavigate("family")}
            className="w-full py-3.5 px-1 flex items-center justify-between gap-3 text-left"
          >
            <div className="flex items-center gap-3 min-w-0">
              <Users className="w-5 h-5 text-[#4A6660] shrink-0" />
              <div>
                <p className="text-sm font-semibold text-[#0E2421]">
                  Family permissions
                </p>
                <p className="text-xs text-[#5D7A73]">
                  Manage who can view your shared records
                </p>
              </div>
            </div>
            <ChevronRight className="w-4 h-4 text-[#5D7A73] shrink-0" />
          </button>

          <button
            type="button"
            onClick={onSignOut}
            className="w-full py-3.5 px-1 flex items-center justify-between gap-3 text-left"
          >
            <div className="flex items-center gap-3 min-w-0">
              <LogOut className="w-5 h-5 text-[#0F766E] shrink-0" />
              <div>
                <p className="text-sm font-semibold text-[#0F766E]">Sign out</p>
                <p className="text-xs text-[#5D7A73]">
                  Return to passwordless login screen
                </p>
              </div>
            </div>
            <ChevronRight className="w-4 h-4 text-[#5D7A73] shrink-0" />
          </button>

          <button
            type="button"
            onClick={() => setConfirmDelete(true)}
            className="w-full py-3.5 px-1 flex items-center justify-between gap-3 text-left"
          >
            <div className="flex items-center gap-3 min-w-0">
              <Trash2 className="w-5 h-5 text-[#B91C1C] shrink-0" />
              <div>
                <p className="text-sm font-semibold text-[#B91C1C]">
                  Delete account
                </p>
                <p className="text-xs text-[#5D7A73]">
                  Clear locally stored profile and health record data
                </p>
              </div>
            </div>
            <ChevronRight className="w-4 h-4 text-[#5D7A73] shrink-0" />
          </button>
        </div>
      </section>

      {/* Privacy & Security */}
      <section className="bg-white border border-[#D4E3DF] rounded-3xl p-5 space-y-2">
        <h2 className="text-xs font-semibold uppercase tracking-wide text-[#5D7A73] px-1">
          Privacy &amp; security
        </h2>
        <div className="divide-y divide-[#E8F0ED]">
          <label className="py-3.5 px-1 flex items-center justify-between gap-4 cursor-pointer">
            <div className="flex items-center gap-3 min-w-0">
              <Fingerprint className="w-5 h-5 text-[#0F766E] shrink-0" />
              <div>
                <p className="text-sm font-semibold text-[#0E2421]">
                  Biometric lock
                </p>
                <p className="text-xs text-[#5D7A73]">
                  Require fingerprint or face unlock to open the app
                </p>
              </div>
            </div>
            <input
              type="checkbox"
              checked={profile.biometricLock}
              onChange={(e) =>
                onUpdateProfile({ ...profile, biometricLock: e.target.checked })
              }
              className="w-5 h-5 rounded text-[#0F766E] focus:ring-[#0F766E]"
            />
          </label>

          <div className="py-3.5 px-1 flex items-center justify-between gap-3">
            <div className="flex items-center gap-3 min-w-0">
              <Lock className="w-5 h-5 text-[#4A6660] shrink-0" />
              <div>
                <p className="text-sm font-semibold text-[#0E2421]">
                  Consent management
                </p>
                <p className="text-xs text-[#5D7A73]">
                  {profile.consentAccepted
                    ? "Active · HIPAA-aligned data processing consent granted"
                    : "Pending consent"}
                </p>
              </div>
            </div>
            <span className="text-xs font-semibold text-[#0F766E]">Active</span>
          </div>
        </div>
      </section>

      {confirmDelete && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 bg-[#0E2421]/45 backdrop-blur-xs flex items-center justify-center p-4"
        >
          <div className="w-full max-w-sm bg-white border border-[#D4E3DF] rounded-2xl p-6 shadow-xl space-y-4">
            <div className="flex items-center gap-2 text-[#B91C1C]">
              <AlertTriangle className="w-5 h-5" />
              <h3 className="text-lg font-semibold">Reset Health Buxus?</h3>
            </div>
            <p className="text-sm text-[#4A6660]">
              This will clear your local session and saved device preferences and return you to the sign-in screen.
            </p>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setConfirmDelete(false)}
                className="min-h-[44px] px-4 rounded-xl border border-[#D4E2DD] text-sm"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => {
                  localStorage.clear();
                  setConfirmDelete(false);
                  onSignOut();
                }}
                className="min-h-[44px] px-4 rounded-xl bg-[#B91C1C] text-white text-sm font-semibold"
              >
                Clear &amp; Sign out
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
