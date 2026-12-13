import React, { useEffect, useRef, useState } from "react";
import { AnimatePresence, motion } from "motion/react";
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  Calendar,
  Check,
  Fingerprint,
  HeartPulse,
  HelpCircle,
  Loader2,
  Lock,
  Mail,
  Phone,
  RefreshCw,
  ShieldCheck,
  Smartphone,
  User,
  X,
} from "lucide-react";
import { COUNTRY_DIAL_CODES } from "../data/healthPresets";
import type {
  AuthStep,
  OtpSessionState,
  PatientProfile,
  PatientSession,
  SignInMode,
} from "../types/health";

interface AuthFlowPanelProps {
  mode: SignInMode;
  onModeChange: (mode: SignInMode) => void;
  step: AuthStep;
  onStepChange: (step: AuthStep) => void;
  onAuthenticated: (session: PatientSession) => void;
  savedPasskeyUser: PatientSession | null;
  medicalProfile: PatientProfile;
  onUpdateProfile: (profile: PatientProfile) => void;
  embedded?: boolean;
}

function formatPhoneByDial(raw: string, dial: string): string {
  const digits = raw.replace(/\D/g, "").slice(0, 15);
  if (!digits) return "";
  if (dial === "+1") {
    if (digits.length <= 3) return digits;
    if (digits.length <= 6) return `(${digits.slice(0, 3)}) ${digits.slice(3)}`;
    return `(${digits.slice(0, 3)}) ${digits.slice(3, 6)}-${digits.slice(6, 10)}`;
  }
  if (dial === "+91" || dial === "+44") {
    if (digits.length <= 5) return digits;
    return `${digits.slice(0, 5)} ${digits.slice(5, 10)}`;
  }
  return digits.replace(/(\d{3})(?=\d)/g, "$1 ").trim();
}

function computeAgeFromDob(dob: string): number {
  const parsed = new Date(dob);
  if (Number.isNaN(parsed.getTime())) return 36;
  const diff = Date.now() - parsed.getTime();
  return Math.max(1, Math.floor(diff / (365.25 * 24 * 60 * 60 * 1000)));
}

