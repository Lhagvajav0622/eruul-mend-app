"use client";

import { use, useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { ageOf, api, type PatientDetail } from "@/lib/api";
import { Avatar, Icon, Page, StatusBadge, Urgency, hhmm, mmdd } from "@/components/ui";

type Tab = "visits" | "ai" | "rx" | "glucose";

/** A9 Өвчтөний профайл - Anujin */
export default function PatientProfile({ params }: { params: Promise<{ id: string }> }) {
  const { id } = use(params);
  const router = useRouter();
  const [d, setD] = useState<PatientDetail>();
  const [error, setError] = useState<string>();
  const [tab, setTab] = useState<Tab>("visits");

  useEffect(() => {
    api<PatientDetail>(`/api/admin/patients/${id}`)
      .then(setD)
      .catch((e) => setError(e.status === 404 ? "Өвчтөн олдсонгүй" : e.message));
  }, [id]);

  if (error)
    return (
      <Page title="Өвчтөн">
        <p className="help error" role="alert">⚠ {error}</p>
      </Page>
    );
  if (!d)
    return (
      <Page title="Өвчтөн">
        <p className="muted">Ачаалж байна…</p>
      </Page>
    );

  const p = d.patient;
  const age = ageOf(p);
  const tabs: [Tab, string, number][] = [
    ["visits", "Үзлэгүүд", d.visits.length],
    ["ai", "AI үнэлгээ", d.assessments.length],
    ["rx", "Эм", d.medications.length],
    ["glucose", "Сахар", d.glucose.length],
  ];

  return (
    <Page title={`Өвчтөн · ${p.name ?? p.phone}`}>
      <section className="card">
        <div className="row">
          <Avatar name={p.name} large />
          <div>
            <h2 className="t-heading-h3">{p.name ?? "Нэргүй"}</h2>
            <span className="muted">{[age !== null ? `${age} нас` : null, p.registerNo].filter(Boolean).join(" · ") || "—"}</span>
          </div>
          <span className="spacer" />
          <button className="btn btn-primary" onClick={() => router.push("/appointments")}>
            <Icon name="plus" size={18} /> Цаг авах
          </button>
        </div>
        <dl className="row" style={{ gap: 40, margin: "20px 0 0", flexWrap: "wrap" }}>
          {[
            ["Холбоо барих", p.phone],
            ["Цусны бүлэг", p.bloodType ?? "—"],
            ["Харшил", p.allergies.length ? p.allergies.join(", ") : "Байхгүй"],
            ["Анх бүртгэсэн", `${mmdd(p.createdAt)} · Апп`],
          ].map(([k, v]) => (
            <div key={k}>
              <dt className="muted" style={{ fontSize: 12 }}>
                {k}
              </dt>
              <dd style={{ margin: 0, fontWeight: 600, color: k === "Харшил" && p.allergies.length ? "var(--text-error)" : undefined }}>{v}</dd>
            </div>
          ))}
        </dl>
      </section>

      <div className="tabs" role="tablist">
        {tabs.map(([key, label, n]) => (
          <button key={key} role="tab" className="tab" aria-selected={tab === key} onClick={() => setTab(key)}>
            {label} <span className="count">{n}</span>
          </button>
        ))}
      </div>

      {tab === "visits" && (
        <table className="data">
          <thead>
            <tr>
              <th scope="col">Огноо</th>
              <th scope="col">Эмч</th>
              <th scope="col">Шалтгаан / тэмдэглэл</th>
              <th scope="col">AI үнэлгээ</th>
              <th scope="col">Төлөв</th>
            </tr>
          </thead>
          <tbody>
            {!d.visits.length && (
              <tr>
                <td colSpan={5} className="muted">Үзлэг алга</td>
              </tr>
            )}
            {d.visits.map((v) => (
              <tr key={v.id}>
                <td>
                  <strong>
                    {mmdd(v.startsAt)} · {hhmm(v.startsAt)}
                  </strong>
                </td>
                <td>
                  {v.doctor.name} · {v.doctor.department.nameMn}
                  {v.familyMember && <div className="muted">{v.familyMember.name} ({v.familyMember.relation})</div>}
                </td>
                <td>{v.doctorNote ?? v.reason ?? "—"}</td>
                <td>
                  <Urgency level={v.assessment?.urgency} />
                </td>
                <td>
                  <StatusBadge status={v.status} />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
      {tab === "ai" && (
        <table className="data">
          <thead>
            <tr>
              <th scope="col">Огноо</th>
              <th scope="col">Яаралтай байдал</th>
              <th scope="col">Шалтгаан</th>
            </tr>
          </thead>
          <tbody>
            {!d.assessments.length && (
              <tr>
                <td colSpan={3} className="muted">AI үнэлгээ алга</td>
              </tr>
            )}
            {d.assessments.map((a) => (
              <tr key={a.id}>
                <td>{mmdd(a.completedAt ?? a.createdAt)}</td>
                <td>{a.completedAt ? <Urgency level={a.urgency} /> : <span className="muted">Дуусаагүй</span>}</td>
                <td>{a.reasons.join(", ") || "—"}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
      {tab === "rx" && (
        <table className="data">
          <thead>
            <tr>
              <th scope="col">Эм</th>
              <th scope="col">Тун</th>
              <th scope="col">Уух цаг</th>
              <th scope="col">Дуусах</th>
            </tr>
          </thead>
          <tbody>
            {!d.medications.length && (
              <tr>
                <td colSpan={4} className="muted">Эм бүртгээгүй</td>
              </tr>
            )}
            {d.medications.map((m) => (
              <tr key={m.id}>
                <td>
                  <strong>{m.name}</strong>
                </td>
                <td>{m.strength ?? "—"}</td>
                <td>{m.times.join(", ") || "Шаардлагатай үед"}</td>
                <td>{m.endDate ? mmdd(m.endDate) : "—"}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
      {tab === "glucose" && (
        <table className="data">
          <thead>
            <tr>
              <th scope="col">Огноо</th>
              <th scope="col">Утга (ммоль/л)</th>
              <th scope="col">Түвшин</th>
            </tr>
          </thead>
          <tbody>
            {!d.glucose.length && (
              <tr>
                <td colSpan={3} className="muted">Хэмжилт алга</td>
              </tr>
            )}
            {d.glucose.map((g) => (
              <tr key={g.id}>
                <td>
                  {mmdd(g.takenAt)} · {hhmm(g.takenAt)}
                </td>
                <td>
                  <strong>{g.value}</strong>
                </td>
                <td>{({ LOW: "Бага", NORMAL: "Хэвийн", HIGH: "Өндөр" } as Record<string, string>)[g.level] ?? g.level}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
      <p className="help card" style={{ background: "var(--bg-subtle)" }}>
        <Icon name="info" size={18} /> Мэдээллийг зөвхөн өвчтөн хуваалцахыг зөвшөөрсөн хэсгээр харуулна. Хандалт бүр бүртгэгдэнэ.
      </p>
    </Page>
  );
}
