import assert from "node:assert/strict";
import { test } from "node:test";
import { addVote, firstBroken, tally } from "./chain.js";

async function box() {
  let chain = [];
  for (const [code, choice] of [["A1", "Red"], ["B2", "Blue"], ["C3", "Red"]]) chain = await addVote(chain, { code, choice });
  return chain;
}

test("an untouched box adds up", async () => {
  const chain = await box();
  assert.equal(await firstBroken(chain, chain.at(-1).hash), 0);
  assert.deepEqual(tally(chain, ["Red", "Blue"]), [{ name: "Red", votes: 2 }, { name: "Blue", votes: 1 }]);
});

test("nobody votes twice, however they type their code", async () => {
  await assert.rejects(addVote(await box(), { code: " a1 ", choice: "Blue" }), /already been used/);
});

test("voter codes are not stored", async () => {
  assert.ok(!JSON.stringify(await box()).includes('"A1"'));
});

test("a changed vote is found", async () => {
  const chain = await box();
  chain[1] = { ...chain[1], choice: "Red" };
  assert.equal(await firstBroken(chain), 2);
});

test("a removed or moved vote is found", async () => {
  const chain = await box();
  assert.equal(await firstBroken([chain[0], chain[2]]), 2);
  assert.equal(await firstBroken([chain[1], chain[0], chain[2]]), 1);
});

test("rebuilding the whole box is caught by the observers' fingerprint", async () => {
  const lastSeen = (await box()).at(-1).hash;
  let forged = [];
  for (const code of ["A1", "B2", "C3"]) forged = await addVote(forged, { code, choice: "Blue" });
  assert.equal(await firstBroken(forged), 0);
  assert.notEqual(await firstBroken(forged, lastSeen), 0);
});