export const AuthFlowPanel: React.FC<AuthFlowPanelProps> = ({
  mode,
  onModeChange,
  step,
  onStepChange,
  onAuthenticated,
  savedPasskeyUser,
  medicalProfile,
  onUpdateProfile,
  embedded = false,
}) => {
  const [dialCode, setDialCode] = useState("+91");
  const [phoneInput, setPhoneInput] = useState("");
  const [emailInput, setEmailInput] = useState("");
  const [rememberDevice, setRememberDevice] = useState(true);

  const [otpSession, setOtpSession] = useState<OtpSessionState | null>(null);
  const [verifiedPendingSession, setVerifiedPendingSession] =
    useState<PatientSession | null>(null);
  const [otpDigits, setOtpDigits] = useState<string[]>(["", "", "", "", "", ""]);
  const [resendSeconds, setResendSeconds] = useState(30);

  // Onboarding draft state (Tell us about you + Consent)
  const [firstName, setFirstName] = useState(medicalProfile.firstName);
  const [lastName, setLastName] = useState(medicalProfile.lastName);
  const [dob, setDob] = useState(medicalProfile.dob);
  const [gender, setGender] = useState<PatientProfile["gender"]>(
    medicalProfile.gender
  );
  const [consentChecked, setConsentChecked] = useState(true);

  const [isLoading, setIsLoading] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [infoModal, setInfoModal] = useState<
    "help" | "privacy" | "medical_id" | null
  >(null);
  const [callRequested, setCallRequested] = useState(false);

  const otpInputRefs = useRef<Array<HTMLInputElement | null>>([]);

  useEffect(() => {
    if (step !== "verify_otp") return;
    if (!otpSession) {
      let cancelled = false;
      const fallbackPhone = `${dialCode} ${phoneInput.trim() || "98765 43210"}`;
      const fallbackEmail =
        mode === "phone_email"
          ? emailInput.trim() || "aditya.narayan@example.com"
          : "";
      void fetch("/api/auth/send-code", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          phone: fallbackPhone,
          email: fallbackEmail,
          mode,
        }),
      })
        .then((res) => res.json())
        .then((data: OtpSessionState & { error?: string }) => {
          if (!cancelled && data.sessionId) {
            setOtpSession(data);
          }
        })
        .catch(() => {
          // ignore silent preview init error
        });
      return () => {
        cancelled = true;
      };
    }
    setResendSeconds(30);
    setCallRequested(false);
    const timer = window.setInterval(() => {
      setResendSeconds((prev) => (prev > 0 ? prev - 1 : 0));
    }, 1000);
    return () => window.clearInterval(timer);
  }, [step, otpSession, dialCode, phoneInput, emailInput, mode]);

  useEffect(() => {
    if (step === "verify_otp") {
      window.setTimeout(() => {
        otpInputRefs.current[0]?.focus();
      }, 80);
    }
  }, [step]);

  const selectedCountry =
    COUNTRY_DIAL_CODES.find((c) => c.dial === dialCode) || COUNTRY_DIAL_CODES[0];

  const handleSendCode = async (e?: React.FormEvent) => {
    if (e) e.preventDefault();
    setErrorMsg(null);

    const digits = phoneInput.replace(/\D/g, "");
    if (digits.length < 7 || digits.length > 15) {
      setErrorMsg("Enter a valid mobile number (7–15 digits).");
      return;
    }

    if (mode === "phone_email") {
      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      if (!emailRegex.test(emailInput.trim())) {
        setErrorMsg("Enter a valid email address for visit summaries.");
        return;
      }
    }

    const fullPhone = `${dialCode} ${phoneInput.trim()}`;
    setIsLoading(true);

    try {
      const response = await fetch("/api/auth/send-code", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          phone: fullPhone,
          email: mode === "phone_email" ? emailInput.trim() : "",
          mode,
        }),
      });
      const data = (await response.json()) as OtpSessionState & {
        error?: string;
      };
      if (!response.ok) {
        setErrorMsg(data.error || "Unable to send verification code.");
        return;
      }

      setOtpSession(data);
      setOtpDigits(["", "", "", "", "", ""]);
      onStepChange("verify_otp");
    } catch {
      setErrorMsg("Network error while requesting verification code.");
    } finally {
      setIsLoading(false);
    }
  };

  const handleVerifyCode = async (
    e?: React.FormEvent,
    overrideCode?: string
  ) => {
    if (e) e.preventDefault();
    if (!otpSession || isLoading) return;
    setErrorMsg(null);

    const combinedCode = overrideCode ?? otpDigits.join("");
    if (!/^\d{6}$/.test(combinedCode)) {
      setErrorMsg("Enter all 6 digits of your verification code.");
      return;
    }

    setIsLoading(true);
    try {
      const response = await fetch("/api/auth/verify-code", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          sessionId: otpSession.sessionId,
          code: combinedCode,
        }),
      });
      const data = (await response.json()) as {
        verified?: boolean;
        error?: string;
        user?: Omit<PatientSession, "rememberDevice">;
      };

      if (!response.ok || !data.verified || !data.user) {
        setErrorMsg(data.error || "Invalid verification code.");
        return;
      }

      setVerifiedPendingSession({
        ...data.user,
        rememberDevice,
      });
      onStepChange("onboarding_profile");
    } catch {
      setErrorMsg("Unable to verify code. Please try again.");
    } finally {
      setIsLoading(false);
    }
  };

  const handleOtpDigitChange = (index: number, rawValue: string) => {
    setErrorMsg(null);
    const cleaned = rawValue.replace(/\D/g, "");

    if (cleaned.length > 1) {
      const split = cleaned.slice(0, 6).split("");
      const next = ["", "", "", "", "", ""];
      split.forEach((char, idx) => {
        next[idx] = char;
      });
      setOtpDigits(next);
      const focusIdx = Math.min(split.length, 5);
      otpInputRefs.current[focusIdx]?.focus();
      if (split.length === 6) {
        void handleVerifyCode(undefined, split.join(""));
      }
      return;
    }

    const next = [...otpDigits];
    next[index] = cleaned;
    setOtpDigits(next);

    if (cleaned && index < 5) {
      otpInputRefs.current[index + 1]?.focus();
    } else if (cleaned && index === 5) {
      const joined = next.join("");
      if (/^\d{6}$/.test(joined)) {
        void handleVerifyCode(undefined, joined);
      }
    }
  };

  const handleOtpKeyDown = (
    index: number,
    e: React.KeyboardEvent<HTMLInputElement>
  ) => {
    if (e.key === "Backspace") {
      if (!otpDigits[index] && index > 0) {
        const next = [...otpDigits];
        next[index - 1] = "";
        setOtpDigits(next);
        otpInputRefs.current[index - 1]?.focus();
      }
    } else if (e.key === "ArrowLeft" && index > 0) {
      otpInputRefs.current[index - 1]?.focus();
    } else if (e.key === "ArrowRight" && index < 5) {
      otpInputRefs.current[index + 1]?.focus();
    }
  };

  const handleOtpPaste = (e: React.ClipboardEvent<HTMLInputElement>) => {
    e.preventDefault();
    const pasted = e.clipboardData
      .getData("text")
      .replace(/\D/g, "")
      .slice(0, 6);
    if (!pasted) return;
    const next = ["", "", "", "", "", ""];
    pasted.split("").forEach((char, idx) => {
      next[idx] = char;
    });
    setOtpDigits(next);
    const focusIdx = Math.min(pasted.length, 5);
    otpInputRefs.current[focusIdx]?.focus();
    if (pasted.length === 6) {
      void handleVerifyCode(undefined, pasted);
    }
  };

  const handlePasskeySignIn = () => {
    if (savedPasskeyUser) {
      onAuthenticated(savedPasskeyUser);
      onStepChange("authenticated");
      return;
    }
    setInfoModal("help");
  };

  const handleOnboardingProfileSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg(null);
    if (!firstName.trim() || !lastName.trim()) {
      setErrorMsg("Enter your first and last name to personalize your care record.");
      return;
    }
    onStepChange("onboarding_consent");
  };

  const handleOnboardingComplete = (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg(null);
    if (!consentChecked) {
      setErrorMsg("Please review and confirm consent to open your health record.");
      return;
    }

    const updatedProfile: PatientProfile = {
      ...medicalProfile,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      fullName: `${firstName.trim()} ${lastName.trim()}`,
      dob,
      gender,
      age: computeAgeFromDob(dob),
      consentAccepted: true,
    };
    onUpdateProfile(updatedProfile);

    const sessionToActivate: PatientSession = verifiedPendingSession ?? {
      id: "aditya-preview",
      phone: `${dialCode} ${phoneInput.trim() || "98765 43210"}`,
      email: mode === "phone_email" ? emailInput.trim() || null : null,
      mode,
      verifiedAt: new Date().toISOString(),
      rememberDevice,
    };
    onAuthenticated(sessionToActivate);
    onStepChange("authenticated");
  };

  const fillPreviewCode = () => {
    if (!otpSession?.previewCode) return;
    const chars = otpSession.previewCode.split("").slice(0, 6);
    setOtpDigits(chars);
    setErrorMsg(null);
    otpInputRefs.current[5]?.focus();
  };

  const formatTimer = (sec: number) => {
    const mins = Math.floor(sec / 60);
    const rem = sec % 60;
    return `${mins}:${rem.toString().padStart(2, "0")}`;
  };

  const stepIndex =
    step === "credentials"
      ? 1
      : step === "verify_otp"
      ? 2
      : step === "onboarding_profile"
      ? 3
      : 4;

  return (
    <div
      className={`w-full bg-white border border-[#D4E3DF] shadow-sm ${
        embedded ? "rounded-2xl sm:rounded-3xl p-5 sm:p-7" : "rounded-3xl p-6 sm:p-8"
      }`}
    >
      {/* 4-segment flow progress bar */}
      <div className="grid grid-cols-4 gap-2 mb-6" aria-hidden="true">
        {[1, 2, 3, 4].map((idx) => (
          <div
            key={idx}
            className={`h-1.5 rounded-full transition-colors ${
              idx <= stepIndex ? "bg-[#0F766E]" : "bg-[#E4EFEA]"
            }`}
          />
        ))}
      </div>

      <AnimatePresence mode="wait">
        {step === "credentials" && (
          <motion.form
            key="step-credentials"
            initial={{ opacity: 0, y: 6 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -6 }}
            transition={{ duration: 0.18, ease: [0.16, 1, 0.3, 1] }}
            onSubmit={handleSendCode}
            noValidate
            className="space-y-5"
          >
            <div className="flex items-center justify-between gap-4">
              <p className="text-xs font-medium text-[#4A6660]">
                <span>Step 1 of 4</span>
                <span aria-hidden="true" className="mx-1.5">
                  ·
                </span>
                <span>Passwordless sign-in</span>
              </p>
              <div className="flex items-center gap-3 shrink-0">
                <button
                  type="button"
                  onClick={() => setInfoModal("medical_id")}
                  className="inline-flex items-center gap-1 text-xs font-medium text-[#E85D3F] hover:text-[#D64B2E] min-h-[44px] px-1 whitespace-nowrap shrink-0 rounded-md"
                >
                  <HeartPulse className="w-3.5 h-3.5" aria-hidden="true" />
                  <span>Medical ID</span>
                </button>
                <button
                  type="button"
                  onClick={() => setInfoModal("help")}
                  className="inline-flex items-center gap-1 text-xs font-medium text-[#0F766E] hover:text-[#0B5A54] min-h-[44px] px-1 whitespace-nowrap shrink-0 rounded-md"
                >
                  <HelpCircle className="w-3.5 h-3.5" aria-hidden="true" />
                  <span>Help</span>
                </button>
              </div>
            </div>

            <div className="space-y-1.5">
              <h2 className="text-2xl sm:text-[28px] font-semibold tracking-tight text-[#0E2421] leading-tight">
                Welcome back
              </h2>
              <p className="text-sm sm:text-[15px] text-[#4A6660] leading-relaxed">
                We&apos;ll send a one-time verification code — no password needed.
              </p>
            </div>

            {/* Single-line segmented control */}
            <div
              role="tablist"
              aria-label="Sign-in contact method"
              className="grid grid-cols-2 gap-1 p-1 bg-[#EFF6F3] border border-[#DAE8E3] rounded-xl"
            >
              <button
                type="button"
                role="tab"
                aria-selected={mode === "phone_email"}
                onClick={() => {
                  onModeChange("phone_email");
                  setErrorMsg(null);
                }}
                className={`min-h-[44px] px-3 py-2 rounded-lg text-sm font-medium transition-colors whitespace-nowrap shrink-0 flex items-center justify-center gap-1.5 ${
                  mode === "phone_email"
                    ? "bg-white text-[#0F766E] shadow-xs font-semibold"
                    : "text-[#4A6660] hover:text-[#0E2421]"
                }`}
              >
                {mode === "phone_email" && (
                  <Check className="w-3.5 h-3.5 text-[#0F766E] shrink-0" aria-hidden="true" />
                )}
                <span>Phone &amp; Email</span>
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={mode === "phone_only"}
                onClick={() => {
                  onModeChange("phone_only");
                  setErrorMsg(null);
                }}
                className={`min-h-[44px] px-3 py-2 rounded-lg text-sm font-medium transition-colors whitespace-nowrap shrink-0 flex items-center justify-center gap-1.5 ${
                  mode === "phone_only"
                    ? "bg-white text-[#0F766E] shadow-xs font-semibold"
                    : "text-[#4A6660] hover:text-[#0E2421]"
                }`}
              >
                {mode === "phone_only" && (
                  <Check className="w-3.5 h-3.5 text-[#0F766E] shrink-0" aria-hidden="true" />
                )}
                <span>Phone Only</span>
              </button>
            </div>

            <div className="space-y-2">
              <label
                htmlFor="hb-mobile-input"
                className="block text-sm font-medium text-[#0E2421]"
              >
                Mobile number
              </label>
              <div className="flex items-stretch gap-2">
                <select
                  aria-label="Country dialing code"
                  value={dialCode}
                  onChange={(e) => {
                    const nextDial = e.target.value;
                    setDialCode(nextDial);
                    setPhoneInput((prev) => formatPhoneByDial(prev, nextDial));
                  }}
                  className="h-12 pl-3 pr-7 bg-[#F7FAF9] border border-[#D4E2DD] rounded-xl text-sm font-mono font-medium text-[#0E2421] focus:outline-none focus:border-[#0F766E] focus:ring-2 focus:ring-[#0F766E]/15 shrink-0"
                >
                  {COUNTRY_DIAL_CODES.map((c) => (
                    <option key={`${c.code}-${c.dial}`} value={c.dial}>
                      {c.code} {c.dial}
                    </option>
                  ))}
                </select>
                <div className="relative flex-1 min-w-0">
                  <Smartphone
                    className="w-4 h-4 text-[#5D7A73] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
                    aria-hidden="true"
                  />
                  <input
                    id="hb-mobile-input"
                    type="tel"
                    inputMode="tel"
                    autoComplete="tel-national"
                    value={phoneInput}
                    onChange={(e) => {
                      setPhoneInput(formatPhoneByDial(e.target.value, dialCode));
                      if (errorMsg) setErrorMsg(null);
                    }}
                    placeholder={selectedCountry.placeholder}
                    className="w-full h-12 pl-10 pr-4 bg-[#F7FAF9] border border-[#D4E2DD] rounded-xl text-[15px] font-mono tabular-nums text-[#0E2421] placeholder:font-sans placeholder:text-[#7E9690] focus:outline-none focus:bg-white focus:border-[#0F766E] focus:ring-2 focus:ring-[#0F766E]/15 transition-colors"
                  />
                </div>
              </div>
            </div>

            {mode === "phone_email" && (
              <motion.div
                initial={{ opacity: 0, y: 4 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.16, ease: [0.16, 1, 0.3, 1] }}
                className="space-y-2"
              >
                <div className="flex items-center justify-between gap-2">
                  <label
                    htmlFor="hb-email-input"
                    className="block text-sm font-medium text-[#0E2421]"
                  >
                    Email address
                  </label>
                  <span className="text-xs text-[#5D7A73]">
                    For lab alerts &amp; visit summaries
                  </span>
                </div>
                <div className="relative">
                  <Mail
                    className="w-4 h-4 text-[#5D7A73] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
                    aria-hidden="true"
                  />
                  <input
                    id="hb-email-input"
                    type="email"
                    inputMode="email"
                    autoComplete="email"
                    value={emailInput}
                    onChange={(e) => {
                      setEmailInput(e.target.value);
                      if (errorMsg) setErrorMsg(null);
                    }}
                    placeholder="aditya.narayan@example.com"
                    className="w-full h-12 pl-10 pr-4 bg-[#F7FAF9] border border-[#D4E2DD] rounded-xl text-[15px] text-[#0E2421] placeholder:text-[#7E9690] focus:outline-none focus:bg-white focus:border-[#0F766E] focus:ring-2 focus:ring-[#0F766E]/15 transition-colors"
                  />
                </div>
              </motion.div>
            )}

            <label className="flex items-center gap-3 min-h-[44px] cursor-pointer select-none">
              <input
                type="checkbox"
                checked={rememberDevice}
                onChange={(e) => setRememberDevice(e.target.checked)}
                className="w-4 h-4 rounded border-[#B7CCC5] text-[#0F766E] focus:ring-[#0F766E]"
              />
              <span className="text-sm text-[#354E48]">
                Keep this device trusted for 30 days
              </span>
            </label>

            {errorMsg && (
              <div
                role="alert"
                className="flex items-start gap-2.5 p-3.5 rounded-xl bg-[#FDF2F0] border border-[#F3C5BC] text-[#9F2D19] text-sm"
              >
                <AlertCircle className="w-4 h-4 mt-0.5 shrink-0" aria-hidden="true" />
                <span>{errorMsg}</span>
              </div>
            )}

            <div className="space-y-3 pt-1">
              <button
                type="submit"
                disabled={isLoading}
                className="w-full min-h-[48px] px-6 py-3 rounded-xl bg-[#E85D3F] hover:bg-[#D64B2E] active:scale-[0.99] disabled:opacity-60 text-white font-semibold text-[15px] transition-all flex items-center justify-center gap-2 whitespace-nowrap"
              >
                {isLoading ? (
                  <>
                    <Loader2 className="w-4 h-4 animate-spin" aria-hidden="true" />
                    <span>Sending code...</span>
                  </>
                ) : (
                  <>
                    <span>Send verification code</span>
                    <ArrowRight className="w-4 h-4" aria-hidden="true" />
                  </>
                )}
              </button>

              <button
                type="button"
                onClick={handlePasskeySignIn}
                className="w-full min-h-[44px] px-4 py-2.5 rounded-xl bg-[#F7FAF9] hover:bg-[#EFF6F3] border border-[#DAE8E3] text-[#0F766E] font-medium text-sm transition-colors flex items-center justify-center gap-2 whitespace-nowrap"
              >
                <Fingerprint className="w-4 h-4 shrink-0" aria-hidden="true" />
                <span>
                  {savedPasskeyUser
                    ? `Quick sign-in (${savedPasskeyUser.phone})`
                    : "Sign in with Biometric Passkey"}
                </span>
              </button>
            </div>

            <div className="pt-4 border-t border-[#E8F0ED] flex flex-wrap items-center justify-between gap-2 text-xs text-[#4A6660]">
              <div className="flex items-center gap-1.5 min-w-0">
                <ShieldCheck className="w-4 h-4 text-[#0F766E] shrink-0" aria-hidden="true" />
                <span className="leading-snug">
                  Your health data is encrypted and private
                </span>
              </div>
              <button
                type="button"
                onClick={() => setInfoModal("privacy")}
                className="text-[#0F766E] font-medium hover:underline whitespace-nowrap shrink-0 py-1"
              >
                Privacy &amp; Terms
              </button>
            </div>
          </motion.form>
        )}

        {step === "verify_otp" && !otpSession && (
          <motion.div
            key="step-verify-loading"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="py-12 flex flex-col items-center justify-center gap-3 text-sm text-[#4A6660]"
          >
            <Loader2 className="w-6 h-6 animate-spin text-[#0F766E]" />
            <span>Preparing verification code...</span>
          </motion.div>
        )}

        {step === "verify_otp" && otpSession && (
          <motion.form
            key="step-verify"
            initial={{ opacity: 0, y: 6 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -6 }}
            transition={{ duration: 0.18, ease: [0.16, 1, 0.3, 1] }}
            onSubmit={handleVerifyCode}
            noValidate
            className="space-y-6"
          >
            <div className="flex items-center justify-between gap-4">
              <p className="text-xs font-medium text-[#4A6660]">
                <span>Step 2 of 4</span>
                <span aria-hidden="true" className="mx-1.5">
                  ·
                </span>
                <span>Verify identity</span>
              </p>
              <button
                type="button"
                onClick={() => {
                  setErrorMsg(null);
                  onStepChange("credentials");
                }}
                className="inline-flex items-center gap-1.5 text-xs font-medium text-[#0F766E] hover:text-[#0B5A54] min-h-[44px] px-1 whitespace-nowrap shrink-0"
              >
                <ArrowLeft className="w-3.5 h-3.5" aria-hidden="true" />
                <span>Change number</span>
              </button>
            </div>

            <div className="space-y-2">
              <h2 className="text-2xl sm:text-[28px] font-semibold tracking-tight text-[#0E2421] leading-tight">
                Verify your number
              </h2>
              <p className="text-sm sm:text-[15px] text-[#4A6660] leading-relaxed">
                Enter the 6-digit code sent to{" "}
                <span className="font-mono font-medium text-[#0E2421] tabular-nums">
                  {otpSession.maskedPhone}
                </span>
                {otpSession.maskedEmail ? (
                  <>
                    {" "}
                    and{" "}
                    <span className="font-medium text-[#0E2421]">
                      {otpSession.maskedEmail}
                    </span>
                  </>
                ) : null}
                .
              </p>
            </div>

            <div className="space-y-3">
              <label className="block text-sm font-medium text-[#0E2421]">
                6-digit verification code
              </label>
              <div className="grid grid-cols-6 gap-2 sm:gap-2.5">
                {otpDigits.map((digit, index) => (
                  <input
                    key={index}
                    ref={(el) => {
                      otpInputRefs.current[index] = el;
                    }}
                    type="text"
                    inputMode="numeric"
                    autoComplete={index === 0 ? "one-time-code" : "off"}
                    maxLength={1}
                    aria-label={`Verification digit ${index + 1}`}
                    value={digit}
                    onChange={(e) => handleOtpDigitChange(index, e.target.value)}
                    onKeyDown={(e) => handleOtpKeyDown(index, e)}
                    onPaste={handleOtpPaste}
                    className={`w-full h-13 sm:h-14 text-center font-mono text-xl font-semibold tabular-nums rounded-xl border transition-colors focus:outline-none ${
                      errorMsg
                        ? "bg-[#FDF2F0] border-[#D9533B] text-[#9F2D19] focus:ring-2 focus:ring-[#D9533B]/20"
                        : digit
                        ? "bg-white border-[#0F766E] text-[#0E2421] focus:ring-2 focus:ring-[#0F766E]/15"
                        : "bg-[#F7FAF9] border-[#D4E2DD] text-[#0E2421] focus:bg-white focus:border-[#0F766E] focus:ring-2 focus:ring-[#0F766E]/15"
                    }`}
                  />
                ))}
              </div>
            </div>

            {otpSession.previewCode && (
              <div className="flex items-center justify-between gap-3 px-3.5 py-2.5 rounded-xl bg-[#EFF6F3] border border-[#D4E2DD] text-xs">
                <div className="text-[#354E48]">
                  <span>Preview OTP code: </span>
                  <span className="font-mono font-semibold text-[#0F766E] tabular-nums">
                    {otpSession.previewCode}
                  </span>
                </div>
                <button
                  type="button"
                  onClick={fillPreviewCode}
                  className="font-semibold text-[#0F766E] hover:underline whitespace-nowrap shrink-0 py-1 px-2"
                >
                  Auto-fill
                </button>
              </div>
            )}

            {errorMsg && (
              <div
                role="alert"
                className="flex items-start gap-2.5 p-3.5 rounded-xl bg-[#FDF2F0] border border-[#F3C5BC] text-[#9F2D19] text-sm"
              >
                <AlertCircle className="w-4 h-4 mt-0.5 shrink-0" aria-hidden="true" />
                <span>{errorMsg}</span>
              </div>
            )}

            <div className="flex flex-wrap items-center justify-between gap-3 text-sm">
              {resendSeconds > 0 ? (
                <p className="text-[#4A6660] tabular-nums">
                  Resend code in{" "}
                  <span className="font-mono font-medium text-[#0E2421]">
                    {formatTimer(resendSeconds)}
                  </span>
                </p>
              ) : (
                <div className="flex items-center gap-4">
                  <button
                    type="button"
                    onClick={() => handleSendCode()}
                    className="inline-flex items-center gap-1.5 font-medium text-[#0F766E] hover:underline min-h-[44px] whitespace-nowrap"
                  >
                    <RefreshCw className="w-3.5 h-3.5" aria-hidden="true" />
                    <span>Resend SMS</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => setCallRequested(true)}
                    className="inline-flex items-center gap-1.5 font-medium text-[#4A6660] hover:text-[#0E2421] min-h-[44px] whitespace-nowrap"
                  >
                    <Phone className="w-3.5 h-3.5" aria-hidden="true" />
                    <span>{callRequested ? "Call queued" : "Call me instead"}</span>
                  </button>
                </div>
              )}
            </div>

            <div className="space-y-3 pt-1">
              <button
                type="submit"
                disabled={isLoading}
                className="w-full min-h-[48px] px-6 py-3 rounded-xl bg-[#E85D3F] hover:bg-[#D64B2E] active:scale-[0.99] disabled:opacity-60 text-white font-semibold text-[15px] transition-all flex items-center justify-center gap-2 whitespace-nowrap"
              >
                {isLoading ? (
                  <>
                    <Loader2 className="w-4 h-4 animate-spin" aria-hidden="true" />
                    <span>Verifying...</span>
                  </>
                ) : (
                  <>
                    <Lock className="w-4 h-4" aria-hidden="true" />
                    <span>Verify &amp; continue</span>
                  </>
                )}
              </button>

              <button
                type="button"
                onClick={() => {
                  setErrorMsg(null);
                  onStepChange("credentials");
                }}
                className="w-full min-h-[44px] px-4 py-2 text-sm font-medium text-[#0F766E] hover:bg-[#F7FAF9] rounded-xl transition-colors whitespace-nowrap"
              >
                Use a different number
              </button>
            </div>
          </motion.form>
        )}

        {/* Step 3: Onboarding — Tell us about you */}
        {step === "onboarding_profile" && (
          <motion.form
            key="step-onboarding-profile"
            initial={{ opacity: 0, y: 6 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -6 }}
            transition={{ duration: 0.18, ease: [0.16, 1, 0.3, 1] }}
            onSubmit={handleOnboardingProfileSubmit}
            noValidate
            className="space-y-5"
          >
            <p className="text-xs font-medium text-[#4A6660]">
              <span>Step 3 of 4</span>
              <span aria-hidden="true" className="mx-1.5">
                ·
              </span>
              <span>Personal profile</span>
            </p>

            <div className="space-y-1.5">
              <h2 className="text-2xl sm:text-[28px] font-semibold tracking-tight text-[#0E2421] leading-tight">
                Tell us about you
              </h2>
              <p className="text-sm sm:text-[15px] text-[#4A6660] leading-relaxed">
                This helps us personalize preventive-care reminders and clinical summaries.
              </p>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div className="space-y-1.5">
                <label
                  htmlFor="hb-first-name"
                  className="block text-sm font-medium text-[#0E2421]"
                >
                  First name
                </label>
                <div className="relative">
                  <User
                    className="w-4 h-4 text-[#5D7A73] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
                    aria-hidden="true"
                  />
                  <input
                    id="hb-first-name"
                    type="text"
                    value={firstName}
                    onChange={(e) => setFirstName(e.target.value)}
                    className="w-full h-12 pl-10 pr-4 bg-[#F7FAF9] border border-[#D4E2DD] rounded-xl text-[15px] text-[#0E2421] focus:outline-none focus:bg-white focus:border-[#0F766E]"
                  />
                </div>
              </div>

              <div className="space-y-1.5">
                <label
                  htmlFor="hb-last-name"
                  className="block text-sm font-medium text-[#0E2421]"
                >
                  Last name
                </label>
                <div className="relative">
                  <User
                    className="w-4 h-4 text-[#5D7A73] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
                    aria-hidden="true"
                  />
                  <input
                    id="hb-last-name"
                    type="text"
                    value={lastName}
                    onChange={(e) => setLastName(e.target.value)}
                    className="w-full h-12 pl-10 pr-4 bg-[#F7FAF9] border border-[#D4E2DD] rounded-xl text-[15px] text-[#0E2421] focus:outline-none focus:bg-white focus:border-[#0F766E]"
                  />
                </div>
              </div>
            </div>

            <div className="space-y-1.5">
              <label
                htmlFor="hb-dob"
                className="block text-sm font-medium text-[#0E2421]"
              >
                Date of birth
              </label>
              <div className="relative">
                <Calendar
                  className="w-4 h-4 text-[#0F766E] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
                  aria-hidden="true"
                />
                <input
                  id="hb-dob"
                  type="date"
                  value={dob}
                  onChange={(e) => setDob(e.target.value)}
                  className="w-full h-12 pl-10 pr-4 bg-[#F7FAF9] border border-[#0F766E]/40 rounded-xl text-[15px] font-mono tabular-nums text-[#0E2421] focus:outline-none focus:bg-white focus:border-[#0F766E]"
                />
              </div>
            </div>

            <div className="space-y-2">
              <span className="block text-sm font-medium text-[#0E2421]">
                Gender
              </span>
              <div className="grid grid-cols-3 gap-1.5 p-1 bg-[#EFF6F3] border border-[#DAE8E3] rounded-xl">
                {(["Male", "Female", "Other"] as const).map((option) => (
                  <button
                    key={option}
                    type="button"
                    onClick={() => setGender(option)}
                    className={`min-h-[44px] px-3 rounded-lg text-sm font-medium transition-colors whitespace-nowrap flex items-center justify-center gap-1.5 ${
                      gender === option
                        ? "bg-white text-[#0F766E] font-semibold shadow-xs"
                        : "text-[#4A6660] hover:text-[#0E2421]"
                    }`}
                  >
                    {gender === option && (
                      <Check className="w-3.5 h-3.5 shrink-0" aria-hidden="true" />
                    )}
                    <span>{option}</span>
                  </button>
                ))}
              </div>
            </div>

            {errorMsg && (
              <div
                role="alert"
                className="flex items-start gap-2.5 p-3.5 rounded-xl bg-[#FDF2F0] border border-[#F3C5BC] text-[#9F2D19] text-sm"
              >
                <AlertCircle className="w-4 h-4 mt-0.5 shrink-0" aria-hidden="true" />
                <span>{errorMsg}</span>
              </div>
            )}

            <div className="flex items-center justify-between gap-3 pt-2">
              <button
                type="button"
                onClick={() => onStepChange("verify_otp")}
                className="min-h-[48px] px-5 py-2.5 rounded-xl border border-[#D4E2DD] text-[#0F766E] font-medium text-sm hover:bg-[#F7FAF9] transition-colors whitespace-nowrap"
              >
                Back
              </button>
              <button
                type="submit"
                className="min-h-[48px] flex-1 sm:flex-initial sm:min-w-[168px] px-6 py-3 rounded-xl bg-[#E85D3F] hover:bg-[#D64B2E] text-white font-semibold text-[15px] transition-colors inline-flex items-center justify-center gap-2 whitespace-nowrap"
              >
                <span>Continue</span>
                <ArrowRight className="w-4 h-4" aria-hidden="true" />
              </button>
            </div>
          </motion.form>
        )}

        {/* Step 4: Onboarding — Before we continue (Privacy Consent) */}
        {step === "onboarding_consent" && (
          <motion.form
            key="step-onboarding-consent"
            initial={{ opacity: 0, y: 6 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -6 }}
            transition={{ duration: 0.18, ease: [0.16, 1, 0.3, 1] }}
            onSubmit={handleOnboardingComplete}
            noValidate
            className="space-y-6"
          >
            <p className="text-xs font-medium text-[#4A6660]">
              <span>Step 4 of 4</span>
              <span aria-hidden="true" className="mx-1.5">
                ·
              </span>
              <span>Privacy &amp; consent</span>
            </p>

            <div className="space-y-2">
              <h2 className="text-2xl sm:text-[28px] font-semibold tracking-tight text-[#0E2421] leading-tight">
                Before we continue
              </h2>
              <p className="text-sm sm:text-[15px] text-[#4A6660] leading-relaxed">
                Health Buxus stores sensitive personal and medical records. We ask for your explicit consent so you control what is saved and so family members or doctors only view what you choose to share.
              </p>
            </div>

            <label className="flex items-start gap-3.5 p-4 rounded-2xl bg-[#F7FAF9] border border-[#D4E2DD] cursor-pointer select-none">
              <input
                type="checkbox"
                checked={consentChecked}
                onChange={(e) => {
                  setConsentChecked(e.target.checked);
                  if (errorMsg) setErrorMsg(null);
                }}
                className="mt-1 w-4 h-4 rounded border-[#0F766E] text-[#0F766E] focus:ring-[#0F766E] shrink-0"
              />
              <span className="text-sm text-[#0E2421] leading-relaxed">
                I consent to Health Buxus storing and processing my personal health information as described in the{" "}
                <button
                  type="button"
                  onClick={() => setInfoModal("privacy")}
                  className="text-[#0F766E] font-semibold underline"
                >
                  Privacy Policy
                </button>
                .
              </span>
            </label>

            {errorMsg && (
              <div
                role="alert"
                className="flex items-start gap-2.5 p-3.5 rounded-xl bg-[#FDF2F0] border border-[#F3C5BC] text-[#9F2D19] text-sm"
              >
                <AlertCircle className="w-4 h-4 mt-0.5 shrink-0" aria-hidden="true" />
                <span>{errorMsg}</span>
              </div>
            )}

            <div className="flex items-center justify-between gap-3 pt-2">
              <button
                type="button"
                onClick={() => onStepChange("onboarding_profile")}
                className="min-h-[48px] px-5 py-2.5 rounded-xl border border-[#D4E2DD] text-[#0F766E] font-medium text-sm hover:bg-[#F7FAF9] transition-colors whitespace-nowrap"
              >
                Back
              </button>
              <button
                type="submit"
                className="min-h-[48px] flex-1 sm:flex-initial sm:min-w-[180px] px-6 py-3 rounded-xl bg-[#E85D3F] hover:bg-[#D64B2E] text-white font-semibold text-[15px] transition-colors inline-flex items-center justify-center gap-2 whitespace-nowrap"
              >
                <span>Get started</span>
                <ArrowRight className="w-4 h-4" aria-hidden="true" />
              </button>
            </div>
          </motion.form>
        )}
      </AnimatePresence>

      {/* Help / Privacy / Emergency Medical ID modal */}
      {infoModal && (
        <div
          role="dialog"
          aria-modal="true"
          aria-label={
            infoModal === "help"
              ? "Sign-in assistance"
              : infoModal === "medical_id"
              ? "Emergency Medical ID"
              : "Privacy & HIPAA notice"
          }
          className="fixed inset-0 z-50 bg-[#0E2421]/45 backdrop-blur-xs flex items-center justify-center p-4"
        >
          <div className="w-full max-w-md bg-white border border-[#D4E3DF] rounded-2xl p-6 shadow-xl space-y-4">
            <div className="flex items-center justify-between gap-4">
              <h3 className="text-lg font-semibold text-[#0E2421] flex items-center gap-2">
                {infoModal === "medical_id" && (
                  <HeartPulse className="w-5 h-5 text-[#E85D3F]" aria-hidden="true" />
                )}
                <span>
                  {infoModal === "help"
                    ? "Sign-in & Passkey Help"
                    : infoModal === "medical_id"
                    ? "Emergency Medical ID"
                    : "Privacy & Data Encryption"}
                </span>
              </h3>
              <button
                type="button"
                onClick={() => setInfoModal(null)}
                aria-label="Close modal"
                className="min-h-[44px] min-w-[44px] flex items-center justify-center rounded-lg text-[#4A6660] hover:bg-[#EFF6F3]"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            {infoModal === "help" && (
              <div className="space-y-3 text-sm text-[#354E48] leading-relaxed">
                <p>
                  Health Buxus uses passwordless one-time verification codes so you never have to remember or reset a medical portal password.
                </p>
                <ul className="space-y-2 list-disc pl-5">
                  <li>
                    <strong>Code not arriving?</strong> Wait 30 seconds and choose{" "}
                    <em>Call me instead</em> or verify your country dialing code.
                  </li>
                  <li>
                    <strong>Biometric Passkey:</strong> Complete one mobile OTP sign-in with{" "}
                    <em>Keep this device trusted</em> checked to enable one-tap quick sign-in.
                  </li>
                  <li>
                    <strong>Changed phone numbers?</strong> Contact your clinic care desk to update your verified mobile number.
                  </li>
                </ul>
              </div>
            )}

            {infoModal === "medical_id" && (
              <div className="space-y-4">
                <p className="text-xs text-[#4A6660] leading-relaxed">
                  First-responder emergency summary saved on this device. Edit anytime inside My Health or Settings.
                </p>
                <div className="rounded-xl bg-[#F7FAF9] border border-[#DAE8E3] divide-y divide-[#E8F0ED] text-sm">
                  <div className="px-4 py-3 flex items-center justify-between gap-3">
                    <span className="text-[#4A6660]">Patient Name</span>
                    <span className="font-semibold text-[#0E2421]">
                      {medicalProfile.fullName}
                    </span>
                  </div>
                  <div className="px-4 py-3 flex items-center justify-between gap-3">
                    <span className="text-[#4A6660]">Blood Type</span>
                    <span className="font-mono font-semibold text-[#E85D3F]">
                      {medicalProfile.bloodType}
                    </span>
                  </div>
                  <div className="px-4 py-3 flex items-center justify-between gap-3">
                    <span className="text-[#4A6660]">Allergies</span>
                    <span className="font-medium text-[#0E2421] text-right">
                      {medicalProfile.allergies}
                    </span>
                  </div>
                  <div className="px-4 py-3 flex items-center justify-between gap-3">
                    <span className="text-[#4A6660]">Emergency Contact</span>
                    <span className="font-mono text-[#0E2421] text-right">
                      {medicalProfile.emergencyContact}
                    </span>
                  </div>
                </div>
              </div>
            )}

            {infoModal === "privacy" && (
              <div className="space-y-3 text-sm text-[#354E48] leading-relaxed">
                <p>
                  All Health Buxus sign-in sessions are protected with 256-bit TLS transport encryption and short-lived one-time verification tokens.
                </p>
                <p>
                  Your mobile number, email, and clinical records are encrypted and shared strictly with family members or doctors you explicitly approve.
                </p>
              </div>
            )}

            <div className="pt-2 flex justify-end">
              <button
                type="button"
                onClick={() => setInfoModal(null)}
                className="min-h-[44px] px-5 py-2 rounded-xl bg-[#0F766E] text-white text-sm font-medium hover:bg-[#0B5A54]"
              >
                Got it
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
