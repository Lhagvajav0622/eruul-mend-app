"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { Avatar, Icon } from "./ui";

const NAV = [
  { href: "/dashboard", label: "Хянах самбар", icon: "dashboard" },
  { href: "/appointments", label: "Цаг захиалгууд", icon: "calendar" },
  { href: "/schedule", label: "Хуваарь", icon: "calendar" },
  { href: "/doctors", label: "Эмч нар", icon: "stethoscope" },
  { href: "/patients", label: "Өвчтөнүүд", icon: "users" },
  { href: "/packages", label: "Багц", icon: "clipboard" },
  { href: "/reports", label: "Тайлан", icon: "chart" },
  { href: "/settings", label: "Тохиргоо", icon: "settings" },
];

/** Эмчийн цэс (A10) */
const DOCTOR_NAV = [
  { href: "/today", label: "Өнөөдрийн үзлэг", icon: "clipboard" },
  { href: "/patients", label: "Өвчтөнүүд", icon: "users" },
  { href: "/schedule", label: "Миний хуваарь", icon: "calendar" },
];

export function Sidebar({ userName, role, onLogout }: { userName?: string; role?: string; onLogout?: () => void }) {
  const path = usePathname();
  const nav = role === "DOCTOR" ? DOCTOR_NAV : NAV;
  return (
    <nav className="sidebar" aria-label="Үндсэн цэс">
      <div className="brand">
        <div className="logo" aria-hidden />
        <div>
          <strong>Эрүүл мэнд</strong>
          <div className="muted" style={{ fontSize: 12 }}>
            Эмнэлгийн самбар
          </div>
        </div>
      </div>
      {nav.map((n) => (
        <Link key={n.href} href={n.href} className="nav-item" aria-current={path.startsWith(n.href) ? "page" : undefined}>
          <Icon name={n.icon} />
          {n.label}
        </Link>
      ))}
      <div className="user">
        <Avatar name={userName} />
        <div style={{ flex: 1, minWidth: 0 }}>
          <strong style={{ display: "block" }}>{userName}</strong>
          <span className="muted" style={{ fontSize: 12 }}>
            {role === "DOCTOR" ? "Эмч" : "Ресепшн · Админ"}
          </span>
        </div>
        {onLogout && (
          <button className="icon-btn" onClick={onLogout} aria-label="Гарах">
            <Icon name="logout" />
          </button>
        )}
      </div>
    </nav>
  );
}
