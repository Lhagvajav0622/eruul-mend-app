// Demo горим: backend асаалгүйгээр самбарыг туршина. .env.local-д NEXT_PUBLIC_DEMO=1
// Хариу нь жинхэнэ backend-тэй ижил хэлбэртэй (Figma-гийн жишээ өгөгдөл).
import type { AdminAppointment, AppointmentStatus, PatientDetail, PatientRow, Report, Urgency } from "./api";

const names = ["Б. Сараа", "Б. Тэмүүжин", "Ц. Номин", "А. Тэмүүлэн", "Д. Ганзориг", "Г. Мөнхзул", "О. Энхжин", "Н. Болд"];
const regs = ["УБ95031212", "УБ21051534", "БЭ99120101", "СБ00041212", "ЧД88112233", "ХУ97050505", "УЕ93040404", "ТЭ85020202"];
const doctors = [
  { id: "d1", name: "Др. Бат-Эрдэнэ", department: { nameMn: "Дотрын" } },
  { id: "d2", name: "Др. Саруул", department: { nameMn: "Дотрын" } },
  { id: "d3", name: "Др. Номин", department: { nameMn: "Мэдрэлийн" } },
  { id: "d4", name: "Др. Ганболд", department: { nameMn: "Зүрх судасны" } },
  { id: "d5", name: "Др. Оюунаа", department: { nameMn: "Хүүхдийн" } },
];
const statuses: AppointmentStatus[] = ["ARRIVED", "CONFIRMED", "CANCELLED", "COMPLETED", "PENDING", "NO_SHOW", "CONFIRMED", "COMPLETED"];
const urg: (Urgency | null)[] = ["TODAY", "SOON", "TODAY", "EMERGENCY", "SOON", null, "EMERGENCY", "SELF_CARE"];

function appointments(date: string): AdminAppointment[] {
  return Array.from({ length: 24 }, (_, i) => ({
    id: `a${i + 1}`,
    startsAt: new Date(`${date}T${String(9 + Math.floor(i / 3)).padStart(2, "0")}:${["00", "20", "40"][i % 3]}:00+08:00`).toISOString(),
    status: statuses[i % statuses.length],
    reason: i % 2 ? "Халуурах, толгой өвдөх" : null,
    patient: { id: `p${i % 8}`, name: names[i % 8], phone: "88112233", registerNo: regs[i % 8] },
    doctor: doctors[i % doctors.length],
    assessment: { urgency: urg[i % urg.length] },
  }));
}

const state: { rows?: AdminAppointment[] } = {};

