"use client";

/**
 * Tead admin UI бүрэлдэхүүнүүд. Хуудас бүр эндээс импортолно:
 *   import { Page, Badge, Urgency, Avatar, Icon, Drawer, Modal, Switch, Pager } from "@/components/ui";
 */
import { useEffect, useState, type ReactNode } from "react";
import type { AppointmentStatus, Urgency as UrgencyT } from "@/lib/api";
import { STATUS_LABEL, URGENCY_LABEL } from "@/lib/i18n";

// ---------- Икон (Lucide-ийн зам) ----------
const PATHS: Record<string, string> = {
  dashboard: "M3 3h7v9H3zM14 3h7v5h-7zM14 12h7v9h-7zM3 16h7v5H3z",
  calendar: "M8 2v4M16 2v4M3 10h18M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z",
  stethoscope: "M4.8 2.3A.3.3 0 1 0 5 2H4a2 2 0 0 0-2 2v5a6 6 0 0 0 12 0V4a2 2 0 0 0-2-2h-1a.2.2 0 1 0 .3.3M8 15v1a6 6 0 0 0 12 0v-4M20 10a2 2 0 1 0 0 4 2 2 0 0 0 0-4z",
  users: "M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2M9 7a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM22 21v-2a4 4 0 0 0-3-3.9M16 3.1a4 4 0 0 1 0 7.8",
  chart: "M3 3v18h18M7 16v-5M12 16V8M17 16v-3",
  settings: "M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z",
  clipboard: "M9 2h6v4H9zM16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2M9 12h6M9 16h6",
  search: "M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16zM21 21l-4.3-4.3",
  bell: "M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a1.9 1.9 0 0 0 3.4 0",
  plus: "M12 5v14M5 12h14",
  x: "M18 6 6 18M6 6l12 12",
  chevronDown: "m6 9 6 6 6-6",
  chevronLeft: "m15 18-6-6 6-6",
  chevronRight: "m9 18 6-6-6-6",
  arrowRight: "M5 12h14M12 5l7 7-7 7",
  download: "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M7 10l5 5 5-5M12 15V3",
  logout: "M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9",
  pencil: "M17 3a2.8 2.8 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5z",
  alert: "M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0zM12 9v4M12 17h.01",
  info: "M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20zM12 16v-4M12 8h.01",
  check: "M20 6 9 17l-5-5",
  swap: "M7 16V4M3 8l4-4 4 4M17 8v12M21 16l-4 4-4-4",
  lock: "M5 11h14v10H5zM8 11V7a4 4 0 0 1 8 0v4",
  image: "M3 3h18v18H3zM8.5 10a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3zM21 15l-5-5L5 21",
};

export function Icon({ name, size = 20, label }: { name: keyof typeof PATHS | string; size?: number; label?: string }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" aria-hidden={label ? undefined : true} role={label ? "img" : undefined} aria-label={label}>
      <path d={PATHS[name] ?? ""} />
    </svg>
  );
}

// ---------- Хуудасны хүрээ ----------
/** Дээд мөр (гарчиг + хайлт + огноо) + үндсэн хэсэг */
export function Page({ title, children, search = true }: { title: string; children: ReactNode; search?: boolean }) {
  const today = new Date();
  const days = ["Ням", "Даваа", "Мягмар", "Лхагва", "Пүрэв", "Баасан", "Бямба"];
  return (
    <>
      <header className="topbar">
        <h1 className="t-heading-h3">{title}</h1>
        {search && (
          <div className="search-box search">
            <Icon name="search" size={18} />
            <input className="input" type="search" placeholder="Өвчтөн, регистр, захиалга хайх" aria-label="Хайх" />
          </div>
        )}
        <span className="muted">
          {String(today.getMonth() + 1).padStart(2, "0")}/{String(today.getDate()).padStart(2, "0")} · {days[today.getDay()]}
        </span>
      </header>
      <div className="main" id="main">
        {children}
      </div>
    </>
  );
}

// ---------- Төлөв, яаралтай байдал ----------
const STATUS_VAR: Record<AppointmentStatus, string> = {
  PENDING: "pending",
  CONFIRMED: "confirmed",
  ARRIVED: "arrived",
  COMPLETED: "completed",
  CANCELLED: "cancelled",
  NO_SHOW: "no-show",
};

export function StatusBadge({ status }: { status: AppointmentStatus }) {
  const v = STATUS_VAR[status];
  return (
    <span className="badge" style={{ background: `var(--status-${v}-bg)`, color: `var(--status-${v}-text)` }}>
      {STATUS_LABEL[status]}
    </span>
  );
}

const URGENCY_STYLE: Record<UrgencyT, { bars: number; color: string }> = {
  EMERGENCY: { bars: 4, color: "var(--bg-error)" },
  TODAY: { bars: 3, color: "var(--bg-warning)" },
  SOON: { bars: 2, color: "var(--bg-info)" },
  SELF_CARE: { bars: 1, color: "var(--bg-success)" },
};

