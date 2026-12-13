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
  patient: { id: string; name: string | null; phone: string; registerNo: string | null };
  doctor: { id: string; name: string; department: { nameMn: string } };
  assessment: { urgency: Urgency | null } | null;
};

export type Stats = {
  date: string;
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
