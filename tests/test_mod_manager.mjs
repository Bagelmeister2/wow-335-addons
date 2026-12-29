// Checks mod-manager.html on a real, made-up game folder. Needs Node 20 or newer and nothing else.
//   node tests/test_mod_manager.mjs
// It runs the page's own engine script. The folder calls of the browser are replaced by a small stand-in over
// the disk that behaves like Chrome's: a new file is empty first, and its content appears only on close().
// It has NOT been run on Windows or with the WoW client.
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const html = fs.readFileSync(path.join(here, "..", "mod-manager.html"), "utf8");
const engine = /<script id="engine">([\s\S]*?)<\/script>/.exec(html)[1];
const MM = vm.runInThisContext(engine + "\nMM;");

const boxes = [];
process.on("exit", () => boxes.forEach(b => fs.rmSync(b, { recursive: true, force: true })));

/* ---------- the stand-in: every change to the disk is one numbered step, and the page can "die" at any of them ---------- */
const crash = { at: Infinity, n: 0, dead: false, once: false };
const err = (name, m = name) => new DOMException(m, name);
function step() {
  if (crash.dead) throw err("AbortError", "page closed");
  if (++crash.n === crash.at) { if (!crash.once) crash.dead = true; throw err("NoModificationAllowedError", "stopped here"); }
}
class FileH {
  kind = "file"; constructor(p) { this.p = p; this.name = path.basename(p); }
  async getFile() { try { return new Blob([fs.readFileSync(this.p)]); } catch { throw err("NotFoundError"); } }
  async createWritable() {
    const chunks = [];
    return { write: async b => { chunks.push(Buffer.from(b)); }, abort: async () => {}, close: async () => { step(); fs.writeFileSync(this.p, Buffer.concat(chunks)); } };
  }
}
class DirH {
  kind = "directory"; constructor(p) { this.p = p; this.name = path.basename(p); }
  async *entries() {
    let l; try { l = fs.readdirSync(this.p, { withFileTypes: true }); } catch { throw err("NotFoundError"); }
    for (const e of l) yield [e.name, e.isDirectory() ? new DirH(path.join(this.p, e.name)) : new FileH(path.join(this.p, e.name))];
  }
  async getDirectoryHandle(n, o = {}) {
    const p = path.join(this.p, n);
    if (!fs.existsSync(p)) { if (!o.create) throw err("NotFoundError"); step(); fs.mkdirSync(p); }
    return new DirH(p);
  }
  async getFileHandle(n, o = {}) {
    const p = path.join(this.p, n);
    if (!fs.existsSync(p)) { if (!o.create) throw err("NotFoundError"); step(); fs.writeFileSync(p, ""); }
    return new FileH(p);
  }
  async removeEntry(n, o = {}) {
    const p = path.join(this.p, n);
    if (!fs.existsSync(p)) throw err("NotFoundError");
    if (!fs.statSync(p).isDirectory()) { step(); fs.unlinkSync(p); return; }
    if (!o.recursive) throw err("InvalidModificationError");
    for (const e of fs.readdirSync(p)) await this.constructor.prototype.removeEntry.call(new DirH(p), e, o); // one step per file
    step(); fs.rmdirSync(p);
  }
}

/* ---------- a made-up repository and game folder ---------- */
const toc = (n, v) => `## Interface: 30300\n## Title: |cff00ff00${n}|r\n## Notes: Test addon\n## Version: ${v}\n## SavedVariables: ${n}DB\n\nmain.lua\n`;
const REPO1 = { "Alpha/Alpha.toc": toc("Alpha", "1.0.0"), "Alpha/main.lua": "print(1)\n", "Alpha/Art/a.tga": "\x00\x01\x02", "Alpha/old.lua": "old\n", "Beta/Beta.toc": toc("Beta", "2.0"), "Beta/main.lua": "beta\n", "docs/readme.md": "x", "README.md": "x" };
const REPO2 = { ...REPO1, "Alpha/Alpha.toc": toc("Alpha", "1.1.0"), "Alpha/main.lua": "print(2)\n", "Alpha/new.lua": "new\n", "Beta/main.lua": "beta changed, same version\n" };
delete REPO2["Alpha/old.lua"];
const asList = r => Object.entries(r).map(([p, t]) => Object.assign(new Blob([t]), { webkitRelativePath: "repo/" + p }));
const src1 = await MM.fromFolder(asList(REPO1)), src2 = await MM.fromFolder(asList(REPO2));

