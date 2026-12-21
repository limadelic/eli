import { forked, kindof } from "./targets.js";

const kinded = {
  local: forked,
  lint: kindof,
  skill: () => "skill",
};

export const choose = (command, file) => kinded[command](file);
