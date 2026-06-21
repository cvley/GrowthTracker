/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * hvigor wrapper — DevEco Studio 启动构建的入口脚本
 * 运行时由 IDE 提供本机 hvigor 实现；本文件仅作工程识别占位。
 */
"use strict";
const path = require("path");
const fs = require("fs");
const { execSync } = require("child_process");

const ROOT = path.resolve(__dirname, "..");
const CONFIG = path.join(__dirname, "hvigor-config.json5");

function main() {
  if (!fs.existsSync(CONFIG)) {
    console.error("[hvigor-wrapper] hvigor-config.json5 not found:", CONFIG);
    process.exit(1);
  }
  try {
    require(path.join(ROOT, "node_modules", "@ohos", "hvigor", "bin", "hvigor.js"));
  } catch (err) {
    try {
      const args = process.argv.slice(2).join(" ");
      execSync("npx --no-install ohvigor " + args, { stdio: "inherit", cwd: ROOT });
    } catch (e) {
      // DevEco Studio 会在打开工程时通过 ohpm/hvigor 同步本地依赖，
      // 无需在本 wrapper 里手工安装；此处静默退出即可。
      console.warn("[hvigor-wrapper] local hvigor not bootstrapped; defer to IDE ohpm sync.");
      process.exit(0);
    }
  }
}

main();