export async function demoApi(path: string, method: string, body: unknown): Promise<unknown> {
  await new Promise((r) => setTimeout(r, 200));
  const url = new URL(path, "http://x");
  const p = url.pathname;
  if (p === "/api/me") return { id: "u0", name: "Н. Сарантуяа", phone: "99119911", role: "ADMIN" };
  if (p === "/api/auth/otp/request") return { ok: true, devCode: "472910" };
  if (p === "/api/auth/otp/verify") return { token: "demo", user: { role: "ADMIN" } };
  if (p === "/api/auth/logout") return { ok: true };
  if (p === "/api/admin/stats") {
    return { date: url.searchParams.get("date"), appointments: 64, byStatus: { ARRIVED: 31, PENDING: 12, NO_SHOW: 4, CANCELLED: 3 }, urgent: 6, activeDoctors: 12, freeSlots: 38 };
  }
  if (p === "/api/admin/appointments") {
    state.rows ??= appointments(url.searchParams.get("date") ?? new Date().toISOString().slice(0, 10));
    const st = url.searchParams.get("status");
    return st ? state.rows.filter((r) => r.status === st) : state.rows;
  }
  if (p.startsWith("/api/admin/appointments/") && method === "PATCH") {
    const row = state.rows?.find((r) => r.id === p.split("/").pop());
    if (row) Object.assign(row, body);
    return row;
  }
  if (p === "/api/doctors") {
    return doctors.map((d, i) => ({ ...d, fee: 15000 + (i % 2) * 5000, rating: 4.6 + (i % 4) / 10, room: `${200 + i * 4} тоот`, hospital: { name: "УНТЭ" } }));
  }
  if (p === "/api/admin/patients") {
    const q = (url.searchParams.get("q") ?? "").toLowerCase();
    return patients().filter((x) => !q || `${x.name} ${x.registerNo} ${x.phone}`.toLowerCase().includes(q));
  }
  if (p.endsWith("/medications") && method === "POST") return { id: "rx", ...(body as object) };
  if (p.startsWith("/api/admin/patients/")) return patientDetail(p.split("/").pop()!);
  if (p === "/api/admin/reports") return report(Number(url.searchParams.get("days") ?? 30));
  if (p === "/api/admin/doctors" && method === "GET") return { departments: deps, doctors: adminDoctors() };
  if (p.startsWith("/api/admin/doctors")) return { id: "dx", ...(body as object) };
  if (p === "/api/admin/schedule") return schedule(url.searchParams.get("doctorId") ?? "d1", url.searchParams.get("from") ?? new Date().toISOString().slice(0, 10));
  if (p.startsWith("/api/admin/schedule-blocks")) return { id: "b1", ...(body as object) };
  if (p.match(/^\/api\/doctors\/[^/]+\/slots$/)) {
    const date = url.searchParams.get("date")!;
    return { date, slots: ["10:00", "10:20", "11:40", "14:00", "15:20"].map((t) => ({ startsAt: new Date(`${date}T${t}:00+08:00`).toISOString() })) };
  }
  if (p === "/api/admin/appointments" && method === "POST") return { id: "ax", status: "CONFIRMED" };
  if (p === "/api/admin/packages" && method === "GET") {
    return [
      { id: "full-checkup", nameMn: "Бүтэн биеийн шинжилгээ", nameEn: "Full body check-up", descriptionMn: "Цус, шээс, зүрх, элэг, бөөрний 12 үзүүлэлт", descriptionEn: "", price: 100000, departmentSlug: "internal", items: [{ mn: "Цусны ерөнхий шинжилгээ", en: "" }, { mn: "ЭКГ", en: "" }], active: true },
    ];
  }
  if (p.startsWith("/api/admin/packages")) return { ok: true };
  if (p === "/api/admin/staff" && method === "GET") {
    return [
      { id: "s1", name: "Н. Сарантуяа", phone: "+97699119911", role: "ADMIN", createdAt: day(-90) },
      { id: "s2", name: "Б. Оюунчимэг", phone: "+97699112233", role: "ADMIN", createdAt: day(-60) },
      { id: "s3", name: "Др. Бат-Эрдэнэ", phone: "+97688001122", role: "DOCTOR", createdAt: day(-30) },
    ];
  }
  if (p.startsWith("/api/admin/staff")) return { ok: true };
  throw new Error(`Demo: ${method} ${p}`);
}

const deps = [
  { slug: "internal", nameMn: "Дотрын" },
  { slug: "neuro", nameMn: "Мэдрэлийн" },
  { slug: "cardio", nameMn: "Зүрх судасны" },
  { slug: "pediatrics", nameMn: "Хүүхдийн" },
];

function adminDoctors() {
  return doctors.map((d, i) => ({
    id: d.id,
    name: d.name,
    room: `${200 + i * 4} тоот`,
    fee: 15000 + (i % 2) * 5000,
    rating: 4.6 + (i % 4) / 10,
    slotMinutes: 20,
    workDays: i === 3 ? [1, 3, 5] : [1, 2, 3, 4, 5],
    workStart: "09:00",
    workEnd: "17:00",
    visibleInApp: i !== 4,
    bio: null,
    bookedToday: 8 - i,
    department: deps.find((x) => x.nameMn === d.department.nameMn) ?? deps[0],
  }));
}

