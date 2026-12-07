const batch = dataform.projectConfig.vars.lab_batch || "1";
if (!["1", "2"].includes(batch)) throw new Error("lab_batch must be 1 or 2");
const asOf = batch === "1" ? "2026-11-30" : "2026-12-03";
const bad = dataform.projectConfig.vars.inject_bad_data === "true";
module.exports = { batch, asOf, bad };
