import { numbered } from "./numbered.js";

const months = [
  "jan(?:uary)?",
  "feb(?:ruary)?",
  "mar(?:ch)?",
  "apr(?:il)?",
  "may",
  "jun(?:e)?",
  "jul(?:y)?",
  "aug(?:ust)?",
  "sep(?:t(?:ember)?)?",
  "oct(?:ober)?",
  "nov(?:ember)?",
  "dec(?:ember)?",
].join("|");

const iso = "\\d{4}-\\d{2}-\\d{2}";
const monthday = `\\b(?:${months})\\.? \\d{1,2}(?:st|nd|rd|th)?\\b`;
const daymonth = `\\b\\d{1,2}(?:st|nd|rd|th)? (?:${months})\\b`;

const dated = new RegExp(`^- .*(?:${iso}|${monthday}|${daymonth})`, "i");

export const check = (text) =>
  numbered(text)
    .filter(({ row }) => dated.test(row))
    .map(({ line }) => ({ line, message: "has a date" }));
