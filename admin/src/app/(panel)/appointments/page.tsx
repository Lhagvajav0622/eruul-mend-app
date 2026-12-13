"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { api, type AdminAppointment, type AppointmentStatus, type Doctor } from "@/lib/api";
import { Avatar, Drawer, Icon, Modal, Page, Pager, StatusBadge, Urgency, hhmm, mmdd, todayIso, useToast } from "@/components/ui";

const TABS: { status: AppointmentStatus | ""; label: string }[] = [
  { status: "", label: "Бүгд" },
  { status: "ARRIVED", label: "Ирсэн" },
  { status: "PENDING", label: "Хүлээгдэж буй" },
  { status: "NO_SHOW", label: "Ирээгүй" },
  { status: "CANCELLED", label: "Цуцалсан" },
];
const PER_PAGE = 8;

/** A3 Цаг захиалгууд + A4 Захиалгын дэлгэрэнгүй (drawer) + "Захиалга нэмэх" (modal) - Anujin */
export default function Appointments() {
  const [date, setDate] = useState(todayIso());
  const [tab, setTab] = useState<AppointmentStatus | "">("");
  const [doctor, setDoctor] = useState("");
  const [rows, setRows] = useState<AdminAppointment[]>([]);
  const [doctors, setDoctors] = useState<Doctor[]>([]);
  const [page, setPage] = useState(1);
  const [open, setOpen] = useState<AdminAppointment>();
  const [adding, setAdding] = useState(false);
  const [error, setError] = useState<string>();
  const [toast, show] = useToast();

  const load = useCallback(() => {
    api<AdminAppointment[]>(`/api/admin/appointments?date=${date}`).then(setRows).catch((e) => setError(e.message));
  }, [date]);
  useEffect(load, [load]);
  useEffect(() => {
    api<Doctor[]>("/api/doctors").then(setDoctors).catch(() => undefined);
  }, []);

  const filtered = useMemo(
    () => rows.filter((r) => (!tab || r.status === tab) && (!doctor || r.doctor.id === doctor)),
    [rows, tab, doctor],
  );
  const pages = Math.max(1, Math.ceil(filtered.length / PER_PAGE));
  const shown = filtered.slice((page - 1) * PER_PAGE, page * PER_PAGE);

  async function setStatus(r: AdminAppointment, status: AppointmentStatus, msg: string) {
    await api(`/api/admin/appointments/${r.id}`, { method: "PATCH", json: { status } });
    show(msg);
    setOpen(undefined);
    load();
  }

  return (
    <Page title="Цаг захиалгууд">
      <div className="row" style={{ flexWrap: "wrap" }}>
        <label className="filter">
          <span>Огноо:</span>
          <input type="date" value={date} onChange={(e) => setDate(e.target.value)} />
        </label>
        <label className="filter">
          <span>Эмч:</span>
          <select value={doctor} onChange={(e) => setDoctor(e.target.value)}>
            <option value="">Бүгд</option>
            {doctors.map((d) => (
              <option key={d.id} value={d.id}>
                {d.name}
              </option>
            ))}
          </select>
        </label>
        <span className="spacer" />
        <button className="btn btn-secondary" onClick={() => show("Excel файл татагдлаа")}>
          <Icon name="download" size={18} /> Татах
        </button>
        <button className="btn btn-primary" onClick={() => setAdding(true)}>
          <Icon name="plus" size={18} /> Захиалга нэмэх
        </button>
      </div>

      <div className="tabs" role="tablist">
        {TABS.map((t) => (
          <button
            key={t.label}
            role="tab"
            className="tab"
            aria-selected={tab === t.status}
            onClick={() => {
              setTab(t.status);
              setPage(1);
            }}
          >
            {t.label} <span className="count">{t.status ? rows.filter((r) => r.status === t.status).length : rows.length}</span>
          </button>
        ))}
      </div>

      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <table className="data">
        <thead>
          <tr>
            <th scope="col">Цаг</th>
            <th scope="col">Өвчтөн</th>
            <th scope="col">Эмч</th>
            <th scope="col">AI үнэлгээ</th>
            <th scope="col">Төлөв</th>
            <th scope="col">Үйлдэл</th>
          </tr>
        </thead>
        <tbody>
          {shown.map((r) => (
            <tr key={r.id}>
              <td>
                {mmdd(r.startsAt)} · {hhmm(r.startsAt)}
              </td>
              <td>
                <strong>{r.patient.name ?? r.patient.phone}</strong>
                <span className="sub">{r.patient.registerNo}</span>
              </td>
              <td>
                {r.doctor.department.nameMn} · {r.doctor.name}
              </td>
              <td>
                <Urgency level={r.assessment?.urgency} />
              </td>
              <td>
                <StatusBadge status={r.status} />
              </td>
              <td>
                {r.status === "PENDING" || r.status === "CONFIRMED" ? (
                  <button className="btn btn-secondary btn-sm" onClick={() => setStatus(r, "ARRIVED", "Ирсэн гэж тэмдэглэлээ")}>
                    Ирсэн
                  </button>
                ) : (
                  <button className="btn btn-ghost btn-sm" onClick={() => setOpen(r)}>
                    Дэлгэрэнгүй <Icon name="arrowRight" size={16} />
                  </button>
                )}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
      <Pager page={page} pages={pages} total={filtered.length} from={filtered.length ? (page - 1) * PER_PAGE + 1 : 0} to={Math.min(page * PER_PAGE, filtered.length)} onPage={setPage} />

      {/* A4 Захиалгын дэлгэрэнгүй */}
      {open && (
        <Drawer
          title={`Захиалга #${open.id.toUpperCase()}`}
          onClose={() => setOpen(undefined)}
          footer={
            <>
              <button className="btn btn-primary" onClick={() => setStatus(open, "ARRIVED", "Ирсэн гэж тэмдэглэлээ")}>
                Ирсэн гэж тэмдэглэх
              </button>
              <button className="btn btn-secondary" onClick={() => show("Шилжүүлэх цонх (дараа нэмнэ)")}>
                Шилжүүлэх
              </button>
              <span className="spacer" />
              <button className="btn btn-danger" onClick={() => setStatus(open, "CANCELLED", "Захиалга цуцлагдлаа")}>
                Цуцлах
              </button>
            </>
          }
        >
          <div className="row">
            <Avatar name={open.patient.name} large />
            <div>
              <strong className="t-heading-h4">{open.patient.name}</strong>
              <div className="muted">
                {open.patient.registerNo} · {open.patient.phone}
              </div>
            </div>
            <span className="spacer" />
            <StatusBadge status={open.status} />
          </div>
          <dl className="dl card">
            <dt>Огноо, цаг</dt>
            <dd>
              {mmdd(open.startsAt)} · {hhmm(open.startsAt)}
            </dd>
            <dt>Эмч</dt>
            <dd>
              {open.doctor.department.nameMn} · {open.doctor.name}
            </dd>
            <dt>AI үнэлгээ</dt>
            <dd>
              <Urgency level={open.assessment?.urgency} />
            </dd>
            <dt>Шалтгаан</dt>
            <dd>{open.reason ?? "—"}</dd>
          </dl>
        </Drawer>
      )}

      {/* Захиалга нэмэх */}
      {adding && (
        <Modal
          title="Захиалга нэмэх"
          onClose={() => setAdding(false)}
          footer={
            <>
              <span className="spacer" />
              <button className="btn btn-ghost" onClick={() => setAdding(false)}>
                Болих
              </button>
              <button
                className="btn btn-primary"
                onClick={() => {
                  setAdding(false);
                  show("Захиалга нэмэгдлээ");
                }}
              >
                Хадгалах
              </button>
            </>
          }
        >
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16 }}>
            <div className="field">
              <label htmlFor="pn">Өвчтөний утас эсвэл регистр</label>
              <input id="pn" placeholder="8811 2233" />
            </div>
            <div className="field">
              <label htmlFor="dc">Эмч</label>
              <select id="dc">
                {doctors.map((d) => (
                  <option key={d.id}>{d.name}</option>
                ))}
              </select>
            </div>
            <div className="field">
              <label htmlFor="dt">Огноо</label>
              <input id="dt" type="date" defaultValue={date} />
            </div>
            <div className="field">
              <label htmlFor="tm">Цаг</label>
              <input id="tm" type="time" defaultValue="14:00" />
            </div>
          </div>
          <div className="field">
            <label htmlFor="rs">Шалтгаан</label>
            <textarea id="rs" placeholder="Халуурах, толгой өвдөх…" />
          </div>
        </Modal>
      )}
      {toast}
    </Page>
  );
}
