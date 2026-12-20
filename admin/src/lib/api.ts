// Backend API-г дуудах туслах. next.config.ts-ийн rewrite-аар /api -> backend.
export class ApiError extends Error {
  constructor(
    public status: number,
    public code: string,
    message?: string,
  ) {
    super(message ?? code);
  }
}

/** Backend-гүй туршилт: .env.local-д NEXT_PUBLIC_DEMO=1 (lib/demo.ts) */
const DEMO = process.env.NEXT_PUBLIC_DEMO === "1";

export async function api<T>(path: string, init?: Omit<RequestInit, "body"> & { json?: unknown }): Promise<T> {
  const { json, ...rest } = init ?? {};
  if (DEMO) {
    const { demoApi } = await import("./demo");
    return (await demoApi(path, rest.method ?? "GET", json)) as T;
  }
  const res = await fetch(path, {
    ...rest,
    headers: { "content-type": "application/json", ...rest.headers },
    body: json !== undefined ? JSON.stringify(json) : undefined,
    credentials: "include",
  });
  const data = await res.json().catch(() => null);
  if (!res.ok) throw new ApiError(res.status, data?.error ?? `HTTP_${res.status}`, data?.message);
  return data as T;
}

// ---- Төрлүүд (backend-ийн src/db/schema.ts-тэй ижил) ----
export type Urgency = "EMERGENCY" | "TODAY" | "SOON" | "SELF_CARE";
export type AppointmentStatus = "PENDING" | "CONFIRMED" | "ARRIVED" | "COMPLETED" | "CANCELLED" | "NO_SHOW";

export type Me = { id: string; name: string | null; phone: string; role: "PATIENT" | "DOCTOR" | "ADMIN" };

export type AdminAppointment = {
  id: string;
  startsAt: string;
  status: AppointmentStatus;
  reason: string | null;
  patient: { id: string; name: string | null; phone: string; registerNo: string | null; allergies?: string[]; bloodType?: string | null };
  doctor: { id: string; name: string; department: { nameMn: string } };
  assessment: { urgency: Urgency | null; reasons?: string[]; ai?: { summary: string } | null } | null;
  familyMember?: { name: string; relation: string } | null;
  doctorNote?: string | null;
};

export type Stats = {
  date: string;
  freeSlots?: number;
  appointments: number;
  byStatus: Partial<Record<AppointmentStatus, number>>;
  urgent: number;
  activeDoctors: number;
};

export type Doctor = {
  id: string;
  name: string;
  fee: number;
  rating: number;
  room: string | null;
  department: { nameMn: string };
  hospital: { name: string };
};

export type Visit = { startsAt: string; department: string; status: AppointmentStatus };

export type PatientRow = {
  id: string;
  name: string | null;
  phone: string;
  registerNo: string | null;
  birthDate: string | null;
  sex: string | null;
  visits: number;
  lastVisit: Visit | null;
  nextVisit: Visit | null;
};

export type PatientDetail = {
  patient: {
    id: string;
    name: string | null;
    phone: string;
    registerNo: string | null;
    sex: string | null;
    birthDate: string | null;
    bloodType: string | null;
    allergies: string[];
    createdAt: string;
  };
  visits: {
    id: string;
    startsAt: string;
    status: AppointmentStatus;
    reason: string | null;
    doctorNote: string | null;
    doctor: { id: string; name: string; department: { nameMn: string } };
    assessment: { urgency: Urgency | null; specialty: string | null } | null;
    familyMember: { name: string; relation: string } | null;
  }[];
  assessments: { id: string; urgency: Urgency | null; specialty: string | null; reasons: string[]; completedAt: string | null; createdAt: string }[];
  medications: { id: string; name: string; strength: string | null; times: string[]; endDate: string | null }[];
  glucose: { id: string; value: number; level: string; takenAt: string }[];
};

export type Report = {
  days: number;
  total: number;
  previousTotal: number;
  withTriage: number;
  byStatus: Partial<Record<AppointmentStatus, number>>;
  perDay: { date: string; n: number }[];
  byDepartment: { department: string; total: number; completed: number; noShow: number; cancelled: number }[];
};

/** Регистрийн дугаараас нас (жишээ: УБ95031212 -> 1995) эсвэл төрсөн огнооноос */
export function ageOf(p: { birthDate: string | null; registerNo: string | null }): number | null {
  let born: Date | null = p.birthDate ? new Date(p.birthDate) : null;
  const m = p.registerNo?.match(/^[А-ЯӨҮЁ]{2}(\d{2})(\d{2})(\d{2})/);
  if (!born && m) {
    let yy = Number(m[1]);
    let mm = Number(m[2]);
    if (mm > 20) {
      mm -= 20;
      yy += 2000;
    } else yy += 1900;
    born = new Date(yy, mm - 1, Number(m[3]));
  }
  if (!born || Number.isNaN(born.getTime())) return null;
  const now = new Date();
  let age = now.getFullYear() - born.getFullYear();
  if (now < new Date(now.getFullYear(), born.getMonth(), born.getDate())) age--;
  return age;
}

export type AdminDoctor = {
  id: string;
  name: string;
  room: string | null;
  fee: number;
  rating: number;
  slotMinutes: number;
  workDays: number[];
  workStart: string;
  workEnd: string;
  visibleInApp: boolean;
  bio: string | null;
  bookedToday: number;
  department: { slug: string; nameMn: string };
};
export type AdminDoctors = { departments: { slug: string; nameMn: string }[]; doctors: AdminDoctor[] };

export type ScheduleSlot = { startsAt: string; state: "free" | "booked" | "blocked" | "past"; patient?: string | null; appointmentId?: string; blockId?: string };
export type Schedule = {
  doctor: { id: string; name: string; workStart: string; workEnd: string; slotMinutes: number; workDays: number[] };
  from: string;
  days: { date: string; working: boolean; slots: ScheduleSlot[] }[];
  blocks: { id: string; startsAt: string; endsAt: string; reason: string | null }[];
};

export type Staff = { id: string; name: string | null; phone: string; role: "ADMIN" | "DOCTOR"; createdAt: string };

/** CSV татах (Excel нээнэ) */
export function downloadCsv(name: string, head: string[], rows: (string | number | null | undefined)[][]) {
  const esc = (v: unknown) => `"${String(v ?? "").replaceAll('"', '""')}"`;
  const text = "\uFEFF" + [head.map(esc).join(","), ...rows.map((r) => r.map(esc).join(","))].join("\n");
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([text], { type: "text/csv;charset=utf-8" }));
  a.download = name;
  a.click();
  URL.revokeObjectURL(a.href);
}

export type AdminPackage = {
  id: string;
  nameMn: string;
  nameEn: string;
  descriptionMn: string;
  descriptionEn: string;
  price: number;
  departmentSlug: string;
  items: { mn: string; en: string }[];
  active: boolean;
};