function schedule(doctorId: string, from: string) {
  const d = doctors.find((x) => x.id === doctorId) ?? doctors[0];
  const days = Array.from({ length: 7 }, (_, i) => {
    const date = new Date(new Date(`${from}T12:00:00+08:00`).getTime() + i * 86_400_000).toISOString().slice(0, 10);
    const working = i < 5;
    const slots = working
      ? Array.from({ length: 8 }, (_, h) => {
          const startsAt = new Date(`${date}T${String(9 + h).padStart(2, "0")}:00:00+08:00`).toISOString();
          const state = (h + i) % 3 === 0 ? "booked" : h === 4 ? "blocked" : "free";
          return { startsAt, state, patient: state === "booked" ? names[(h + i) % 8] : null, blockId: state === "blocked" ? "b1" : undefined };
        })
      : [];
    return { date, working, slots };
  });
  return { doctor: { id: d.id, name: d.name, workStart: "09:00", workEnd: "17:00", slotMinutes: 60, workDays: [1, 2, 3, 4, 5] }, from, days, blocks: [] };
}

const day = (offset: number, hm = "10:00") => new Date(Date.now() + offset * 86_400_000).toISOString().slice(0, 10) + `T${hm}:00+08:00`;

function patients(): PatientRow[] {
  return names.map((name, i) => ({
    id: `p${i}`,
    name,
    phone: ["88112233", "88112233", "99110101", "88001212", "99002233", "88550505", "91190404", "80800202"][i],
    registerNo: regs[i],
    birthDate: null,
    sex: null,
    visits: 1 + (i % 4),
    lastVisit: { startsAt: new Date(day(-(i * 9 + 1))).toISOString(), department: doctors[i % doctors.length].department.nameMn, status: "COMPLETED" },
    nextVisit: i % 3 === 1 ? { startsAt: new Date(day(i + 1, "14:00")).toISOString(), department: doctors[i % doctors.length].department.nameMn, status: "CONFIRMED" } : null,
  }));
}

function patientDetail(id: string): PatientDetail {
  const p = patients().find((x) => x.id === id) ?? patients()[1];
  return {
    patient: { ...p, bloodType: "O(I) Rh+", allergies: ["Пенициллин"], createdAt: new Date(day(-60)).toISOString() },
    visits: [0, 1, 2].map((k) => ({
      id: `${id}-v${k}`,
      startsAt: new Date(day(-(k * 20 + 1))).toISOString(),
      status: k ? "COMPLETED" : "ARRIVED",
      reason: ["Халуурах", "Ханиалгах", "Урьдчилан сэргийлэх үзлэг"][k],
      doctorNote: k ? "Амьсгалын дээд замын халдвар" : null,
      doctor: doctors[k],
      assessment: { urgency: (["TODAY", "SOON", "SELF_CARE"] as Urgency[])[k], specialty: null },
      familyMember: null,
    })),
    assessments: [
      { id: "as1", urgency: "TODAY", specialty: "internal", reasons: ["Халуун 38.5-аас дээш"], completedAt: new Date(day(-1)).toISOString(), createdAt: new Date(day(-1)).toISOString() },
    ],
    medications: [{ id: "m1", name: "Парацетамол", strength: "500 мг", times: ["08:00", "20:00"], endDate: null }],
    glucose: [],
  };
}

function report(days: number): Report {
  const perDay = Array.from({ length: Math.min(days, 90) }, (_, i) => ({ date: day(i - Math.min(days, 90) + 1).slice(0, 10), n: 25 + ((i * 37) % 30) }));
  const total = perDay.reduce((s, d) => s + d.n, 0);
  return {
    days,
    total,
    previousTotal: Math.round(total * 0.88),
    withTriage: Math.round(total * 0.6),
    byStatus: { COMPLETED: Math.round(total * 0.85), NO_SHOW: Math.round(total * 0.06), CANCELLED: Math.round(total * 0.04) },
    perDay,
    byDepartment: [
      { department: "Дотрын", total: Math.round(total * 0.35), completed: Math.round(total * 0.32), noShow: 12, cancelled: 8 },
      { department: "Хүүхдийн", total: Math.round(total * 0.25), completed: Math.round(total * 0.23), noShow: 6, cancelled: 4 },
      { department: "Мэдрэлийн", total: Math.round(total * 0.15), completed: Math.round(total * 0.13), noShow: 9, cancelled: 3 },
    ],
  };
}
