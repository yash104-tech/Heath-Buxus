import React, { useState } from "react";
import {
  Activity,
  Bell,
  Calendar,
  Check,
  ChevronRight,
  FileText,
  Heart,
  Pill,
  Plus,
  ShieldAlert,
  Sparkles,
  User,
  Users,
  X,
} from "lucide-react";
import type {
  AppScreenId,
  AppointmentItem,
  MedicationDose,
  PatientProfile,
  VitalPoint,
} from "../types/health";

interface HomeScreenProps {
  profile: PatientProfile;
  medications: MedicationDose[];
  onToggleMedication: (id: string) => void;
  appointments: AppointmentItem[];
  unreadCount: number;
  onNavigate: (screen: AppScreenId) => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({
  profile,
  medications,
  onToggleMedication,
  appointments,
  unreadCount,
  onNavigate,
}) => {
  const nextVisit =
    appointments.find((a) => a.status === "Scheduled") || appointments[0];
  const takenCount = medications.filter((m) => m.takenToday).length;

  return (
    <div className="space-y-6">
      {/* Hero Clinical Banner */}
      <section className="rounded-3xl bg-gradient-to-br from-[#0B5E5A] via-[#0F766E] to-[#0284C7] text-white p-6 sm:p-8 shadow-sm">
        <div className="flex items-start justify-between gap-4">
          <div className="space-y-1.5">
            <p className="text-xs sm:text-sm text-[#CFFAFE] font-medium">
              Good morning · Personal Care Record
            </p>
            <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight">
              {profile.firstName} {profile.lastName}
            </h1>
          </div>
          <button
            type="button"
            onClick={() => onNavigate("notifications")}
            aria-label={`Notifications, ${unreadCount} unread`}
            className="relative min-h-[44px] min-w-[44px] rounded-2xl bg-white/15 hover:bg-white/25 transition-colors flex items-center justify-center shrink-0"
          >
            <Bell className="w-5 h-5" />
            {unreadCount > 0 && (
              <span className="absolute -top-1 -right-1 min-w-[20px] h-5 px-1 rounded-full bg-[#E85D3F] text-white text-[11px] font-mono font-semibold flex items-center justify-center tabular-nums">
                {unreadCount}
              </span>
            )}
          </button>
        </div>

        {/* Clean Unboxed Daily Summary Strip */}
        <div className="mt-6 pt-5 border-t border-white/15 grid grid-cols-3 gap-4 text-left">
          <div>
            <p className="text-[11px] text-[#CFFAFE]">Medications</p>
            <p className="text-base sm:text-lg font-semibold font-mono tabular-nums mt-0.5">
              {takenCount}/{medications.length} taken
            </p>
          </div>
          <div>
            <p className="text-[11px] text-[#CFFAFE]">Latest BP</p>
            <p className="text-base sm:text-lg font-semibold font-mono tabular-nums mt-0.5">
              122/78
            </p>
          </div>
          <div>
            <p className="text-[11px] text-[#CFFAFE]">BMI Status</p>
            <p className="text-base sm:text-lg font-semibold font-mono tabular-nums mt-0.5">
              24.2 · Healthy
            </p>
          </div>
        </div>
      </section>

      {/* Main 2-Column Overview Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Next Appointment Card */}
        <section className="lg:col-span-6 bg-white border border-[#D4E3DF] rounded-2xl p-5 sm:p-6 flex flex-col justify-between gap-5">
          <div className="space-y-4">
            <div className="flex items-center justify-between gap-2">
              <div className="flex items-center gap-2.5">
                <div className="w-9 h-9 rounded-xl bg-[#EBF7F4] text-[#0F766E] flex items-center justify-center shrink-0">
                  <Calendar className="w-4 h-4" aria-hidden="true" />
                </div>
                <h2 className="text-base font-semibold text-[#0E2421]">
                  Next appointment
                </h2>
              </div>
              <button
                type="button"
                onClick={() => onNavigate("appointments")}
                className="text-xs font-semibold text-[#0F766E] hover:underline whitespace-nowrap py-1"
              >
                View all
              </button>
            </div>

            {nextVisit ? (
              <div className="flex items-start gap-4 pt-1">
                <div className="w-14 h-14 rounded-2xl bg-[#F4FAF8] border border-[#DAE8E3] flex flex-col items-center justify-center shrink-0">
                  <span className="text-[10px] font-semibold uppercase text-[#0F766E]">
                    {nextVisit.monthShort}
                  </span>
                  <span className="text-xl font-bold font-mono tabular-nums text-[#0E2421] leading-none mt-0.5">
                    {nextVisit.dayNum}
                  </span>
                </div>
                <div className="space-y-1 min-w-0">
                  <p className="text-base font-semibold text-[#0E2421] truncate">
                    {nextVisit.doctor}
                  </p>
                  <p className="text-sm text-[#4A6660]">
                    {nextVisit.specialty} · {nextVisit.clinic}
                  </p>
                  <p className="text-xs font-mono tabular-nums text-[#0F766E] font-medium">
                    {nextVisit.dateLabel} · {nextVisit.timeLabel}
                  </p>
                </div>
              </div>
            ) : (
              <p className="text-sm text-[#4A6660]">No upcoming visits scheduled.</p>
            )}
          </div>

          <div className="pt-3 border-t border-[#E8F0ED] flex items-center justify-between gap-3">
            <span className="text-xs text-[#5D7A73]">
              Reminder alert enabled
            </span>
            <button
              type="button"
              onClick={() => onNavigate("book_appointment")}
              className="min-h-[40px] px-4 py-2 rounded-xl bg-[#EFF6F3] hover:bg-[#E1EFEA] text-[#0F766E] text-xs font-semibold transition-colors whitespace-nowrap"
            >
              Book new visit
            </button>
          </div>
        </section>

        {/* Today's Medications Card */}
        <section className="lg:col-span-6 bg-white border border-[#D4E3DF] rounded-2xl p-5 sm:p-6 space-y-4">
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2.5">
              <div className="w-9 h-9 rounded-xl bg-[#FDF2F0] text-[#E85D3F] flex items-center justify-center shrink-0">
                <Pill className="w-4 h-4" aria-hidden="true" />
              </div>
              <h2 className="text-base font-semibold text-[#0E2421]">
                Today&apos;s medications
              </h2>
            </div>
            <span className="text-xs font-mono tabular-nums text-[#4A6660]">
              {takenCount} of {medications.length} done
            </span>
          </div>

          <div className="divide-y divide-[#E8F0ED]">
            {medications.map((med) => (
              <div
                key={med.id}
                className="py-3 first:pt-1 last:pb-0 flex items-center justify-between gap-3"
              >
                <div className="min-w-0">
                  <p
                    className={`text-sm font-semibold ${
                      med.takenToday
                        ? "text-[#5D7A73] line-through"
                        : "text-[#0E2421]"
                    }`}
                  >
                    {med.name} · {med.dosage}
                  </p>
                  <p className="text-xs text-[#5D7A73]">
                    {med.frequency} · {med.timeSlot}
                  </p>
                </div>
                <button
                  type="button"
                  onClick={() => onToggleMedication(med.id)}
                  className={`min-h-[40px] px-3.5 py-1.5 rounded-xl text-xs font-semibold transition-colors inline-flex items-center gap-1.5 whitespace-nowrap shrink-0 ${
                    med.takenToday
                      ? "bg-[#EFF6F3] text-[#0F766E] border border-[#CBE0D9]"
                      : "bg-[#E85D3F] hover:bg-[#D64B2E] text-white"
                  }`}
                >
                  {med.takenToday && <Check className="w-3.5 h-3.5" />}
                  <span>{med.takenToday ? "Taken" : "Mark taken"}</span>
                </button>
              </div>
            ))}
          </div>
        </section>
      </div>

      {/* Explore Section — Clean single-line tiles, zero truncation */}
      <section className="space-y-3">
        <h2 className="text-base font-semibold text-[#0E2421]">Explore care</h2>
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-3.5">
          {[
            {
              id: "my_health" as AppScreenId,
              label: "My Health",
              subtitle: "Vitals & history",
              icon: Heart,
              tint: "bg-[#EBF7F4] text-[#0F766E]",
            },
            {
              id: "records" as AppScreenId,
              label: "Records",
              subtitle: "Labs & scans",
              icon: FileText,
              tint: "bg-[#EEF6FB] text-[#0284C7]",
            },
            {
              id: "assistant" as AppScreenId,
              label: "Care Assistant",
              subtitle: "Prepare for visits",
              icon: Sparkles,
              tint: "bg-[#EFF6F3] text-[#0B5E5A]",
            },
            {
              id: "family" as AppScreenId,
              label: "Family & Doctors",
              subtitle: "Shared access",
              icon: Users,
              tint: "bg-[#FDF2F0] text-[#E85D3F]",
            },
          ].map((tile) => {
            const Icon = tile.icon;
            return (
              <button
                key={tile.id}
                type="button"
                onClick={() => onNavigate(tile.id)}
                className="bg-white hover:bg-[#F9FCFB] border border-[#D4E3DF] hover:border-[#0F766E]/40 rounded-2xl p-4 text-left transition-all flex items-center gap-3 min-h-[76px]"
              >
                <div
                  className={`w-10 h-10 rounded-xl flex items-center justify-center shrink-0 ${tile.tint}`}
                >
                  <Icon className="w-5 h-5" aria-hidden="true" />
                </div>
                <div className="min-w-0">
                  <p className="text-sm font-semibold text-[#0E2421] whitespace-nowrap truncate">
                    {tile.label}
                  </p>
                  <p className="text-xs text-[#5D7A73] truncate">
                    {tile.subtitle}
                  </p>
                </div>
              </button>
            );
          })}
        </div>
      </section>
    </div>
  );
};

interface MyHealthScreenProps {
  profile: PatientProfile;
  onUpdateProfile: (profile: PatientProfile) => void;
  vitalSeries: VitalPoint[];
  onAddVital: (point: VitalPoint) => void;
}

export const MyHealthScreen: React.FC<MyHealthScreenProps> = ({
  profile,
  onUpdateProfile,
  vitalSeries,
  onAddVital,
}) => {
  const [editModal, setEditModal] = useState<"personal" | "conditions" | "vital" | null>(null);
  const [draftProfile, setDraftProfile] = useState<PatientProfile>(profile);
  const [systolicInput, setSystolicInput] = useState("120");
  const [diastolicInput, setDiastolicInput] = useState("78");
  const [bmiInput, setBmiInput] = useState("24.1");
  const [selectedIndex, setSelectedIndex] = useState(vitalSeries.length - 1);

  const latest = vitalSeries[vitalSeries.length - 1];
  const activePoint = vitalSeries[selectedIndex] || latest;

  // Responsive SVG chart geometry
  const width = 460;
  const height = 170;
  const padX = 28;
  const padY = 20;
  const plotW = width - padX * 2;
  const plotH = height - padY * 2;

  const minVal = 65;
  const maxVal = 145;
  const toX = (idx: number) =>
    vitalSeries.length <= 1
      ? padX + plotW / 2
      : padX + (idx / (vitalSeries.length - 1)) * plotW;
  const toY = (val: number) =>
    padY + plotH - ((val - minVal) / (maxVal - minVal)) * plotH;

  const sysPath = vitalSeries
    .map((pt, i) => `${i === 0 ? "M" : "L"} ${toX(i)} ${toY(pt.systolic)}`)
    .join(" ");
  const diaPath = vitalSeries
    .map((pt, i) => `${i === 0 ? "M" : "L"} ${toX(i)} ${toY(pt.diastolic)}`)
    .join(" ");

  const handleSaveProfile = (e: React.FormEvent) => {
    e.preventDefault();
    onUpdateProfile({
      ...draftProfile,
      fullName: `${draftProfile.firstName.trim()} ${draftProfile.lastName.trim()}`,
    });
    setEditModal(null);
  };

  const handleLogVital = (e: React.FormEvent) => {
    e.preventDefault();
    const sys = Math.min(180, Math.max(80, Number(systolicInput) || 120));
    const dia = Math.min(120, Math.max(50, Number(diastolicInput) || 78));
    const bmi = Math.min(45, Math.max(14, Number(bmiInput) || 24.1));
    const today = new Date().toLocaleDateString("en-US", {
      month: "short",
      day: "2-digit",
    });
    onAddVital({ date: today, systolic: sys, diastolic: dia, bmi });
    setSelectedIndex(vitalSeries.length);
    setEditModal(null);
  };

  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
          My Health
        </h1>
        <p className="text-sm text-[#4A6660]">
          Personal demographics, vital trend history, and medical background.
        </p>
      </div>

      {/* Personal Details Row */}
      <button
        type="button"
        onClick={() => {
          setDraftProfile(profile);
          setEditModal("personal");
        }}
        className="w-full bg-white hover:bg-[#F9FCFB] border border-[#D4E3DF] rounded-2xl p-5 flex items-center justify-between gap-4 text-left transition-colors"
      >
        <div className="flex items-center gap-3.5 min-w-0">
          <div className="w-11 h-11 rounded-xl bg-[#EBF7F4] text-[#0F766E] flex items-center justify-center shrink-0">
            <User className="w-5 h-5" aria-hidden="true" />
          </div>
          <div className="space-y-0.5 min-w-0">
            <p className="text-base font-semibold text-[#0E2421]">
              Personal Details
            </p>
            <p className="text-sm text-[#4A6660] truncate">
              {profile.fullName} · {profile.age} yrs · {profile.bloodType}
            </p>
          </div>
        </div>
        <ChevronRight className="w-5 h-5 text-[#5D7A73] shrink-0" />
      </button>

      {/* Clinical Vitals Chart Card */}
      <section className="bg-white border border-[#D4E3DF] rounded-2xl p-5 sm:p-6 space-y-5">
        <div className="flex items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-[#FDF2F0] text-[#E85D3F] flex items-center justify-center shrink-0">
              <Activity className="w-5 h-5" aria-hidden="true" />
            </div>
            <div>
              <h2 className="text-base font-semibold text-[#0E2421]">
                Clinical Vitals
              </h2>
              <p className="text-xs text-[#5D7A73]">
                Tap any data point to inspect reading
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={() => setEditModal("vital")}
            aria-label="Log new vital reading"
            className="min-h-[44px] px-3.5 py-2 rounded-xl bg-[#EFF6F3] hover:bg-[#E1EFEA] text-[#0F766E] text-xs font-semibold inline-flex items-center gap-1.5 whitespace-nowrap shrink-0"
          >
            <Plus className="w-4 h-4" />
            <span>Log reading</span>
          </button>
        </div>

        {/* Highlighted Metrics */}
        <div className="grid grid-cols-2 sm:grid-cols-3 gap-4 p-4 rounded-2xl bg-[#F7FAF9] border border-[#E4EFEA]">
          <div>
            <p className="text-xs text-[#5D7A73]">Selected BP ({activePoint.date})</p>
            <p className="text-xl font-semibold font-mono tabular-nums text-[#0E2421] mt-0.5">
              {activePoint.systolic}/{activePoint.diastolic}{" "}
              <span className="text-xs font-sans font-normal text-[#5D7A73]">
                mmHg
              </span>
            </p>
          </div>
          <div>
            <p className="text-xs text-[#5D7A73]">Latest BMI</p>
            <p className="text-xl font-semibold font-mono tabular-nums text-[#0F766E] mt-0.5">
              {activePoint.bmi}{" "}
              <span className="text-xs font-sans font-normal text-[#5D7A73]">
                Healthy
              </span>
            </p>
          </div>
          <div className="col-span-2 sm:col-span-1 flex sm:flex-col justify-between sm:justify-center gap-1 text-xs">
            <span className="inline-flex items-center gap-1.5 text-[#0F766E] font-medium">
              <span className="w-2.5 h-2.5 rounded-full bg-[#0F766E]" />
              Systolic BP
            </span>
            <span className="inline-flex items-center gap-1.5 text-[#0284C7] font-medium">
              <span className="w-2.5 h-2.5 rounded-full bg-[#0284C7]" />
              Diastolic BP
            </span>
          </div>
        </div>

        {/* Multi-Point SVG Trend Chart */}
        <div className="w-full overflow-x-auto">
          <svg
            viewBox={`0 0 ${width} ${height}`}
            className="w-full min-w-[320px] h-auto"
            role="img"
            aria-label="Blood pressure trend chart"
          >
            {[80, 100, 120, 140].map((tick) => (
              <g key={tick}>
                <line
                  x1={padX}
                  y1={toY(tick)}
                  x2={width - padX}
                  y2={toY(tick)}
                  stroke="#E8F0ED"
                  strokeDasharray="3 3"
                />
                <text
                  x={4}
                  y={toY(tick) + 4}
                  fontSize="10"
                  fill="#6E8781"
                  fontFamily="JetBrains Mono, monospace"
                >
                  {tick}
                </text>
              </g>
            ))}

            <path
              d={sysPath}
              fill="none"
              stroke="#0F766E"
              strokeWidth="2.5"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
            <path
              d={diaPath}
              fill="none"
              stroke="#0284C7"
              strokeWidth="2.5"
              strokeLinecap="round"
              strokeLinejoin="round"
            />

            {vitalSeries.map((pt, i) => {
              const isSelected = i === selectedIndex;
              return (
                <g
                  key={`${pt.date}-${i}`}
                  onClick={() => setSelectedIndex(i)}
                  className="cursor-pointer"
                >
                  <circle
                    cx={toX(i)}
                    cy={toY(pt.systolic)}
                    r={isSelected ? 6 : 4}
                    fill={isSelected ? "#E85D3F" : "#0F766E"}
                    stroke="#FFFFFF"
                    strokeWidth="2"
                  />
                  <circle
                    cx={toX(i)}
                    cy={toY(pt.diastolic)}
                    r={isSelected ? 6 : 4}
                    fill={isSelected ? "#E85D3F" : "#0284C7"}
                    stroke="#FFFFFF"
                    strokeWidth="2"
                  />
                  <text
                    x={toX(i)}
                    y={height - 2}
                    textAnchor="middle"
                    fontSize="10"
                    fill={isSelected ? "#0E2421" : "#6E8781"}
                    fontWeight={isSelected ? "700" : "400"}
                  >
                    {pt.date}
                  </text>
                </g>
              );
            })}
          </svg>
        </div>
      </section>

      {/* Conditions, History, Allergies & Habits */}
      <button
        type="button"
        onClick={() => {
          setDraftProfile(profile);
          setEditModal("conditions");
        }}
        className="w-full bg-white hover:bg-[#F9FCFB] border border-[#D4E3DF] rounded-2xl p-5 flex items-center justify-between gap-4 text-left transition-colors"
      >
        <div className="flex items-start gap-3.5 min-w-0">
          <div className="w-11 h-11 rounded-xl bg-[#EEF6FB] text-[#0284C7] flex items-center justify-center shrink-0">
            <ShieldAlert className="w-5 h-5" aria-hidden="true" />
          </div>
          <div className="space-y-1 min-w-0">
            <p className="text-base font-semibold text-[#0E2421]">
              Conditions, History, Allergies &amp; Habits
            </p>
            <p className="text-sm text-[#4A6660] leading-relaxed">
              {profile.conditions} · Allergies: {profile.allergies}
            </p>
          </div>
        </div>
        <ChevronRight className="w-5 h-5 text-[#5D7A73] shrink-0" />
      </button>

      {/* Edit Modals */}
      {editModal && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 bg-[#0E2421]/45 backdrop-blur-xs flex items-center justify-center p-4"
        >
          <div className="w-full max-w-md bg-white border border-[#D4E3DF] rounded-2xl p-6 shadow-xl space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-semibold text-[#0E2421]">
                {editModal === "personal"
                  ? "Edit Personal Details"
                  : editModal === "vital"
                  ? "Log Blood Pressure & BMI"
                  : "Update Conditions & Allergies"}
              </h3>
              <button
                type="button"
                onClick={() => setEditModal(null)}
                aria-label="Close modal"
                className="min-h-[44px] min-w-[44px] flex items-center justify-center rounded-lg text-[#4A6660] hover:bg-[#EFF6F3]"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            {editModal === "personal" && (
              <form onSubmit={handleSaveProfile} className="space-y-3.5">
                <div className="grid grid-cols-2 gap-3">
                  <div className="space-y-1">
                    <label className="text-xs font-medium text-[#4A6660]">First name</label>
                    <input
                      type="text"
                      value={draftProfile.firstName}
                      onChange={(e) =>
                        setDraftProfile({ ...draftProfile, firstName: e.target.value })
                      }
                      className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                    />
                  </div>
                  <div className="space-y-1">
                    <label className="text-xs font-medium text-[#4A6660]">Last name</label>
                    <input
                      type="text"
                      value={draftProfile.lastName}
                      onChange={(e) =>
                        setDraftProfile({ ...draftProfile, lastName: e.target.value })
                      }
                      className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                    />
                  </div>
                </div>
                <div className="grid grid-cols-2 gap-3">
                  <div className="space-y-1">
                    <label className="text-xs font-medium text-[#4A6660]">Blood Type</label>
                    <input
                      type="text"
                      value={draftProfile.bloodType}
                      onChange={(e) =>
                        setDraftProfile({ ...draftProfile, bloodType: e.target.value })
                      }
                      className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm font-mono"
                    />
                  </div>
                  <div className="space-y-1">
                    <label className="text-xs font-medium text-[#4A6660]">Emergency Contact</label>
                    <input
                      type="text"
                      value={draftProfile.emergencyContact}
                      onChange={(e) =>
                        setDraftProfile({
                          ...draftProfile,
                          emergencyContact: e.target.value,
                        })
                      }
                      className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm font-mono"
                    />
                  </div>
                </div>
                <div className="flex justify-end gap-2 pt-2">
                  <button
                    type="button"
                    onClick={() => setEditModal(null)}
                    className="min-h-[44px] px-4 rounded-xl border border-[#D4E2DD] text-sm text-[#4A6660]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="min-h-[44px] px-5 rounded-xl bg-[#0F766E] text-white text-sm font-semibold"
                  >
                    Save changes
                  </button>
                </div>
              </form>
            )}

            {editModal === "conditions" && (
              <form onSubmit={handleSaveProfile} className="space-y-3.5">
                <div className="space-y-1">
                  <label className="text-xs font-medium text-[#4A6660]">
                    Known Conditions &amp; History
                  </label>
                  <input
                    type="text"
                    value={draftProfile.conditions}
                    onChange={(e) =>
                      setDraftProfile({ ...draftProfile, conditions: e.target.value })
                    }
                    className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                  />
                </div>
                <div className="space-y-1">
                  <label className="text-xs font-medium text-[#4A6660]">Allergies</label>
                  <input
                    type="text"
                    value={draftProfile.allergies}
                    onChange={(e) =>
                      setDraftProfile({ ...draftProfile, allergies: e.target.value })
                    }
                    className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                  />
                </div>
                <div className="flex justify-end gap-2 pt-2">
                  <button
                    type="button"
                    onClick={() => setEditModal(null)}
                    className="min-h-[44px] px-4 rounded-xl border border-[#D4E2DD] text-sm text-[#4A6660]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="min-h-[44px] px-5 rounded-xl bg-[#0F766E] text-white text-sm font-semibold"
                  >
                    Save
                  </button>
                </div>
              </form>
            )}

            {editModal === "vital" && (
              <form onSubmit={handleLogVital} className="space-y-3.5">
                <div className="grid grid-cols-3 gap-3">
                  <div className="space-y-1">
                    <label className="text-xs font-medium text-[#4A6660]">Systolic</label>
                    <input
                      type="number"
                      value={systolicInput}
                      onChange={(e) => setSystolicInput(e.target.value)}
                      className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm font-mono"
                    />
                  </div>
                  <div className="space-y-1">
                    <label className="text-xs font-medium text-[#4A6660]">Diastolic</label>
                    <input
                      type="number"
                      value={diastolicInput}
                      onChange={(e) => setDiastolicInput(e.target.value)}
                      className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm font-mono"
                    />
                  </div>
                  <div className="space-y-1">
                    <label className="text-xs font-medium text-[#4A6660]">BMI</label>
                    <input
                      type="number"
                      step="0.1"
                      value={bmiInput}
                      onChange={(e) => setBmiInput(e.target.value)}
                      className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm font-mono"
                    />
                  </div>
                </div>
                <div className="flex justify-end gap-2 pt-2">
                  <button
                    type="button"
                    onClick={() => setEditModal(null)}
                    className="min-h-[44px] px-4 rounded-xl border border-[#D4E2DD] text-sm text-[#4A6660]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="min-h-[44px] px-5 rounded-xl bg-[#E85D3F] text-white text-sm font-semibold"
                  >
                    Add reading
                  </button>
                </div>
              </form>
            )}
          </div>
        </div>
      )}
    </div>
  );
};
