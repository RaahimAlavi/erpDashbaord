require("dotenv").config();
const app = require("./src/app");

const PORT = process.env.PORT || 4000;

app.listen(PORT, () => {
  const mode = process.env.USE_DUMMY_DATA === "true" ? "DUMMY DATA" : "LIVE DATABASE";
  console.log(`ERP backend running on http://localhost:${PORT}  [mode: ${mode}]`);
});
