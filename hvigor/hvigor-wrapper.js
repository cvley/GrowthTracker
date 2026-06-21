"use strict";
Object.defineProperty(exports, "__esModule", ({ value: true }));
const path = require("path");
const fs = require("fs");
const child_process = require("child_process");
const hvigorHome = process.env.HVIGOR_HOME || path.join(require("os").homedir(), ".hvigor");
const wrapperVersion = "5.0.0";
const hvigorCliPath = path.join(hvigorHome, wrapperVersion, "hvigor", "bin", "hvigor.js");
if (fs.existsSync(hvigorCliPath)) {
  const args = process.argv.slice(2);
  const result = child_process.spawnSync(process.execPath, [hvigorCliPath, ...args], {
    stdio: "inherit",
    cwd: path.resolve(__dirname, ".."),
    env: process.env
  });
  process.exit(result.status || 0);
}
else {
  console.error("[hvigor-wrapper] local hvigor not found at", hvigorCliPath);
  console.error("please run DevEco Studio sync project or install hvigor manually.");
  process.exit(1);
}
