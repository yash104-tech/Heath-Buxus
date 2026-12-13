import type {
  ActivityHabit,
  ActivitySession,
  AppointmentItem,
  CountryDialCode,
  EducationArticle,
  FamilyConnection,
  HealthInsightMetric,
  InsurancePolicy,
  MedicalRecordItem,
  MedicationDose,
  NetworkProvider,
  NotificationItem,
  PatientProfile,
  PreventiveScreening,
  VitalPoint,
} from "../types/health";

export const DEFAULT_PATIENT_PROFILE: PatientProfile = {
  firstName: "Aditya",
  lastName: "Narayan",
  fullName: "Aditya Narayan",
  dob: "1990-04-12",
  gender: "Male",
  age: 36,
  bloodType: "O+",
  allergies: "Penicillin (Mild)",
  conditions: "Borderline Hypertension · Regular monitoring",
  emergencyContact: "+91 98765 43210",
  consentAccepted: true,
  biometricLock: false,
};

export const COUNTRY_DIAL_CODES: CountryDialCode[] = [
  { code: "IN", country: "India", dial: "+91", placeholder: "98765 43210" },
  { code: "US", country: "United States", dial: "+1", placeholder: "(555) 234-8910" },
  { code: "GB", country: "United Kingdom", dial: "+44", placeholder: "7700 900123" },
  { code: "CA", country: "Canada", dial: "+1", placeholder: "(416) 555-0192" },
  { code: "AU", country: "Australia", dial: "+61", placeholder: "412 345 678" },
  { code: "SG", country: "Singapore", dial: "+65", placeholder: "8123 4567" },
];

export const INITIAL_MEDICATIONS: MedicationDose[] = [
  {
    id: "med-1",
    name: "Metformin",
    dosage: "500 mg",
    frequency: "2x daily",
    timeSlot: "Morning dose",
    takenToday: false,
  },
  {
    id: "med-2",
    name: "Cetirizine",
    dosage: "10 mg",
    frequency: "1x daily",
    timeSlot: "Evening dose",
    takenToday: true,
  },
];

export const INITIAL_APPOINTMENTS: AppointmentItem[] = [
  {
    id: "apt-1",
    doctor: "Dr. Sunita Rao",
    specialty: "Dermatology",
    clinic: "Fortis Hospital",
    dateLabel: "19 Dec 2026",
    dayNum: "19",
    monthShort: "DEC",
    timeLabel: "07:38 AM",
    status: "Scheduled",
    remindMe: true,
  },
  {
    id: "apt-2",
    doctor: "Dr. Vikram Shah",
    specialty: "Orthopedics",
    clinic: "Narayana Health",
    dateLabel: "04 Dec 2026",
    dayNum: "04",
    monthShort: "DEC",
    timeLabel: "04:38 AM",
    status: "Completed",
    remindMe: false,
  },
];

export const INITIAL_RECORDS: MedicalRecordItem[] = [
  {
    id: "rec-1",
    title: "Complete Blood Count",
    category: "Lab Report",
    dateLabel: "Nov 24, 2026",
    provider: "Apollo Diagnostics",
    summary: "Hemoglobin 14.6 g/dL, WBC 6,400/mcL — all markers within reference range.",
  },
  {
    id: "rec-2",
    title: "Antibiotic Course — Throat Care",
    category: "Prescription",
    dateLabel: "Oct 30, 2026",
    provider: "Dr. Sharma · General Medicine",
    summary: "5-day targeted recovery regimen completed with no reported reactions.",
  },
  {
    id: "rec-3",
    title: "Chest X-Ray Screening",
    category: "Scan / Imaging",
    dateLabel: "Sep 15, 2026",
    provider: "Fortis Imaging Center",
    summary: "Clear bilateral lung fields, normal cardiac silhouette.",
  },
];

