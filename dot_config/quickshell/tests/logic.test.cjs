const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");

function load(name) {
    const context = vm.createContext({});
    vm.runInContext(fs.readFileSync(path.join(__dirname, "..", name), "utf8"), context);
    return context;
}
const state = load("State.js");
const search = load("Search.js");
const normalize = value => JSON.parse(JSON.stringify(value));

let ws = state.applyWorkspaces([], {WorkspacesChanged:{workspaces:[
    {id:1, idx:1, output:"eDP-1", is_active:true, is_focused:true},
    {id:2, idx:2, output:"eDP-1", is_active:false, is_focused:false},
    {id:3, idx:1, output:"HDMI-A-1", is_active:true, is_focused:false}
]}});
assert.equal(ws.length, 3);
const old = ws;
ws = state.applyWorkspaces(ws, {WorkspaceActivated:{id:2, focused:true}});
assert.deepEqual(normalize(ws.map(w => [w.id, w.is_active, w.is_focused])),
    [[1,false,false],[2,true,true],[3,true,false]]);
assert.equal(old[0].is_active, true, "must not mutate old snapshots");
ws = state.applyWorkspaces(ws, {WorkspaceActivated:{id:3, focused:false}});
assert.equal(ws.find(w => w.id === 2).is_focused, true);
ws = state.applyWorkspaces(ws, {WorkspaceUrgencyChanged:{id:1, urgent:true}});
assert.equal(ws[0].is_urgent, true);
ws = state.applyWorkspaces(ws, {WorkspaceActiveWindowChanged:{workspace_id:2, active_window_id:7}});
assert.equal(ws[1].active_window_id, 7);
assert.deepEqual(normalize(state.forOutput(ws, "eDP-1").map(w => w.id)), [1,2]);
assert.equal(state.applyWorkspaces(ws, {WindowFocusChanged:{id:7}}), ws);
assert.equal(state.applyWorkspaces(ws, {WorkspaceActivated:{id:999, focused:true}}), ws);
assert.equal(state.applyWorkspaces(ws, {WorkspacesChanged:{workspaces:[]}}).length, 0);

const apps = [
    {name:"Firefox",id:"firefox",genericName:"Web Browser",keywords:["internet"]},
    {name:"Foot",id:"foot",genericName:"Terminal",keywords:["shell"]},
    {name:"GNU Emacs",id:"emacs",genericName:"Text Editor",keywords:["code"]},
    {name:"File Manager",id:"files",genericName:"",keywords:[]}
];
const names = q => normalize(search.search(apps,q).map(e=>e.name));
assert.deepEqual(names(""),["File Manager","Firefox","Foot","GNU Emacs"]);
assert.equal(names("fire")[0],"Firefox");
assert.equal(names("ffx")[0],"Firefox");
assert.equal(names("web browser")[0],"Firefox");
assert.equal(names("text emacs")[0],"GNU Emacs");
assert.equal(names("terminal")[0],"Foot");
assert.deepEqual(names(" NONEXISTENT "),[]);
console.log("Niri reducer and launcher search tests passed.");
