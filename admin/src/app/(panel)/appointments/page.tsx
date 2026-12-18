"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { api, downloadCsv, type AdminAppointment, type AppointmentStatus, type Doctor } from "@/lib/api";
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
  const [moving, setMoving] = useState<AdminAppointment>();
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
        <button className="btn btn-secondary" onClick={() =>
            downloadCsv(
              `zahialga-${date}.csv`,
              ["Цаг", "Өвчтөн", "Регистр", "Утас", "Эмч", "Тасаг", "Төлөв", "Шалтгаан"],
              filtered.map((r) => [hhmm(r.startsAt), r.patient.name, r.patient.registerNo, r.patient.phone, r.doctor.name, r.doctor.department.nameMn, r.status, r.reason]),
            )
          }>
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
              <button className="btn btn-secondary" onClick={() => setMoving(open)}>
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
        <AddAppointment
          doctors={doctors}
          date={date}
          onClose={() => setAdding(false)}
          onDone={() => {
            setAdding(false);
            show("Захиалга нэмэгдлээ");
            load();
          }}
        />
      )}
      {moving && (
        <Reschedule
          appt={moving}
          onClose={() => setMoving(undefined)}
          onDone={() => {
            setMoving(undefined);
            setOpen(undefined);
            show("Цаг шилжлээ");
            load();
          }}
        />
      )}
      {toast}
    </Page>
  );
}

function AddAppointment({ doctors, date, onClose, onDone }: { doctors: Doctor[]; date: string; onClose: () => void; onDone: () => void }) {
  const [f, setF] = useState({ phone: "", name: "", doctorId: doctors[0]?.id ?? "", date: date < todayIso() ? todayIso() : date, time: "", reason: "" });
  const [slots, setSlots] = useState<{ startsAt: string }[]>();
  const [error, setError] = useState<string>();
  useEffect(() => {
    if (!f.doctorId) return;
    setSlots(undefined);
    api<{ slots: { startsAt: string }[] }>(`/api/doctors/${f.doctorId}/slots?date=${f.date}`)
      .then((r) => setSlots(r.slots))
      .catch(() => setSlots([]));
  }, [f.doctorId, f.date]);
  async function save() {
    if (!f.time) return setError("Цаг сонгоно уу");
    try {
      await api("/api/admin/appointments", { method: "POST", json: { ...f, name: f.name || undefined, reason: f.reason || undefined } });
      onDone();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Алдаа гарлаа");
    }
  }
  const free = slots ?? [];
  return (
    <Modal
      title="Захиалга нэмэх"
      onClose={onClose}
      footer={
        <>
          <span className="spacer" />
          <button className="btn btn-ghost" onClick={onClose}>
            Болих
          </button>
          <button className="btn btn-primary" onClick={save}>
            Хадгалах
          </button>
        </>
      }
    >
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16 }}>
        <div className="field">
          <label htmlFor="pn">Өвчтөний утас</label>
          <input id="pn" inputMode="tel" value={f.phone} onChange={(e) => setF({ ...f, phone: e.target.value })} placeholder="8811 2233" />
        </div>
        <div className="field">
          <label htmlFor="nm">Нэр (шинэ өвчтөн бол)</label>
          <input id="nm" value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} />
        </div>
        <div className="field">
          <label htmlFor="dc">Эмч</label>
          <select id="dc" value={f.doctorId} onChange={(e) => setF({ ...f, doctorId: e.target.value, time: "" })}>
            {doctors.map((d) => (
              <option key={d.id} value={d.id}>
                {d.name}
              </option>
            ))}
          </select>
        </div>
        <div className="field">
          <label htmlFor="dt">Огноо</label>
          <input id="dt" type="date" min={todayIso()} value={f.date} onChange={(e) => setF({ ...f, date: e.target.value, time: "" })} />
        </div>
      </div>
      <div className="field">
        <span style={{ fontWeight: 500 }}>Сул цаг</span>
        <div className="row" style={{ flexWrap: "wrap" }}>
          {!slots && <span className="muted">Ачаалж байна…</span>}
          {slots && !free.length && <span className="muted">Энэ өдөр сул цаг алга</span>}
          {free.map((s) => (
            <button key={s.startsAt} type="button" className="chip" aria-pressed={f.time === hhmm(s.startsAt)} onClick={() => setF({ ...f, time: hhmm(s.startsAt) })}>
              {hhmm(s.startsAt)}
            </button>
          ))}
        </div>
      </div>
      <div className="field">
        <label htmlFor="rs">Шалтгаан</label>
        <textarea id="rs" value={f.reason} onChange={(e) => setF({ ...f, reason: e.target.value })} placeholder="Халуурах, толгой өвдөх…" />
      </div>
    </Modal>
  );
}

function Reschedule({ appt, onClose, onDone }: { appt: AdminAppointment; onClose: () => void; onDone: () => void }) {
  const [day, setDay] = useState(todayIso() > appt.startsAt.slice(0, 10) ? todayIso() : new Date(new Date(appt.startsAt).getTime() + 8 * 3600_000).toISOString().slice(0, 10));
  const [time, setTime] = useState("");
  const [slots, setSlots] = useState<{ startsAt: string }[]>();
  const [error, setError] = useState<string>();
  useEffect(() => {
    setSlots(undefined);
    api<{ slots: { startsAt: string }[] }>(`/api/doctors/${appt.doctor.id}/slots?date=${day}`)
      .then((r) => setSlots(r.slots))
      .catch(() => setSlots([]));
  }, [appt.doctor.id, day]);
  async function save() {
    if (!time) return setError("Шинэ цаг сонгоно уу");
    try {
      await api(`/api/admin/appointments/${appt.id}`, { method: "PATCH", json: { startsAt: `${day}T${time}:00+08:00` } });
      onDone();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Алдаа гарлаа");
    }
  }
  const free = slots ?? [];
  return (
    <Modal
      title={`Цаг шилжүүлэх · ${appt.patient.name}`}
      onClose={onClose}
      footer={
        <>
          <span className="spacer" />
          <button className="btn btn-ghost" onClick={onClose}>
            Болих
          </button>
          <button className="btn btn-primary" onClick={save}>
            Шилжүүлэх
          </button>
        </>
      }
    >
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <p className="muted">
        Одоогийн цаг: {mmdd(appt.startsAt)} · {hhmm(appt.startsAt)} · {appt.doctor.name}
      </p>
      <div className="field">
        <label htmlFor="rd">Шинэ огноо</label>
        <input id="rd" type="date" min={todayIso()} value={day} onChange={(e) => { setDay(e.target.value); setTime(""); }} />
      </div>
      <div className="field">
        <span style={{ fontWeight: 500 }}>Сул цаг</span>
        <div className="row" style={{ flexWrap: "wrap" }}>
          {!slots && <span className="muted">Ачаалж байна…</span>}
          {slots && !free.length && <span className="muted">Энэ өдөр сул цаг алга</span>}
          {free.map((s) => (
            <button key={s.startsAt} type="button" className="chip" aria-pressed={time === hhmm(s.startsAt)} onClick={() => setTime(hhmm(s.startsAt))}>
              {hhmm(s.startsAt)}
            </button>
          ))}
        </div>
      </div>
      <p className="help">ⓘ Өвчтөний апп дээр шинэ цаг автоматаар харагдана.</p>
    </Modal>
  );
}
