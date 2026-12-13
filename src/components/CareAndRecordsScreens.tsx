import React, { useState } from "react";
import {
  AlertCircle,
  ArrowUp,
  ChevronRight,
  FileText,
  FlaskConical,
  Info,
  Link2,
  Link2Off,
  Loader2,
  Pill,
  Plus,
  Scan,
  Search,
  Sparkles,
  Stethoscope,
  UserPlus,
  Users,
  X,
} from "lucide-react";
import type {
  ChatMessage,
  FamilyConnection,
  MedicalRecordItem,
} from "../types/health";

/* ---------------- CARE ASSISTANT SCREEN ---------------- */
interface AssistantScreenProps {
  contextSummary: string;
}

const SUGGESTED_PROMPTS = [
  "Explain my last lab report",
  "What should I ask at my Dermatology visit?",
  "Tips for taking Metformin 500mg consistently",
];

export const AssistantScreen: React.FC<AssistantScreenProps> = ({
  contextSummary,
}) => {
  const [messages, setMessages] = useState<ChatMessage[]>([
    {
      id: "welcome-1",
      role: "assistant",
      content:
        "Hi, I'm your Health Buxus Care Assistant. I can explain medical terms, help you prepare questions for a doctor's visit, and share general wellness guidance. I don't diagnose conditions or change prescriptions.",
      timestamp: "Now",
    },
  ]);
  const [input, setInput] = useState("");
  const [isSending, setIsSending] = useState(false);

  const sendMessage = async (text: string) => {
    const trimmed = text.trim();
    if (!trimmed || isSending) return;

    const userMsg: ChatMessage = {
      id: `user-${Date.now()}`,
      role: "user",
      content: trimmed,
      timestamp: "Just now",
    };

    setMessages((prev) => [...prev, userMsg]);
    setInput("");
    setIsSending(true);

    try {
      const res = await fetch("/api/assistant/chat", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          message: trimmed,
          contextSummary,
        }),
      });
      const data = (await res.json()) as { reply?: string; error?: string };

      if (!res.ok || !data.reply) {
        setMessages((prev) => [
          ...prev,
          {
            id: `err-${Date.now()}`,
            role: "assistant",
            content: data.error || "Unable to reach Care Assistant right now.",
            timestamp: "Now",
            error: true,
          },
        ]);
        return;
      }

      setMessages((prev) => [
        ...prev,
        {
          id: `ai-${Date.now()}`,
          role: "assistant",
          content: data.reply || "",
          timestamp: "Now",
        },
      ]);
    } catch {
      setMessages((prev) => [
        ...prev,
        {
          id: `err-${Date.now()}`,
          role: "assistant",
          content: "Network error while contacting Care Assistant.",
          timestamp: "Now",
          error: true,
        },
      ]);
    } finally {
      setIsSending(false);
    }
  };

  return (
    <div className="space-y-5 flex flex-col">
      <div className="space-y-1">
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421] flex items-center gap-2.5">
          <Sparkles className="w-6 h-6 text-[#0F766E]" aria-hidden="true" />
          <span>Care Assistant</span>
        </h1>
        <p className="text-sm text-[#4A6660]">
          Understand medical terms and prepare thoughtful questions before appointments.
        </p>
      </div>

      {/* Clinical Guardrail Banner */}
      <div className="flex items-start gap-3 p-4 rounded-2xl bg-[#EEF6FB] border border-[#CFE4F2] text-xs sm:text-sm text-[#1E3A5F] leading-relaxed">
        <Info className="w-4 h-4 mt-0.5 shrink-0 text-[#0284C7]" aria-hidden="true" />
        <span>
          Informational support only — never a substitute for professional medical diagnosis or emergency care.
        </span>
      </div>

      {/* Conversation Thread */}
      <div className="bg-white border border-[#D4E3DF] rounded-3xl p-5 sm:p-6 space-y-4 min-h-[320px] max-h-[460px] overflow-y-auto">
        {messages.map((msg) => (
          <div
            key={msg.id}
            className={`flex ${
              msg.role === "user" ? "justify-end" : "justify-start"
            }`}
          >
            <div
              className={`max-w-[85%] rounded-2xl px-4 py-3 text-sm leading-relaxed space-y-1 ${
                msg.role === "user"
                  ? "bg-[#0F766E] text-white"
                  : msg.error
                  ? "bg-[#FDF2F0] border border-[#F3C5BC] text-[#9F2D19]"
                  : "bg-[#F7FAF9] border border-[#E4EFEA] text-[#0E2421]"
              }`}
            >
              {msg.error && (
                <div className="flex items-center gap-1.5 text-xs font-semibold">
                  <AlertCircle className="w-3.5 h-3.5" />
                  <span>Configuration notice</span>
                </div>
              )}
              <p className="whitespace-pre-wrap">{msg.content}</p>
            </div>
          </div>
        ))}
        {isSending && (
          <div className="flex justify-start">
            <div className="rounded-2xl px-4 py-3 bg-[#F7FAF9] border border-[#E4EFEA] text-sm text-[#4A6660] inline-flex items-center gap-2">
              <Loader2 className="w-4 h-4 animate-spin text-[#0F766E]" />
              <span>Preparing explanation...</span>
            </div>
          </div>
        )}
      </div>

      {/* Wrap-safe quick suggestion buttons */}
      <div className="flex flex-wrap gap-2">
        {SUGGESTED_PROMPTS.map((prompt) => (
          <button
            key={prompt}
            type="button"
            onClick={() => void sendMessage(prompt)}
            className="min-h-[40px] px-3.5 py-2 rounded-xl bg-white hover:bg-[#EFF6F3] border border-[#D4E3DF] text-xs sm:text-sm font-medium text-[#0E2421] transition-colors text-left"
          >
            {prompt}
          </button>
        ))}
      </div>

      {/* Composer */}
      <form
        onSubmit={(e) => {
          e.preventDefault();
          void sendMessage(input);
        }}
        className="flex items-center gap-2.5 bg-white border border-[#D4E3DF] rounded-2xl p-2"
      >
        <input
          type="text"
          value={input}
          onChange={(e) => setInput(e.target.value)}
          placeholder="Ask a health or visit-prep question..."
          className="flex-1 h-11 px-3 bg-transparent text-sm text-[#0E2421] placeholder:text-[#7E9690] focus:outline-none"
        />
        <button
          type="submit"
          disabled={isSending || !input.trim()}
          aria-label="Send message"
          className="min-h-[44px] min-w-[44px] rounded-xl bg-[#0F766E] hover:bg-[#0B5A54] disabled:opacity-40 text-white flex items-center justify-center transition-colors shrink-0"
        >
          <ArrowUp className="w-4 h-4" />
        </button>
      </form>
    </div>
  );
};