/** AI үнэлгээний хэмжүүр: ▬▬▬▭ Өнөөдөр үзүүл */
export function Urgency({ level }: { level: UrgencyT | null | undefined }) {
  if (!level) return <span className="muted">—</span>;
  const s = URGENCY_STYLE[level];
  return (
    <span className="urgency" style={{ color: s.color }}>
      <span className="bars" aria-hidden>
        {[0, 1, 2, 3].map((i) => (
          <i key={i} style={i < s.bars ? { background: s.color } : undefined} />
        ))}
      </span>
      {URGENCY_LABEL[level]}
    </span>
  );
}

export function initials(name: string | null | undefined) {
  return (name ?? "")
    .replace(/^(Др\.|Dr\.)\s*/, "")
    .split(/[\s.-]+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((s) => s[0]?.toUpperCase())
    .join("");
}

export function Avatar({ name, large }: { name: string | null | undefined; large?: boolean }) {
  return (
    <span className={`avatar${large ? " lg" : ""}`} aria-hidden>
      {initials(name)}
    </span>
  );
}

// ---------- Хуудаслалт ----------
export function Pager({ page, pages, total, from, to, onPage }: { page: number; pages: number; total: number; from: number; to: number; onPage: (p: number) => void }) {
  return (
    <div className="row">
      <span className="muted">
        {total}-ээс {from}–{to}
      </span>
      <span className="spacer" />
      <nav className="pager" aria-label="Хуудас">
        <button onClick={() => onPage(Math.max(1, page - 1))} aria-label="Өмнөх">
          <Icon name="chevronLeft" size={16} />
        </button>
        {Array.from({ length: pages }, (_, i) => i + 1).map((p) => (
          <button key={p} onClick={() => onPage(p)} aria-current={p === page ? "page" : undefined}>
            {p}
          </button>
        ))}
        <button onClick={() => onPage(Math.min(pages, page + 1))} aria-label="Дараах">
          <Icon name="chevronRight" size={16} />
        </button>
      </nav>
    </div>
  );
}

// ---------- Switch ----------
export function Switch({ checked, onChange, label }: { checked: boolean; onChange: (v: boolean) => void; label: string }) {
  return <button type="button" role="switch" className="switch" aria-checked={checked} aria-label={label} onClick={() => onChange(!checked)} />;
}

// ---------- Drawer / Modal ----------
function useEscape(onClose: () => void) {
  useEffect(() => {
    const h = (e: KeyboardEvent) => e.key === "Escape" && onClose();
    window.addEventListener("keydown", h);
    return () => window.removeEventListener("keydown", h);
  }, [onClose]);
}

/** Баруун талаас гарах самбар (A4) */
export function Drawer({ title, onClose, children, footer }: { title: string; onClose: () => void; children: ReactNode; footer?: ReactNode }) {
  useEscape(onClose);
  return (
    <div className="overlay" onClick={onClose}>
      <aside className="drawer" role="dialog" aria-modal="true" aria-label={title} onClick={(e) => e.stopPropagation()}>
        <header>
          <h2 className="t-heading-h3">{title}</h2>
          <button className="icon-btn" onClick={onClose} aria-label="Хаах">
            <Icon name="x" />
          </button>
        </header>
        <div className="body">{children}</div>
        {footer && <footer>{footer}</footer>}
      </aside>
    </div>
  );
}

/** Голд гарах цонх (A7 Эмч нэмэх г.м.) */
export function Modal({ title, onClose, children, footer }: { title: string; onClose: () => void; children: ReactNode; footer?: ReactNode }) {
  useEscape(onClose);
  return (
    <div className="overlay" onClick={onClose}>
      <section className="modal" role="dialog" aria-modal="true" aria-label={title} onClick={(e) => e.stopPropagation()}>
        <header>
          <h2 className="t-heading-h3">{title}</h2>
          <button className="icon-btn" onClick={onClose} aria-label="Хаах">
            <Icon name="x" />
          </button>
        </header>
        <div className="body">{children}</div>
        {footer && <footer>{footer}</footer>}
      </section>
    </div>
  );
}

/** Богино мэдэгдэл: const [toast, show] = useToast(); ... show("Хадгалагдлаа"); {toast} */
export function useToast(): [ReactNode, (msg: string) => void] {
  const [msg, setMsg] = useState<string>();
  useEffect(() => {
    if (!msg) return;
    const t = setTimeout(() => setMsg(undefined), 2500);
    return () => clearTimeout(t);
  }, [msg]);
  return [
    msg ? (
      <div className="toast" role="status">
        {msg}
      </div>
    ) : null,
    setMsg,
  ];
}

// ---------- Огноо ----------
const TZ = "Asia/Ulaanbaatar";
export const hhmm = (iso: string) => new Date(iso).toLocaleTimeString("mn-MN", { hour: "2-digit", minute: "2-digit", hour12: false, timeZone: TZ });
export const mmdd = (iso: string) => {
  const d = new Date(new Date(iso).toLocaleString("en-US", { timeZone: TZ }));
  return `${String(d.getMonth() + 1).padStart(2, "0")}/${String(d.getDate()).padStart(2, "0")}`;
};
export const todayIso = () => new Date(Date.now() + 8 * 3600_000).toISOString().slice(0, 10);
export const money = (n: number) => `${n.toLocaleString("en-US")}₮`;
