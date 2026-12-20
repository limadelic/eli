import { remark } from "remark";

export const tree = (text) => remark().parse(text);
