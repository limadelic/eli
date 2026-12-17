const limit = 40;

export const rule = `- The file has ${limit} lines or fewer.`;

const lines = (text) => text.replace(/\n$/, "").split("\n");

export const check = (text) =>
  lines(text)
    .slice(limit, limit + 1)
    .map(() => ({ line: limit + 1, message: `over ${limit} lines` }));
