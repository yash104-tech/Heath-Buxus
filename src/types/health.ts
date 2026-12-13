export type SignInMode = "phone_email" | "phone_only";

export type AuthStep =
  | "credentials"
  | "verify_otp"
  | "onboarding_profile"
  | "onboarding_consent"
  | "authenticated";

export type AppScreenId =
  | "home"
  | "my_health"
  | "assistant"
  | "records"
  | "family"
  | "more"
  | "appointments"
  | "book_appointment"
  | "activities"
  | "health_map"
  | "preventive"
  | "insights"
  | "network"
  | "education"
  | "insurance"
  | "subscription"
  | "notifications"
  | "settings"
  | "login";

export interface CountryDialCode {
  code: string;
  country: string;
  dial: string;
  placeholder: string;
}

export interface OtpSessionState {
  sessionId: string;
  maskedPhone: string;
  maskedEmail: string | null;
  expiresInSeconds: number;
  previewCode?: string;
}

export interface PatientSession {
  id: string;
  phone: string;
  email: string | null;
  mode: SignInMode;
  verifiedAt: string;
  rememberDevice: boolean;
}

export interface PatientProfile {
  firstName: string;
  lastName: string;
  fullName: string;
  dob: string;
  gender: "Male" | "Female" | "Other";
  age: number;
  bloodType: string;
  allergies: string;
  conditions: string;
  emergencyContact: string;
  consentAccepted: boolean;
  biometricLock: boolean;
}

export interface MedicationDose {
  id: string;
  name: string;
  dosage: string;
  frequency: string;
  timeSlot: string;
  takenToday: boolean;
}

export interface AppointmentItem {
  id: string;
  doctor: string;
  specialty: string;
  clinic: string;
  dateLabel: string;
  dayNum: string;
  monthShort: string;
  timeLabel: string;
  status: "Scheduled" | "Completed";
  remindMe: boolean;
}

export interface MedicalRecordItem {
  id: string;
  title: string;
  category: "Lab Report" | "Prescription" | "Scan / Imaging";
  dateLabel: string;
  provider: string;
  summary: string;
}

export interface FamilyConnection {
  id: string;
  name: string;
  relation: string;
  organization?: string;
  kind: "family" | "doctor";
  sharedAccess: boolean;
}

export interface ActivityHabit {
  id: string;
  title: string;
  category: "Flexibility" | "Aerobic" | "Strength";
  cadence: string;
  since: string;
}

export interface ActivitySession {
  id: string;
  title: string;
  category: "Flexibility" | "Aerobic" | "Strength";
  durationMin: number;
  dateLabel: string;
}

export interface PreventiveScreening {
  id: string;
  title: string;
  guidance: string;
  cadence: string;
  completed: boolean;
}

export interface HealthInsightMetric {
  id: string;
  label: string;
  value: string;
  unit: string;
  dateLabel: string;
  status: "Normal" | "Watch" | "Tracked";
  trend: number[];
}

export interface NetworkProvider {
  id: string;
  name: string;
  type: "Hospital" | "Clinic" | "Doctor";
  detail: string;
  distance: string;
}

export interface EducationArticle {
  id: string;
  category: string;
  dateLabel: string;
  title: string;
  author: string;
  specialty: string;
  likes: number;
  comments: number;
  tab: "Latest" | "Popular";
  summary: string;
  accentColor: string;
}

export interface InsurancePolicy {
  id: string;
  title: string;
  provider: string;
  policyNumber: string;
  sumInsured: string;
  status: "Active" | "Expires in 24 days" | "Expired";
}

export interface NotificationItem {
  id: string;
  title: string;
  detail: string;
  timeLabel: string;
  category: "medication" | "visit" | "insight" | "security";
  unread: boolean;
}

export interface VitalPoint {
  date: string;
  systolic: number;
  diastolic: number;
  bmi: number;
}

export interface ChatMessage {
  id: string;
  role: "assistant" | "user";
  content: string;
  timestamp: string;
  error?: boolean;
}
