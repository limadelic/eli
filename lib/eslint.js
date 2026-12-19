import stylistic from "@stylistic/eslint-plugin";
import nocomments from "./eslint/nocomments.js";
import noalias from "./eslint/noalias.js";
import noqualified from "./eslint/noqualified.js";
import { word } from "./eslint/word.js";

export default [
  {
    files: ["**/*.js"],
    languageOptions: { ecmaVersion: "latest", sourceType: "module" },
    plugins: {
      "@stylistic": stylistic,
      local: { rules: { nocomments, noalias, noqualified } },
    },
    linterOptions: { noInlineConfig: true },
    rules: {
      "max-lines-per-function": ["error", { max: 5 }],
      "max-lines": ["error", { max: 100 }],
      complexity: ["error", 1],
      "max-depth": ["error", 2],
      "max-params": ["error", 5],
      "@stylistic/max-len": ["error", 80],
      "id-match": ["error", word.source],
      "no-negated-condition": "error",
      "no-debugger": "error",
      "no-unused-expressions": "error",
      "no-unused-vars": "error",
      "no-self-compare": "error",
      "no-constant-condition": "error",
      "no-constant-binary-expression": "error",
      "local/nocomments": "error",
      "local/noalias": "error",
      "local/noqualified": "error",
    },
  },
];