/* ---------------- MEDICAL RECORDS SCREEN ---------------- */
interface RecordsScreenProps {
  records: MedicalRecordItem[];
  onAddRecord: (rec: MedicalRecordItem) => void;
}

export const RecordsScreen: React.FC<RecordsScreenProps> = ({
  records,
  onAddRecord,
}) => {
  const [query, setQuery] = useState("");
  const [filter, setFilter] = useState<"All" | MedicalRecordItem["category"]>("All");
  const [selectedRecord, setSelectedRecord] = useState<MedicalRecordItem | null>(null);
  const [showAdd, setShowAdd] = useState(false);

  const [newTitle, setNewTitle] = useState("");
  const [newCategory, setNewCategory] =
    useState<MedicalRecordItem["category"]>("Lab Report");
  const [newProvider, setNewProvider] = useState("");
  const [newSummary, setNewSummary] = useState("");

  const filtered = records.filter((r) => {
    const matchesFilter = filter === "All" || r.category === filter;
    const q = query.trim().toLowerCase();
    const matchesSearch =
      !q ||
      r.title.toLowerCase().includes(q) ||
      r.provider.toLowerCase().includes(q) ||
      r.category.toLowerCase().includes(q);
    return matchesFilter && matchesSearch;
  });

  const handleCreate = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newTitle.trim()) return;
    onAddRecord({
      id: `rec-${Date.now()}`,
      title: newTitle.trim(),
      category: newCategory,
      dateLabel: new Date().toLocaleDateString("en-US", {
        month: "short",
        day: "2-digit",
        year: "numeric",
      }),
      provider: newProvider.trim() || "Personal Upload",
      summary: newSummary.trim() || "Uploaded directly to Health Buxus.",
    });
    setNewTitle("");
    setNewProvider("");
    setNewSummary("");
    setShowAdd(false);
  };

  const getIcon = (cat: MedicalRecordItem["category"]) => {
    if (cat === "Lab Report") return <FlaskConical className="w-4 h-4 text-[#0284C7]" />;
    if (cat === "Prescription") return <Pill className="w-4 h-4 text-[#E85D3F]" />;
    return <Scan className="w-4 h-4 text-[#0F766E]" />;
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div className="space-y-1">
          <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
            Medical Records
          </h1>
          <p className="text-sm text-[#4A6660]">
            Lab reports, prescriptions, and diagnostic imaging in one place.
          </p>
        </div>
        <button
          type="button"
          onClick={() => setShowAdd(true)}
          className="min-h-[44px] px-4 py-2 rounded-xl bg-[#E85D3F] hover:bg-[#D64B2E] text-white text-sm font-semibold inline-flex items-center gap-1.5 whitespace-nowrap shrink-0"
        >
          <Plus className="w-4 h-4" />
          <span>Add record</span>
        </button>
      </div>

      {/* Search & Single-Line Filter Tabs */}
      <div className="space-y-3">
        <div className="relative">
          <Search
            className="w-4 h-4 text-[#5D7A73] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
            aria-hidden="true"
          />
          <input
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search by title, provider, or type..."
            className="w-full h-12 pl-10 pr-4 bg-white border border-[#D4E3DF] rounded-xl text-sm text-[#0E2421] placeholder:text-[#7E9690] focus:outline-none focus:border-[#0F766E]"
          />
        </div>

        <div className="flex items-center gap-1.5 overflow-x-auto pb-1">
          {(["All", "Lab Report", "Prescription", "Scan / Imaging"] as const).map(
            (tab) => (
              <button
                key={tab}
                type="button"
                onClick={() => setFilter(tab)}
                className={`min-h-[40px] px-3.5 py-1.5 rounded-xl text-xs sm:text-sm font-medium transition-colors whitespace-nowrap shrink-0 ${
                  filter === tab
                    ? "bg-[#0F766E] text-white font-semibold"
                    : "bg-white border border-[#D4E3DF] text-[#4A6660] hover:text-[#0E2421]"
                }`}
              >
                {tab}
              </button>
            )
          )}
        </div>
      </div>

      {/* Records List — Clean single-line metadata */}
      {filtered.length === 0 ? (
        <div className="bg-white border border-[#D4E3DF] rounded-2xl p-8 text-center space-y-2">
          <FileText className="w-8 h-8 text-[#5D7A73] mx-auto" />
          <p className="text-sm font-semibold text-[#0E2421]">No matching records</p>
          <p className="text-xs text-[#4A6660]">
            Clear your search or add a new lab report or prescription.
          </p>
        </div>
      ) : (
        <div className="space-y-3">
          {filtered.map((rec) => (
            <button
              key={rec.id}
              type="button"
              onClick={() => setSelectedRecord(rec)}
              className="w-full bg-white hover:bg-[#F9FCFB] border border-[#D4E3DF] rounded-2xl p-4 sm:p-5 flex items-center justify-between gap-4 text-left transition-colors"
            >
              <div className="flex items-center gap-3.5 min-w-0">
                <div className="w-10 h-10 rounded-xl bg-[#F4FAF8] border border-[#E4EFEA] flex items-center justify-center shrink-0">
                  {getIcon(rec.category)}
                </div>
                <div className="space-y-1 min-w-0">
                  <p className="text-sm sm:text-base font-semibold text-[#0E2421] truncate">
                    {rec.title}
                  </p>
                  <p className="text-xs text-[#5D7A73] truncate">
                    {rec.category} · {rec.dateLabel} · {rec.provider}
                  </p>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-[#5D7A73] shrink-0" />
            </button>
          ))}
        </div>
      )}

      {/* Detail Modal */}
      {selectedRecord && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 bg-[#0E2421]/45 backdrop-blur-xs flex items-center justify-center p-4"
        >
          <div className="w-full max-w-md bg-white border border-[#D4E3DF] rounded-2xl p-6 shadow-xl space-y-4">
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="text-xs text-[#0F766E] font-medium">
                  {selectedRecord.category} · {selectedRecord.dateLabel}
                </p>
                <h3 className="text-lg font-semibold text-[#0E2421] mt-1">
                  {selectedRecord.title}
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setSelectedRecord(null)}
                aria-label="Close modal"
                className="min-h-[44px] min-w-[44px] flex items-center justify-center rounded-lg text-[#4A6660] hover:bg-[#EFF6F3]"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <p className="text-xs text-[#5D7A73]">Provider: {selectedRecord.provider}</p>
            <p className="text-sm text-[#354E48] leading-relaxed p-4 rounded-xl bg-[#F7FAF9] border border-[#E4EFEA]">
              {selectedRecord.summary}
            </p>
            <div className="flex justify-end">
              <button
                type="button"
                onClick={() => setSelectedRecord(null)}
                className="min-h-[44px] px-5 rounded-xl bg-[#0F766E] text-white text-sm font-semibold"
              >
                Done
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Add Record Modal */}
      {showAdd && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 bg-[#0E2421]/45 backdrop-blur-xs flex items-center justify-center p-4"
        >
          <form
            onSubmit={handleCreate}
            className="w-full max-w-md bg-white border border-[#D4E3DF] rounded-2xl p-6 shadow-xl space-y-4"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-semibold text-[#0E2421]">
                Add Medical Record
              </h3>
              <button
                type="button"
                onClick={() => setShowAdd(false)}
                aria-label="Close modal"
                className="min-h-[44px] min-w-[44px] flex items-center justify-center rounded-lg text-[#4A6660] hover:bg-[#EFF6F3]"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3">
              <div className="space-y-1">
                <label className="text-xs font-medium text-[#4A6660]">Document title</label>
                <input
                  type="text"
                  required
                  value={newTitle}
                  onChange={(e) => setNewTitle(e.target.value)}
                  placeholder="e.g., Lipid Profile Report"
                  className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                />
              </div>
              <div className="space-y-1">
                <label className="text-xs font-medium text-[#4A6660]">Category</label>
                <select
                  value={newCategory}
                  onChange={(e) =>
                    setNewCategory(e.target.value as MedicalRecordItem["category"])
                  }
                  className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                >
                  <option value="Lab Report">Lab Report</option>
                  <option value="Prescription">Prescription</option>
                  <option value="Scan / Imaging">Scan / Imaging</option>
                </select>
              </div>
              <div className="space-y-1">
                <label className="text-xs font-medium text-[#4A6660]">Clinic or doctor</label>
                <input
                  type="text"
                  value={newProvider}
                  onChange={(e) => setNewProvider(e.target.value)}
                  placeholder="e.g., Apollo Diagnostics"
                  className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                />
              </div>
              <div className="space-y-1">
                <label className="text-xs font-medium text-[#4A6660]">Notes / Summary</label>
                <textarea
                  rows={2}
                  value={newSummary}
                  onChange={(e) => setNewSummary(e.target.value)}
                  placeholder="Key findings or medication notes..."
                  className="w-full p-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                />
              </div>
            </div>
            <div className="flex justify-end gap-2 pt-1">
              <button
                type="button"
                onClick={() => setShowAdd(false)}
                className="min-h-[44px] px-4 rounded-xl border border-[#D4E2DD] text-sm text-[#4A6660]"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="min-h-[44px] px-5 rounded-xl bg-[#E85D3F] text-white text-sm font-semibold"
              >
                Save record
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
};

/* ---------------- FAMILY & CARE TEAM SCREEN ---------------- */
interface FamilyScreenProps {
  connections: FamilyConnection[];
  onToggleAccess: (id: string) => void;
  onAddConnection: (conn: FamilyConnection) => void;
}

export const FamilyScreen: React.FC<FamilyScreenProps> = ({
  connections,
  onToggleAccess,
  onAddConnection,
}) => {
  const [showAdd, setShowAdd] = useState(false);
  const [showOtherInfo, setShowOtherInfo] = useState(false);
  const [name, setName] = useState("");
  const [relation, setRelation] = useState("");
  const [kind, setKind] = useState<"family" | "doctor">("family");

  const handleAdd = (e: React.FormEvent) => {
    e.preventDefault();
    if (!name.trim()) return;
    onAddConnection({
      id: `conn-${Date.now()}`,
      name: name.trim(),
      relation: relation.trim() || (kind === "doctor" ? "Specialist" : "Family"),
      kind,
      sharedAccess: true,
    });
    setName("");
    setRelation("");
    setShowAdd(false);
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-4">
        <div className="space-y-1">
          <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight text-[#0E2421]">
            Family &amp; Care Team
          </h1>
          <p className="text-sm text-[#4A6660]">
            Manage trusted family members and linked clinicians who can view shared records.
          </p>
        </div>
        <button
          type="button"
          onClick={() => setShowAdd(true)}
          className="min-h-[44px] px-4 py-2 rounded-xl bg-[#E85D3F] hover:bg-[#D64B2E] text-white text-sm font-semibold inline-flex items-center gap-1.5 whitespace-nowrap shrink-0"
        >
          <UserPlus className="w-4 h-4" />
          <span>Invite</span>
        </button>
      </div>

      {/* Other Primary Connections Banner */}
      <button
        type="button"
        onClick={() => setShowOtherInfo((prev) => !prev)}
        className="w-full bg-white hover:bg-[#F9FCFB] border border-[#D4E3DF] rounded-2xl p-5 flex items-center justify-between gap-4 text-left transition-colors"
      >
        <div className="flex items-center gap-3.5 min-w-0">
          <div className="w-10 h-10 rounded-xl bg-[#EEF6FB] text-[#0284C7] flex items-center justify-center shrink-0">
            <Users className="w-5 h-5" />
          </div>
          <div className="min-w-0">
            <p className="text-sm sm:text-base font-semibold text-[#0E2421]">
              Other Primary Connections
            </p>
            <p className="text-xs sm:text-sm text-[#4A6660]">
              View family accounts linked to another primary caregiver
            </p>
          </div>
        </div>
        <ChevronRight className="w-5 h-5 text-[#5D7A73] shrink-0" />
      </button>

      {showOtherInfo && (
        <div className="p-4 rounded-2xl bg-[#F4FAF8] border border-[#CBE0D9] text-sm text-[#354E48]">
          No external primary caregiver links are currently active. You can invite a spouse, parent, or specialist anytime using the Invite button above.
        </div>
      )}

      {/* Active Connections */}
      <div className="space-y-3">
        <h2 className="text-sm font-semibold text-[#0E2421]">
          Active Connections ({connections.length})
        </h2>
        <div className="space-y-3">
          {connections.map((conn) => (
            <div
              key={conn.id}
              className="bg-white border border-[#D4E3DF] rounded-2xl p-4 sm:p-5 flex items-center justify-between gap-4"
            >
              <div className="flex items-center gap-3.5 min-w-0">
                <div
                  className={`w-10 h-10 rounded-xl flex items-center justify-center shrink-0 ${
                    conn.kind === "doctor"
                      ? "bg-[#FDF2F0] text-[#E85D3F]"
                      : "bg-[#EBF7F4] text-[#0F766E]"
                  }`}
                >
                  {conn.kind === "doctor" ? (
                    <Stethoscope className="w-5 h-5" />
                  ) : (
                    <Users className="w-5 h-5" />
                  )}
                </div>
                <div className="min-w-0">
                  <p className="text-sm sm:text-base font-semibold text-[#0E2421] truncate">
                    {conn.name}
                  </p>
                  <p className="text-xs sm:text-sm text-[#4A6660] truncate">
                    {conn.relation}
                    {conn.organization ? ` · ${conn.organization}` : ""}
                  </p>
                </div>
              </div>

              <button
                type="button"
                onClick={() => onToggleAccess(conn.id)}
                className={`min-h-[40px] px-3.5 py-1.5 rounded-xl text-xs font-semibold inline-flex items-center gap-1.5 whitespace-nowrap shrink-0 transition-colors ${
                  conn.sharedAccess
                    ? "bg-[#EFF6F3] text-[#0F766E] border border-[#CBE0D9]"
                    : "bg-[#F7FAF9] text-[#5D7A73] border border-[#D4E3DF]"
                }`}
              >
                {conn.sharedAccess ? (
                  <>
                    <Link2 className="w-3.5 h-3.5" />
                    <span>Shared</span>
                  </>
                ) : (
                  <>
                    <Link2Off className="w-3.5 h-3.5" />
                    <span>Paused</span>
                  </>
                )}
              </button>
            </div>
          ))}
        </div>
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
              <h3 className="text-lg font-semibold text-[#0E2421]">
                Invite Family or Doctor
              </h3>
              <button
                type="button"
                onClick={() => setShowAdd(false)}
                aria-label="Close modal"
                className="min-h-[44px] min-w-[44px] flex items-center justify-center rounded-lg text-[#4A6660] hover:bg-[#EFF6F3]"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3">
              <div className="grid grid-cols-2 gap-2 p-1 bg-[#EFF6F3] rounded-xl">
                <button
                  type="button"
                  onClick={() => setKind("family")}
                  className={`min-h-[40px] rounded-lg text-xs font-semibold ${
                    kind === "family"
                      ? "bg-white text-[#0F766E] shadow-xs"
                      : "text-[#4A6660]"
                  }`}
                >
                  Family Member
                </button>
                <button
                  type="button"
                  onClick={() => setKind("doctor")}
                  className={`min-h-[40px] rounded-lg text-xs font-semibold ${
                    kind === "doctor"
                      ? "bg-white text-[#0F766E] shadow-xs"
                      : "text-[#4A6660]"
                  }`}
                >
                  Doctor / Clinic
                </button>
              </div>
              <div className="space-y-1">
                <label className="text-xs font-medium text-[#4A6660]">Full name</label>
                <input
                  type="text"
                  required
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  placeholder={kind === "doctor" ? "Dr. Meera Iyer" : "Rohan Narayan"}
                  className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                />
              </div>
              <div className="space-y-1">
                <label className="text-xs font-medium text-[#4A6660]">
                  {kind === "doctor" ? "Specialty & Hospital" : "Relationship"}
                </label>
                <input
                  type="text"
                  value={relation}
                  onChange={(e) => setRelation(e.target.value)}
                  placeholder={kind === "doctor" ? "Endocrinology · Fortis" : "Father"}
                  className="w-full h-11 px-3 rounded-xl bg-[#F7FAF9] border border-[#D4E2DD] text-sm"
                />
              </div>
            </div>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setShowAdd(false)}
                className="min-h-[44px] px-4 rounded-xl border border-[#D4E2DD] text-sm text-[#4A6660]"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="min-h-[44px] px-5 rounded-xl bg-[#E85D3F] text-white text-sm font-semibold"
              >
                Send invite
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
};
