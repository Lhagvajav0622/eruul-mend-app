// Өвчтөнүүдийн жишээ өгөгдөл (A8, A9, A10). Backend-д /api/admin/patients нэмэгдмэгц энийг API-аар солино.
export type Patient = {
  id: string;
  name: string;
  register: string;
  age: number;
  phone: string;
  lastVisit: string;
  nextVisit: string | null;
};

export const PATIENTS: Patient[] = [
  { id: "p1", name: "Б. Сараа", register: "УБ95031212", age: 31, phone: "8811 2233", lastVisit: "11/12 · Дотрын", nextVisit: null },
  { id: "p2", name: "Б. Тэмүүжин", register: "УБ21051534", age: 4, phone: "8811 2233 (ээж)", lastVisit: "11/12 · Хүүхэд", nextVisit: "11/19 · 10:00" },
  { id: "p3", name: "Ц. Номин", register: "БЭ99120101", age: 26, phone: "9911 0101", lastVisit: "10/28 · Мэдрэл", nextVisit: null },
  { id: "p4", name: "А. Тэмүүлэн", register: "СБ00041212", age: 25, phone: "8800 1212", lastVisit: "10/20 · Үе мөч", nextVisit: "11/14 · 15:00" },
  { id: "p5", name: "Д. Ганзориг", register: "ЧД88112233", age: 37, phone: "9900 2233", lastVisit: "09/30 · Дотрын", nextVisit: "11/12 · 14:30" },
  { id: "p6", name: "Г. Мөнхзул", register: "ХУ97050505", age: 28, phone: "8855 0505", lastVisit: "09/12 · Дотрын", nextVisit: null },
  { id: "p7", name: "О. Энхжин", register: "УЕ93040404", age: 33, phone: "9119 0404", lastVisit: "09/05 · Арьс", nextVisit: null },
  { id: "p8", name: "Н. Болд", register: "ТЭ85020202", age: 41, phone: "8080 0202", lastVisit: "08/28 · Дотрын", nextVisit: "11/20 · 09:30" },
];
