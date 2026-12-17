import { hits } from "./ruling.js";

const words = [
  "fuck",
  "fucking",
  "fucked",
  "fuckin",
  "fucks",
  "fuckers",
  "motherfucker",
  "shit",
  "shitty",
  "bullshit",
  "cojones",
  "cojonazos",
  "pinga",
  "pingas",
  "repinga",
  "puta",
  "putas",
  "mierda",
  "mofo",
  "mofos",
].join("|");

const swear = new RegExp(`\\b(?:${words})\\b`, "i");

export const rule = "- A ruling has no swearing.";

export const check = hits((row) => swear.test(row), "has a swear word");