export const INITIAL_FAMILY: FamilyConnection[] = [
  {
    id: "fam-1",
    name: "Priya Narayan",
    relation: "Spouse",
    kind: "family",
    sharedAccess: true,
  },
  {
    id: "fam-2",
    name: "Arjun Narayan",
    relation: "Son",
    kind: "family",
    sharedAccess: true,
  },
  {
    id: "doc-1",
    name: "Dr. Kavita Rao",
    relation: "Cardiology",
    organization: "Apollo Hospitals",
    kind: "doctor",
    sharedAccess: true,
  },
];

export const INITIAL_HABITS: ActivityHabit[] = [
  {
    id: "hab-1",
    title: "Yoga",
    category: "Flexibility",
    cadence: "3x / week",
    since: "6 months",
  },
  {
    id: "hab-2",
    title: "Brisk Walking",
    category: "Aerobic",
    cadence: "5x / week",
    since: "12 months",
  },
];

export const INITIAL_SESSIONS: ActivitySession[] = [
  {
    id: "ses-1",
    title: "Morning Run",
    category: "Aerobic",
    durationMin: 32,
    dateLabel: "13 Dec 2026",
  },
  {
    id: "ses-2",
    title: "Evening Walk",
    category: "Aerobic",
    durationMin: 45,
    dateLabel: "12 Dec 2026",
  },
  {
    id: "ses-3",
    title: "Restorative Yoga",
    category: "Flexibility",
    durationMin: 20,
    dateLabel: "10 Dec 2026",
  },
];

export const INITIAL_SCREENINGS: PreventiveScreening[] = [
  {
    id: "scr-1",
    title: "Blood pressure check",
    guidance: "Age 30+ · General cardiovascular screening",
    cadence: "Every 12 months",
    completed: false,
  },
  {
    id: "scr-2",
    title: "Lipid profile (Cholesterol)",
    guidance: "Fasting total cholesterol, LDL, HDL, and triglycerides",
    cadence: "Every 12 months",
    completed: false,
  },
  {
    id: "scr-3",
    title: "HbA1c & fasting glucose",
    guidance: "Metabolic baseline & preventive diabetes monitoring",
    cadence: "Every 6 months",
    completed: true,
  },
];

export const INITIAL_VITAL_SERIES: VitalPoint[] = [
  { date: "Nov 18", systolic: 132, diastolic: 86, bmi: 24.6 },
  { date: "Nov 25", systolic: 129, diastolic: 84, bmi: 24.5 },
  { date: "Dec 02", systolic: 126, diastolic: 82, bmi: 24.4 },
  { date: "Dec 08", systolic: 124, diastolic: 80, bmi: 24.3 },
  { date: "Dec 14", systolic: 122, diastolic: 78, bmi: 24.2 },
];

export const INITIAL_INSIGHTS: HealthInsightMetric[] = [
  {
    id: "ins-1",
    label: "Weight",
    value: "72.1",
    unit: "kg",
    dateLabel: "14 Dec 2026",
    status: "Tracked",
    trend: [73.4, 73.0, 72.7, 72.4, 72.1],
  },
  {
    id: "ins-2",
    label: "Systolic BP",
    value: "122.0",
    unit: "mmHg",
    dateLabel: "14 Dec 2026",
    status: "Watch",
    trend: [132, 129, 126, 124, 122],
  },
  {
    id: "ins-3",
    label: "Diastolic BP",
    value: "78.0",
    unit: "mmHg",
    dateLabel: "14 Dec 2026",
    status: "Normal",
    trend: [86, 84, 82, 80, 78],
  },
  {
    id: "ins-4",
    label: "Blood Glucose",
    value: "88.0",
    unit: "mg/dL",
    dateLabel: "14 Dec 2026",
    status: "Normal",
    trend: [94, 92, 91, 89, 88],
  },
  {
    id: "ins-5",
    label: "Sleep Duration",
    value: "7.5",
    unit: "hrs",
    dateLabel: "14 Dec 2026",
    status: "Normal",
    trend: [6.8, 7.1, 7.3, 7.4, 7.5],
  },
];