function box() {
  const b = fs.mkdtempSync(path.join(os.tmpdir(), "modman-")); boxes.push(b);
  const put = (p, t) => { p = path.join(b, p); fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, t); };
  put("Wow.exe", ""); put("Interface/AddOns/Blizzard_AuctionUI/Blizzard_AuctionUI.pub", "sig");
  put("Interface/AddOns/Stranger/Stranger.toc", toc("Stranger", "9")); put("Interface/AddOns/Stranger/main.lua", "keep me\n");
  put("WTF/Account/ME/SavedVariables/Alpha.lua", "AlphaDB = { gold = 5 }\n"); put("WTF/Account/ME/Realm/Char/AddOns.txt", "Alpha: enabled\n");
  return { b, put, dir: new DirH(b), at: p => path.join(b, p) };
}
function snap(dir, out = {}, pre = "") {
  if (!fs.existsSync(dir)) return out;
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) e.isDirectory() ? snap(path.join(dir, e.name), out, pre + e.name + "/") : (out[pre + e.name] = fs.readFileSync(path.join(dir, e.name), "latin1"));
  return out;
}
const part = (r, n) => Object.fromEntries(Object.entries(r).filter(([p]) => p.startsWith(n + "/")).map(([p, t]) => [p.slice(n.length + 1), t]));
const eq = (a, b) => JSON.stringify(Object.entries(a).sort()) === JSON.stringify(Object.entries(b).sort());
const row = async (root, src, n) => MM.look(root, n, src && src.addons.get(n), (await MM.loadState(root)).addons.get(n));
const reset = (at = Infinity, once = false) => Object.assign(crash, { at, once, n: 0, dead: false });

let passed = 0, failed = 0;
function ok(c, t) { if (c) console.log(`ok ${++passed} ${t}`); else { failed++; console.log(`NOT OK ${t}`); } }
async function throws(fn, re) { try { await fn(); return false; } catch (e) { return re.test(e.message + e.name); } }
const outside = g => ({ ...snap(g.at("WTF"), {}, "WTF/"), ...snap(g.at("Interface/AddOns/Stranger"), {}, "S/"), ...snap(g.at("Interface/AddOns/Blizzard_AuctionUI"), {}, "B/") });

/* ---------- reading ---------- */
ok(src1.addons.size === 2 && !src1.addons.has("docs"), "finds addons by their .toc and leaves docs out");
ok(src1.addons.get("Alpha").toc.title === "Alpha", "takes color codes out of titles");
ok(await MM.gitSha(new TextEncoder().encode("hello\n")) === "ce013625030ba8dba906f756967f9e9ca394464a", "checksums equal git's");
ok(["..", "a/b", "a:b", "con", "x.", "nul.txt", "a\u202eb", ""].every(n => !MM.safeName(n)) && MM.safeName("Tempo Bars-2.lua"), "refuses unsafe file names");
{
  const bad = await MM.fromFolder(asList({ ...REPO1, "Evil/Evil.toc": toc("Evil", "1"), "Evil/a:b.lua": "x" }));
  ok(!bad.addons.has("Evil") && bad.refused.includes("Evil"), "leaves out an addon that holds an unsafe file name");
}
ok(MM.cmpVersion("1.10", "1.9") === 1 && MM.cmpVersion("2.0", "2") === 0, "compares versions by number");
{
  const names = ["Alpha", "Beta"], z = await MM.makeZip(src2, names), back = await MM.fromZip(z, "zip");
  ok(eq(Object.fromEntries(await MM.fetchAddon(back, back.addons.get("Alpha"))), Object.fromEntries(await MM.fetchAddon(src2, src2.addons.get("Alpha")))), "a ZIP it packs can be read again, file for file");
}

