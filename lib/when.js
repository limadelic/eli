export const when = (test, msg) => ({ true: [msg], false: [] })[test];