export const NETWORK_PROVIDERS: NetworkProvider[] = [
  {
    id: "net-1",
    name: "Apollo Multi-Specialty Hospital",
    type: "Hospital",
    detail: "24/7 Emergency · Cardiology · Internal Medicine",
    distance: "2.4 km away",
  },
  {
    id: "net-2",
    name: "Dr. Kavita Rao, MD",
    type: "Doctor",
    detail: "Senior Cardiologist · 14 yrs experience",
    distance: "Apollo Hospitals",
  },
  {
    id: "net-3",
    name: "Fortis Family Care Clinic",
    type: "Clinic",
    detail: "General Medicine · Dermatology · Pediatrics",
    distance: "1.1 km away",
  },
  {
    id: "net-4",
    name: "Dr. Sunita Rao, MD",
    type: "Doctor",
    detail: "Consultant Dermatologist · Preventive Skin Care",
    distance: "Fortis Hospital",
  },
];

export const EDUCATION_ARTICLES: EducationArticle[] = [
  {
    id: "edu-1",
    category: "High Blood Pressure",
    dateLabel: "May 03, 2026",
    title: "Understanding your blood pressure readings",
    author: "Dr. R. Fernandes",
    specialty: "Cardiology",
    likes: 103,
    comments: 12,
    tab: "Popular",
    summary:
      "Learn how systolic and diastolic numbers respond to sleep, hydration, and consistent morning measurement posture.",
    accentColor: "#0284C7",
  },
  {
    id: "edu-2",
    category: "Diabetes Care",
    dateLabel: "Oct 01, 2026",
    title: "Living well with diabetes: daily habits that help",
    author: "Dr. Priya Nair",
    specialty: "Endocrinology",
    likes: 88,
    comments: 9,
    tab: "Popular",
    summary:
      "Simple post-meal 15-minute walks and fiber-first breakfast sequencing help smooth daily glycemic curves.",
    accentColor: "#0F766E",
  },
  {
    id: "edu-3",
    category: "General Health",
    dateLabel: "Nov 18, 2026",
    title: "Choosing a daily multivitamin: what the label tells you",
    author: "Health Buxus Clinical Team",
    specialty: "Nutrition",
    likes: 41,
    comments: 4,
    tab: "Latest",
    summary:
      "How to evaluate bioavailable forms, avoid mega-dose overlaps, and align supplements with annual lab panels.",
    accentColor: "#E85D3F",
  },
];

export const INITIAL_INSURANCE: InsurancePolicy[] = [
  {
    id: "pol-1",
    title: "Family Floater Plan",
    provider: "Star Health Insurance",
    policyNumber: "SH-FF-884210",
    sumInsured: "₹10,00,000",
    status: "Active",
  },
  {
    id: "pol-2",
    title: "Personal Accident Cover",
    provider: "ICICI Lombard",
    policyNumber: "IL-PA-220934",
    sumInsured: "₹5,00,000",
    status: "Expires in 24 days",
  },
  {
    id: "pol-3",
    title: "Critical Illness Shield",
    provider: "HDFC Ergo",
    policyNumber: "HE-CI-119872",
    sumInsured: "₹15,00,000",
    status: "Expired",
  },
];

export const INITIAL_NOTIFICATIONS: NotificationItem[] = [
  {
    id: "not-1",
    title: "Time for Metformin 500mg",
    detail: "Your morning dose is due now.",
    timeLabel: "Just now",
    category: "medication",
    unread: true,
  },
  {
    id: "not-2",
    title: "Upcoming visit tomorrow",
    detail: "Dr. Sharma — General check-up at 10:30 AM.",
    timeLabel: "2h ago",
    category: "visit",
    unread: true,
  },
  {
    id: "not-3",
    title: "Blood pressure trend is improving",
    detail: "Systolic readings dropped 10 mmHg over the past 4 weeks.",
    timeLabel: "Yesterday",
    category: "insight",
    unread: true,
  },
  {
    id: "not-4",
    title: "Security check-in",
    detail: "Your account was verified from this trusted browser.",
    timeLabel: "2d ago",
    category: "security",
    unread: true,
  },
  {
    id: "not-5",
    title: "Family member linked",
    detail: "Priya Narayan now has view access to shared emergency records.",
    timeLabel: "5d ago",
    category: "security",
    unread: false,
  },
];