/* ---------- normal use ---------- */
{
  const g = box(), root = await MM.resolveInterface(g.dir), before = outside(g);
  ok(root.name === "Interface", "finds Interface inside the game folder");
  ok(await throws(() => MM.resolveInterface(new DirH(g.at("Interface/AddOns"))), /folder above it/), "asks for the folder above when AddOns is chosen");
  ok(await throws(() => MM.resolveInterface(new DirH(g.at("WTF"))), /does not look like/), "refuses a folder that is not the game's");
  await MM.install(root, src1, await row(root, src1, "Alpha")); await MM.install(root, src1, await row(root, src1, "Beta"));
  ok(eq(snap(g.at("Interface/AddOns/Alpha")), part(REPO1, "Alpha")), "installs every file");
  ok((await row(root, src1, "Alpha")).status === "current" && (await row(root, src2, "Alpha")).status === "update", "sees an update by version");
  const b = await row(root, src2, "Beta");
  ok(b.status === "update" && b.version === b.repo.toc.version, "sees changed files under the same version number");
  g.put("Interface/AddOns/Alpha/mine.txt", "my notes");
  ok((await row(root, src2, "Alpha")).extra[0] === "mine.txt", "notices a file you added");
  await MM.install(root, src2, await row(root, src2, "Alpha"));
  ok(eq(snap(g.at("Interface/AddOns/Alpha")), { ...part(REPO2, "Alpha"), "mine.txt": "my notes" }), "updates, drops files the repository dropped, and keeps yours");
  await MM.turn(root, await row(root, src2, "Alpha"), false);
  ok(!fs.existsSync(g.at("Interface/AddOns/Alpha")) && (await row(root, src2, "Alpha")).place === "off", "turns off by moving the folder aside");
  await MM.turn(root, await row(root, src2, "Alpha"), true);
  ok(eq(snap(g.at("Interface/AddOns/Alpha")), { ...part(REPO2, "Alpha"), "mine.txt": "my notes" }) && !fs.existsSync(g.at("Interface/ModManager/off/Alpha")), "turns on again unchanged");
  let r = await row(root, src2, "Alpha");
  await MM.rollback(root, r, r.backups[0].id);
  ok(eq(snap(g.at("Interface/AddOns/Alpha")), { ...part(REPO1, "Alpha"), "mine.txt": "my notes" }), "rolls back to the version before");
  ok((await row(root, src2, "Alpha")).status === "update", "offers the update again after a rollback");
  await MM.remove(root, await row(root, src2, "Alpha"));
  r = await row(root, src2, "Alpha");
  ok(r.status === "none" && r.backups.length > 0, "removes, and keeps a backup");
  await MM.rollback(root, r, r.backups[0].id);
  ok(eq(snap(g.at("Interface/AddOns/Alpha")), { ...part(REPO1, "Alpha"), "mine.txt": "my notes" }), "brings a removed addon back");
  for (let i = 0; i < 6; i++) await MM.install(root, i % 2 ? src1 : src2, await row(root, i % 2 ? src1 : src2, "Beta"));
  ok((await MM.backups(root, "Beta")).length === 3, "keeps the three newest ordinary backups");
  ok(eq(outside(g), before), "never touches the WTF folder, other addons or the game's own");
  const s = await MM.strangers(root, src2.addons.keys());
  ok(s.others.join() === "Stranger" && s.game === 1, "lists folders that are not its own");
  g.put("Interface/ModManager/state.json", "{ broken");
  ok((await MM.loadState(root)).damaged && (await row(root, src1, "Alpha")).status === "foreign", "treats addons as not its own when its list is damaged");
}
{
  const g = box(), root = await MM.resolveInterface(g.dir);
  for (const [p, t] of Object.entries(REPO1)) if (/^(Alpha|Beta)\//.test(p)) g.put("Interface/AddOns/" + p, p.endsWith(".tga") ? t : t.replace(/\n/g, "\r\n"));
  ok((await row(root, src1, "Alpha")).status === "adopt", "a Windows checkout with CRLF line ends counts as the same");
  const was = snap(g.at("Interface/AddOns"));
  await MM.install(root, src1, await row(root, src1, "Alpha"));
  ok(eq(snap(g.at("Interface/AddOns")), was) && (await row(root, src1, "Alpha")).status === "current", "taking over an equal copy changes no file");
  ok((await row(root, src2, "Beta")).status === "foreign", "a different copy it did not install is marked so");
  await MM.install(root, src2, await row(root, src2, "Beta"));
  const [b] = await MM.backups(root, "Beta");
  ok(b.keep && !b.entry, "replacing such a copy keeps its backup for good");
  g.put("Interface/AddOns/Beta/main.lua", "edited");
  ok((await row(root, src2, "Beta")).status === "edited", "notices a file changed by hand");
  fs.renameSync(g.at("Interface/AddOns/Beta"), g.at("Interface/AddOns/beta"));
  await MM.install(root, src2, await row(root, src2, "Beta"));
  ok(!fs.existsSync(g.at("Interface/AddOns/beta")) && eq(snap(g.at("Interface/AddOns/Beta")), part(REPO2, "Beta")), "finds a folder whose letter case differs");
  const spoilt = { ...src2, read: async () => new TextEncoder().encode("wrong") };
  const kept = snap(g.at("Interface"));
  ok(await throws(async () => MM.install(root, spoilt, { ...(await row(root, src2, "Alpha")), status: "update" }), /checksum/) && eq(snap(g.at("Interface")), kept), "a wrong download changes nothing");
}

/* ---------- interruption: stop the page at every single disk step of every kind of change ---------- */
const start = async (g, how) => {
  const root = await MM.resolveInterface(g.dir);
  if (how !== "fresh") await MM.install(root, src1, await row(root, src1, "Alpha"));
  if (how === "off") await MM.turn(root, await row(root, src1, "Alpha"), false);
  return root;
};
const shape = g => ({ ...snap(g.at("Interface/AddOns/Alpha"), {}, "on/"), ...snap(g.at("Interface/ModManager/off/Alpha"), {}, "off/") });
const jobs = {
  "install": ["fresh", async root => MM.install(root, src1, await row(root, src1, "Alpha"))],
  "update": ["on", async root => MM.install(root, src2, await row(root, src2, "Alpha"))],
  "update while off": ["off", async root => MM.install(root, src2, await row(root, src2, "Alpha"))],
  "turning off": ["on", async root => MM.turn(root, await row(root, src1, "Alpha"), false)],
  "turning on": ["off", async root => MM.turn(root, await row(root, src1, "Alpha"), true)],
  "removal": ["on", async root => MM.remove(root, await row(root, src1, "Alpha"))]
};
for (const [name, [how, job]] of Object.entries(jobs)) {
  let g = box(), root = await start(g, how);
  const before = shape(g);
  reset(); await job(root); const steps = crash.n, after = shape(g);
  const bad = [];
  for (const which of ["undo", "redo", "error"]) for (let k = 1; k <= steps; k++) {
    reset(); g = box(); root = await start(g, how);
    const safe = outside(g);
    reset(k, which === "error"); let threw = null; try { await job(root); } catch (e) { threw = e; } reset();
    // While it is stopped, the game must never see a .toc beside missing files.
    const seen = snap(g.at("Interface/AddOns/Alpha"));
    if ("Alpha.toc" in seen && seen["Alpha.toc"] && !eq(seen, part(REPO1, "Alpha")) && !eq(seen, part(REPO2, "Alpha"))) bad.push(`${which} ${k}: half an addon is loadable`);
    const left = await MM.leftover(root);
    if (which === "error" && left) bad.push(`error ${k}: not undone by itself`);
    if (left && left.damaged) bad.push(`${which} ${k}: journal damaged`);
    if (left && left.pending) {
      await MM.resume(root, which);
      if (!eq(shape(g), which === "undo" ? before : after)) bad.push(`${which} ${k}: wrong files`);
    } else if (!eq(shape(g), before) && !eq(shape(g), after)) bad.push(`${which} ${k}: neither old nor new`);
    if (!eq(outside(g), safe)) bad.push(`${which} ${k}: touched something else`);
    const r = await row(root, src1, "Alpha"), st = !!r.entry === !!r.place;
    if (!st) bad.push(`${which} ${k}: list and folder disagree`);
    if (await MM.leftover(root)) bad.push(`${which} ${k}: still pending`);
    try { await MM.install(root, src2, await row(root, src2, "Alpha")); } catch (e) { bad.push(`${which} ${k}: next change fails: ${e.message}`); }
  }
  ok(!bad.length, `${name}: stopped at each of ${steps} disk steps, then undone, finished, or failed with an error${bad.length ? "\n  " + bad.slice(0, 8).join("\n  ") + `\n  (${bad.length})` : ""}`);
}
{
  // The recovery itself is interrupted too.
  const bad = [];
  for (const which of ["undo", "redo"]) for (let k = 1; k < 60; k++) {
    reset(); const g = box(), root = await start(g, "on"), before = shape(g);
    const real = snap(g.at("Interface/AddOns/Alpha"));
    reset(38); try { await jobs.update[1](root); } catch {} reset();
    const l = await MM.leftover(root); if (!l || !l.pending) { bad.push("no pending change to test with"); break; }
    reset(k); let done = true; try { await MM.resume(root, which); } catch { done = false; } reset();
    const l2 = await MM.leftover(root); if (l2 && l2.pending) await MM.resume(root, which);
    const want = which === "undo" ? before : Object.fromEntries(Object.entries(part(REPO2, "Alpha")).map(([p, t]) => ["on/" + p, t]));
    if (!eq(shape(g), want)) bad.push(`${which} ${k}`);
    if (done) break;
  }
  ok(!bad.length, "a recovery that is itself interrupted can be run again " + bad.slice(0, 5).join("; "));
}
{
  const g = box(), root = await start(g, "on");
  g.put("Interface/ModManager/journal.json", JSON.stringify({ v: 1, id: "../../x", id2: "y", name: "Stranger", phase: "commit" }));
  const was = outside(g);
  ok((await MM.leftover(root)).damaged && eq(outside(g), was) && await throws(() => MM.turn(root, { name: "Alpha" }, false), /earlier change/), "a tampered journal is refused, and blocks changes");
  await MM.setAsideJournal(root);
  ok(await MM.leftover(root) === null, "and can be put aside");
}
console.log(failed ? `FAILED: ${failed}` : "ALL PASS");
process.exitCode = failed ? 1 : 0;
