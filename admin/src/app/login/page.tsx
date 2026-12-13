"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { api, ApiError } from "@/lib/api";

/** A1 Нэвтрэх. Одоогоор утас + OTP (backend-тэй ижил). TODO(Anujin): Figma A1 шиг и-мэйл/нууц үг болгох бол backend-д endpoint нэмнэ. */
export default function LoginPage() {
  const router = useRouter();
  const [phone, setPhone] = useState("");
  const [code, setCode] = useState("");
  const [sent, setSent] = useState(false);
  const [devCode, setDevCode] = useState<string>();
  const [error, setError] = useState<string>();
  const [loading, setLoading] = useState(false);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setError(undefined);
    setLoading(true);
    try {
      if (!sent) {
        const r = await api<{ devCode?: string }>("/api/auth/otp/request", { method: "POST", json: { phone } });
        setSent(true);
        setDevCode(r.devCode);
      } else {
        const r = await api<{ user: { role: string } }>("/api/auth/otp/verify", { method: "POST", json: { phone, code } });
        if (r.user.role === "PATIENT") throw new ApiError(403, "FORBIDDEN", "Зөвхөн эмнэлгийн ажилтан нэвтэрнэ");
        router.replace("/dashboard");
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : "Алдаа гарлаа");
    } finally {
      setLoading(false);
    }
  }

  return (
    <main style={{ minHeight: "100vh", display: "grid", placeItems: "center", padding: 24 }}>
      <form onSubmit={submit} className="card" style={{ width: 400 }} aria-labelledby="title">
        <h1 id="title" className="t-heading-h3" style={{ marginTop: 0 }}>
          Эмнэлгийн самбарт нэвтрэх
        </h1>
        <p className="muted">Зөвхөн эмнэлгийн ажилтан, эмчид зориулагдсан.</p>
        {!sent ? (
          <div className="field">
            <label htmlFor="phone">Утасны дугаар</label>
            <input id="phone" inputMode="tel" autoComplete="tel" value={phone} onChange={(e) => setPhone(e.target.value)} placeholder="9911 9911" required />
            <span className="help">ⓘ Баталгаажуулах код SMS-ээр ирнэ</span>
          </div>
        ) : (
          <div className="field">
            <label htmlFor="code">Код</label>
            <input id="code" inputMode="numeric" autoComplete="one-time-code" maxLength={6} value={code} onChange={(e) => setCode(e.target.value)} required />
            <span className="help">ⓘ {devCode ? `DEV код: ${devCode}` : "6 оронтой код"}</span>
          </div>
        )}
        {error && (
          <p className="help error" role="alert">
            ⚠ {error}
          </p>
        )}
        <button className="btn btn-primary" style={{ width: "100%" }} disabled={loading}>
          {sent ? "Нэвтрэх" : "Код авах"}
        </button>
      </form>
    </main>
  );
}
