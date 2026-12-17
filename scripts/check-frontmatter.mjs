// Parses every skills/*/*/SKILL.md frontmatter with the `yaml` package, the
// parser the `skills` CLI uses. Claude Code reads frontmatter more leniently,
// so a description that only Claude Code accepts installs nowhere else.
import { readdirSync, readFileSync, existsSync } from "node:fs";
import { join } from "node:path";
import { parse } from "yaml";

const root = new URL("../skills/", import.meta.url).pathname;
let failures = 0;
let checked = 0;

for (const group of readdirSync(root, { withFileTypes: true })) {
  if (!group.isDirectory()) continue;
  for (const skill of readdirSync(join(root, group.name), { withFileTypes: true })) {
    if (!skill.isDirectory()) continue;
    const file = join(root, group.name, skill.name, "SKILL.md");
    if (!existsSync(file)) continue;
    checked++;
    const label = `skills/${group.name}/${skill.name}/SKILL.md`;
    const match = readFileSync(file, "utf8").match(/^---\r?\n([\s\S]*?)\r?\n---/);
    if (!match) {
      console.error(`${label}: no frontmatter`);
      failures++;
      continue;
    }
    try {
      const data = parse(match[1]);
      for (const key of ["name", "description"]) {
        if (typeof data?.[key] !== "string" || !data[key].trim()) {
          console.error(`${label}: missing ${key}`);
          failures++;
        }
      }
    } catch (error) {
      console.error(`${label}: ${error.message.split("\n")[0]}`);
      failures++;
    }
  }
}

if (failures) {
  console.error(`\n${failures} problem(s). Quote the value or reword it (": " inside a plain scalar starts a new key).`);
  process.exit(1);
}
console.log(`${checked} SKILL.md frontmatter blocks parse.`);
