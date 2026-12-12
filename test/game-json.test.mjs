// Run with: npm test
import { test } from "node:test";
import assert from "node:assert/strict";
import { fileURLToPath } from "node:url";
import fs from "node:fs";
import path from "node:path";
import { listGames, loadGame } from "../lib/verify.mjs";

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), "..");

test("every game names its original as a GitHub owner/repo", () => {
  const games = listGames(root);
  assert.ok(games.length > 0);
  for (const g of games) {
    const { meta } = loadGame(root, g);
    assert.match(meta.original?.repo ?? "", /^[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?\/[A-Za-z0-9._-]+$/, g);
  }
});

test("every game.json is formatted like rea-games new with a trailing newline", () => {
  const games = listGames(root);
  assert.ok(games.length > 0);
  for (const g of games) {
    const rel = `games/${g}/game.json`;
    const text = fs.readFileSync(path.join(root, rel), "utf8");
    assert.equal(text, JSON.stringify(JSON.parse(text), null, 2) + "\n", rel);
  }
});
