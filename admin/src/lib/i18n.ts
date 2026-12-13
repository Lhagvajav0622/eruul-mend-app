import mn from "@/i18n/mn.json";
import en from "@/i18n/en.json";

export type Lang = "mn" | "en";
export type Key = keyof typeof mn;

/** Апп-тай ижил текст (Figma Language variable). Админы шинэ текстийг i18n/*.json-д нэмээд `node tokens/build.mjs`. */
export const t = (key: Key, lang: Lang = "mn") => (lang === "en" ? en[key] : mn[key]) ?? key;

export const STATUS_LABEL: Record<string, string> = {
  PENDING: "Хүлээгдэж буй",
  CONFIRMED: "Баталгаажсан",
  ARRIVED: "Ирсэн",
  COMPLETED: "Үзлэг дууссан",
  CANCELLED: "Цуцалсан",
  NO_SHOW: "Ирээгүй",
};

export const URGENCY_LABEL: Record<string, string> = {
  EMERGENCY: "Яаралтай · 103",
  TODAY: "Өнөөдөр",
  SOON: "Ойрын өдрүүдэд",
  SELF_CARE: "Гэртээ",
};
