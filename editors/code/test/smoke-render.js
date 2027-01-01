// Smoke test for the `fpp-diagram-render` CLI bundle (dist/fpp-diagram-render.js).
//
// Always: lay out a canned sprotty SGraph (`--json`) and check the SVG has the
// component box, every port, and port labels placed on the expected side.
// When an `fpp-diagram` binary is available (workspace build or PATH): also run
// the full pipeline on a small FPP model.

const assert = require("assert");
const fs = require("fs");
const os = require("os");
const path = require("path");
const { spawnSync } = require("child_process");

const here = __dirname;
const cli = path.join(here, "..", "dist", "fpp-diagram-render.js");
const fixtures = path.join(here, "fixtures");

function run(args) {
    const result = spawnSync(process.execPath, [cli, ...args], { encoding: "utf8" });
    assert.strictEqual(result.status, 0, `cli failed: ${result.stderr}`);
    return result.stdout;
}

function translateX(svg, id) {
    const m = new RegExp(`<g id="${id.replace(/\./g, "\\.")}" transform="translate\\((-?[0-9.]+),`).exec(svg);
    assert.ok(m, `missing element ${id}`);
    return Number(m[1]);
}

// 1. Layout + SVG from a canned SGraph.
{
    const svg = run(["--json", path.join(fixtures, "component.json")]);
    assert.ok(svg.startsWith("<?xml"), "svg header");
    assert.ok(/<rect class="sprotty-node task component-active"/.test(svg), "active component box");
    for (const id of ["Demo.Widget.cmdIn.0", "Demo.Widget.tlmIn.0", "Demo.Widget.tlmOut.0"]) {
        assert.ok(svg.includes(`id="${id}"`), `port ${id}`);
    }
    assert.ok(/class="sprotty-port port-guarded"/.test(svg), "guarded port styling");
    assert.ok(svg.includes(">tlmOut</text>"), "port label text");
    // Input ports sit on the west edge (x <= 0 within the node), outputs on the east.
    const widgetWidth = Number(/<rect class="sprotty-node[^"]*" width="([0-9.]+)"/.exec(svg)[1]);
    assert.ok(translateX(svg, "Demo.Widget.cmdIn.0") <= 0, "input port on west side");
    assert.ok(translateX(svg, "Demo.Widget.tlmOut.0") >= widgetWidth - 10, "output port on east side");
    // Light theme swaps the palette.
    const light = run(["--json", path.join(fixtures, "component.json"), "--theme", "light"]);
    assert.ok(light.includes('fill="#ffffff"'), "light background");
    console.log("smoke-render: layout + svg OK");
}

