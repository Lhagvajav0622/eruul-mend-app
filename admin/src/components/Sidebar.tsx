"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";

const NAV = [
  { href: "/dashboard", label: "Хянах самбар", code: "A2" },
  { href: "/appointments", label: "Цаг захиалгууд", code: "A3" },
  { href: "/schedule", label: "Хуваарь", code: "A5" },
  { href: "/doctors", label: "Эмч нар", code: "A6" },
  { href: "/patients", label: "Өвчтөнүүд", code: "A8" },
  { href: "/reports", label: "Тайлан", code: "A11" },
  { href: "/settings", label: "Тохиргоо", code: "A12" },
];

export function Sidebar({ userName }: { userName?: string }) {
  const path = usePathname();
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
      {NAV.map((n) => (
        <Link key={n.href} href={n.href} className="nav-item" aria-current={path.startsWith(n.href) ? "page" : undefined}>
          {n.label}
        </Link>
      ))}
      <div style={{ marginTop: "auto" }} className="muted">
        {userName}
      </div>
    </nav>
  );
}
