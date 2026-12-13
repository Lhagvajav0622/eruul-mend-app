// Demo горим: backend асаалгүйгээр самбарыг туршина. .env.local-д NEXT_PUBLIC_DEMO=1
// Хариу нь жинхэнэ backend-тэй ижил хэлбэртэй (Figma-гийн жишээ өгөгдөл).
import type { AdminAppointment, AppointmentStatus, Urgency } from "./api";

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
    return { date: url.searchParams.get("date"), appointments: 64, byStatus: { ARRIVED: 31, PENDING: 12, NO_SHOW: 4, CANCELLED: 3 }, urgent: 6, activeDoctors: 12 };
  }
  if (p === "/api/admin/appointments") {
    state.rows ??= appointments(url.searchParams.get("date") ?? new Date().toISOString().slice(0, 10));
    const st = url.searchParams.get("status");
    return st ? state.rows.filter((r) => r.status === st) : state.rows;
  }
  if (p.startsWith("/api/admin/appointments/") && method === "PATCH") {
    const row = state.rows?.find((r) => r.id === p.split("/").pop());
    if (row) row.status = (body as { status: AppointmentStatus }).status;
    return row;
  }
  if (p === "/api/doctors") {
    return doctors.map((d, i) => ({ ...d, fee: 15000 + (i % 2) * 5000, rating: 4.6 + (i % 4) / 10, room: `${200 + i * 4} тоот`, hospital: { name: "УНТЭ" } }));
  }
  throw new Error(`Demo: ${method} ${p}`);
}