// 2. Full pipeline through fpp-diagram, when a binary is available.
{
    const repoRoot = path.resolve(here, "..", "..", "..");
    const candidates = [
        path.join(repoRoot, "target", "release", "fpp-diagram"),
        path.join(repoRoot, "target", "debug", "fpp-diagram"),
    ];
    let bin = candidates.find(p => fs.existsSync(p));
    if (!bin) {
        const which = spawnSync("fpp-diagram", ["--version"], { encoding: "utf8" });
        if (!which.error && which.status === 0) {
            bin = "fpp-diagram";
        }
    }
    if (!bin) {
        console.log("smoke-render: fpp-diagram not found, skipping full pipeline");
    } else {
        const out = path.join(fs.mkdtempSync(path.join(os.tmpdir(), "fpp-render-smoke-")), "widget.svg");
        run(["--fpp-diagram", bin, "--name", "Demo.Widget", "-o", out, path.join(fixtures, "component.fpp")]);
        const svg = fs.readFileSync(out, "utf8");
        assert.ok(svg.includes('id="Demo.Widget"'), "component node");
        assert.ok(svg.includes('id="Demo.Widget#logOut#1"'), "array port index 1");
        assert.ok(/class="sprotty-port port-sync"/.test(svg), "sync port styling");
        // Compact component diagram: one port per declaration, typed.
        const deployment = path.join(fixtures, "deployment.fpp");
        const compact = run(["--fpp-diagram", bin, "--name", "Rover.Mobility", "--compact-ports", deployment]);
        assert.ok(compact.includes(">motorOut: [6] Fw.Buffer</text>"), "compact port label");
        assert.ok(!compact.includes('id="Rover.Mobility#motorOut#1"'), "array drawn once");
        assert.ok(compact.includes(">timeCaller: Fw.Time</text>"), "special ports are drawn by default");
        const general = run(["--fpp-diagram", bin, "--name", "Rover.Mobility", "--compact-ports",
            "--hide-special-ports", deployment]);
        assert.ok(!general.includes("timeCaller"), "special ports are left out on request");
        assert.ok(general.includes(">motorOut: [6] Fw.Buffer</text>"), "general ports stay");

        // Collapsed topology of an FPP-only design: imported topologies are
        // single dashed nodes, parallel wires are a bus, implicit wires are dashed.
        const top = ["--fpp-diagram", bin, "--kind", "topology", "--name", "Rover.Rover"];
        const collapsed = run([...top, "--view", "collapsed", "--hide-unused-ports", deployment]);
        assert.strictEqual((collapsed.match(/data-topology="/g) || []).length, 2, "two collapsed topologies");
        assert.ok(collapsed.includes('class="sprotty-node topology-node"'), "dashed topology box");
        assert.ok(!collapsed.includes('id="Comms.radio"'), "imported instances are hidden");
        assert.ok(/class="edge-implicit edge-bus"/.test(collapsed), "implicit bus edge");
        assert.ok(collapsed.includes('class="edge-bus-slash"'), "buses are drawn by default");
        assert.strictEqual(run([...top, "--view", "collapsed", "--bundle-edges", "--hide-unused-ports", deployment]),
            collapsed, "--bundle-edges names the default");
        const wires = run([...top, "--view", "collapsed", "--no-bundle-edges", "--hide-unused-ports", deployment]);
        assert.ok(!wires.includes('class="edge-bus-slash"') && !/class="[^"]*edge-bus"/.test(wires), "--no-bundle-edges draws every wire");
        assert.ok((wires.match(/class="sprotty-edge/g) || []).length > (collapsed.match(/class="sprotty-edge/g) || []).length,
            "more lines without buses");
        assert.ok(collapsed.includes("timeCaller -&gt;"), "pattern connections are drawn by default");
        const plain = run([...top, "--view", "collapsed", "--hide-pattern-connections", deployment]);
        assert.ok(!plain.includes("timeCaller -&gt;"), "pattern connections are left out on request");
        const flat = run([...top, deployment]);
        assert.ok(flat.includes('id="Comms.radio"'), "flattened view is unchanged");
        assert.ok(!flat.includes("data-topology"), "flattened view has no topology nodes");

        // Boundary ports of a subtopology are chevrons with centred labels.
        const sub = run(["--fpp-diagram", bin, "--kind", "topology", "--name", "Comms.Subtopology",
            "--view", "collapsed", deployment]);
        assert.ok(/<polygon class="sprotty-node boundary-port boundary-output"/.test(sub), "output chevron");
        assert.ok(/text-anchor="middle"[^>]*>uplink</.test(sub), "boundary label");

        // Document set: one image per topology, a Markdown fragment, an interactive page.
        const docDir = fs.mkdtempSync(path.join(os.tmpdir(), "fpp-render-doc-"));
        const listed = run([...top, "--document", docDir, "--theme", "light", deployment]).trim().split("\n");
        const names = fs.readdirSync(docDir).sort();
        assert.deepStrictEqual(names, [
            "Cdh.Subtopology.svg", "Comms.Subtopology.svg",
            "Rover.Rover.html", "Rover.Rover.md", "Rover.Rover.svg",
        ]);
        assert.strictEqual(listed.length, names.length, "every written file is listed");
        const md = fs.readFileSync(path.join(docDir, "Rover.Rover.md"), "utf8");
        assert.ok(md.startsWith("![Topology Rover.Rover](Rover.Rover.svg)"), "top-level image first");
        assert.strictEqual((md.match(/<details>/g) || []).length, 2, "one details block per subtopology");
        assert.ok(md.includes("> ![Topology Comms.Subtopology](Comms.Subtopology.svg)"), "subtopology image");
        // Every bus is listed under its diagram with the wires it stands for.
        assert.ok(md.includes("| Bus | Wires | Connections |"), "bus table in the fragment");
        const busRows = md.split("\n").filter(l => / to `[^`]+` \| \d+ \| /.test(l));
        assert.ok(busRows.length > 0, "a row per bus");
        for (const row of busRows) {
            const cells = row.split(" | ");
            assert.strictEqual(cells[2].split("<br>").length, Number(cells[1]), `wires listed: ${row}`);
            assert.ok(cells[2].includes(" -> "), "a wire names both ports");
        }
        const page = fs.readFileSync(path.join(docDir, "Rover.Rover.html"), "utf8");
        assert.ok(page.includes('<table class="buses">'), "bus table in the page");
        assert.strictEqual((page.match(/<section data-name="/g) || []).length, 3, "one section per topology");
        assert.ok(!page.includes("<?xml"), "svg is inlined without the xml declaration");

        // Misuse is reported, not silently ignored.
        const bad = spawnSync(process.execPath, [cli, "--name", "Rover.Imager", "--document", docDir, deployment],
            { encoding: "utf8" });
        assert.notStrictEqual(bad.status, 0, "--document needs a topology");
        assert.ok(bad.stderr.includes("--document requires --kind topology"));
        const escape = spawnSync(process.execPath, [cli, "--kind", "topology", "--name", "../Rover",
            "--document", docDir, deployment], { encoding: "utf8" });
        assert.notStrictEqual(escape.status, 0, "--name cannot leave the output directory");
        assert.ok(escape.stderr.includes("is not a qualified name"));
        assert.deepStrictEqual(fs.readdirSync(docDir).sort(), names, "nothing written on misuse");
        // connectionGroup is spelled connection-group for fpp-diagram
        const group = run(["--fpp-diagram", bin, "--kind", "connectionGroup", "--name", "Rover.Rover.Commanding", deployment]);
        assert.ok(group.includes("<svg"), "connection group rendered");

        // include: resolved by the shared front end, relative to the file that has it
        const incDir = fs.mkdtempSync(path.join(os.tmpdir(), "fpp-render-inc-"));
        fs.mkdirSync(path.join(incDir, "sub"));
        fs.writeFileSync(path.join(incDir, "ports.fppi"), "port P\n");
        fs.writeFileSync(path.join(incDir, "c.fpp"),
            'include "ports.fppi" # shared ports\npassive component C {\n  sync input port pIn: P\n}\n');
        const included = run(["--fpp-diagram", bin, "--name", "C", path.join(incDir, "c.fpp")]);
        assert.ok(included.includes('id="C#pIn#0"'), "include with a trailing comment");
        // an include inside a component, in a directory below the file
        fs.writeFileSync(path.join(incDir, "sub", "ports.fppi"), "sync input port pIn: P\n");
        fs.writeFileSync(path.join(incDir, "p.fpp"), "port P\n");
        fs.writeFileSync(path.join(incDir, "a.fpp"),
            'passive component A { include "sub/ports.fppi" }\ninstance a: A base id 0x100\ntopology T { instance a }\n');
        const nested = run(["--fpp-diagram", bin, "--kind", "topology", "--name", "T",
            path.join(incDir, "a.fpp"), path.join(incDir, "p.fpp")]);
        assert.ok(nested.includes('id="a#pIn#0"'), "include inside a component, below the file");
        // a line that reads as an include inside a code string is text, not a directive
        fs.writeFileSync(path.join(incDir, "s.fpp"), [
            "passive component S {}", "instance s: S base id 0x100 {", '  phase 1 """',
            '  include "nothere.h"', '  """', "}", "topology U { instance s }", ""].join("\n"));
        const inString = run(["--fpp-diagram", bin, "--kind", "topology", "--name", "U", path.join(incDir, "s.fpp")]);
        assert.ok(inString.includes('id="s"'), "include inside a code string is not read");
        // an error is located in the user's file, and no temporary unit is named
        const badFile = path.join(incDir, "bad.fpp");
        fs.writeFileSync(badFile, "passive component B {\n  sync input port pIn: Missing\n}\n");
        const located0 = spawnSync(process.execPath, [cli, "--fpp-diagram", bin, "--name", "B", badFile,
            path.join(incDir, "p.fpp")], { encoding: "utf8" });
        assert.notStrictEqual(located0.status, 0, "an undefined port type is an error");
        assert.ok(located0.stderr.includes(`${badFile}:2:`), `error location names the user's file: ${located0.stderr}`);
        assert.ok(!located0.stderr.includes("unit.fpp"), "no temporary unit in the error location");
        // an error in an included file is located in that file
        fs.writeFileSync(path.join(incDir, "sub", "bad.fppi"), "sync input port qIn: Missing\n");
        fs.writeFileSync(path.join(incDir, "d.fpp"), 'passive component D {\n  include "sub/bad.fppi"\n}\n');
        const located1 = spawnSync(process.execPath, [cli, "--fpp-diagram", bin, "--name", "D",
            path.join(incDir, "d.fpp")], { encoding: "utf8" });
        assert.notStrictEqual(located1.status, 0);
        assert.ok(located1.stderr.includes(`${path.join(incDir, "sub", "bad.fppi")}:1:`),
            `error location names the included file: ${located1.stderr}`);
        // the renderer reads no FPP source itself
        const cliSrc = path.join(__dirname, "..", "cli", "src");
        for (const f of fs.readdirSync(cliSrc)) {
            const text = fs.readFileSync(path.join(cliSrc, f), "utf8");
            assert.ok(!/mkdtemp|tmpdir|INCLUDE_RE|inlineIncludes/.test(text), `${f} makes no temporary unit and inlines no include`);
        }
        fs.rmSync(incDir, { recursive: true, force: true });

        // --locs: one input file, the definitions it uses found through a locs file
        // that also locates the input itself.
        const locsDir = fs.mkdtempSync(path.join(os.tmpdir(), "fpp-render-locs-"));
        fs.mkdirSync(path.join(locsDir, "build"));
        fs.writeFileSync(path.join(locsDir, "ports.fpp"), "module Fw {\n  port Cmd\n  port Tlm\n}\n");
        const located = path.join(locsDir, "gadget.fpp");
        fs.writeFileSync(located, "module Demo {\n  passive component Gadget {\n" +
            "    sync input port cmdIn: Fw.Cmd\n    output port tlmOut: [2] Fw.Tlm\n  }\n}\n");
        const locs = path.join(locsDir, "build", "locs.fpp");
        fs.writeFileSync(locs, 'locate port Fw.Cmd at "../ports.fpp"\nlocate port Fw.Tlm at "../ports.fpp"\n' +
            'locate component Demo.Gadget at "../gadget.fpp"\n');
        const viaLocs = run(["--fpp-diagram", bin, "--name", "Demo.Gadget", "--locs", locs, located]);
        assert.ok(viaLocs.includes('id="Demo.Gadget#tlmOut#1"'), "component rendered through the locs file");
        const alone = spawnSync(process.execPath, [cli, "--fpp-diagram", bin, "--name", "Demo.Gadget", located],
            { encoding: "utf8" });
        assert.notStrictEqual(alone.status, 0, "without --locs the port types are undefined");
        const two = spawnSync(process.execPath, [cli, "--fpp-diagram", bin, "--name", "Demo.Gadget", "--locs", locs,
            located, path.join(locsDir, "ports.fpp")], { encoding: "utf8" });
        assert.notStrictEqual(two.status, 0, "--locs takes one input file");
        assert.ok(two.stderr.includes("--locs takes exactly one .fpp file"));
        const missing = spawnSync(process.execPath, [cli, "--fpp-diagram", bin, "--name", "Demo.Gadget",
            "--locs", path.join(locsDir, "none.fpp"), located], { encoding: "utf8" });
        assert.notStrictEqual(missing.status, 0, "a missing locs file is an error");
        assert.ok(missing.stderr.includes("not found"));
        console.log(`smoke-render: full pipeline OK (${bin})`);
    }
}
