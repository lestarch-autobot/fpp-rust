// Parse Mermaid state diagrams with the Mermaid of this extension
// (`yarn.lock`), the one the state-machine view renders with.
//
//   node test/mermaid-parse.mjs --words
//       the words of the lexer of the state grammar, one per line
//   node test/mermaid-parse.mjs DIRECTORY
//       parse every `*.mmd` below DIRECTORY; `NAME.json` beside `NAME.mmd`
//       holds what the diagram must be: {"states": N, "choices": N, "edges": N},
//       the states and choices, the choices alone and the transitions of the
//       state machine. A choice is a node that Mermaid draws with the class
//       `choice`, which it does not for every `class` line it accepts.
//       Exit status 1 when a diagram is refused or is another diagram.
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { JSDOM } from 'jsdom';

const dom = new JSDOM('<!DOCTYPE html><body></body>');
globalThis.window = dom.window;
globalThis.document = dom.window.document;
const mermaid = (await import('mermaid')).default;

/** The diagram of a text: the ids of its states, of its choices and its transitions */
async function diagram(text) {
    await mermaid.parse(text);
    const db = (await mermaid.mermaidAPI.getDiagramFromText(text)).db;
    const states = new Set();
    let edges = 0;
    // A state Mermaid makes for `[*]` is marked as a start
    const state = (found) => {
        if (!found.start) {
            states.add(found.id);
        }
        walk(found.doc);
    };
    const walk = (doc) => {
        for (const statement of doc ?? []) {
            if (statement.stmt === 'state') {
                state(statement);
            } else if (statement.stmt === 'relation') {
                state(statement.state1);
                state(statement.state2);
                edges += 1;
            }
        }
    };
    const root = db.getRootDocV2();
    walk(Array.isArray(root) ? root : root.doc);
    const choices = new Set(db.getData().nodes
        .filter((node) => (node.cssClasses ?? '').split(' ').includes('choice'))
        .map((node) => node.id));
    return { states, choices, edges };
}

/** The words of the token rules of the lexer of the state grammar */
async function words() {
    const probe = 'stateDiagram-v2\n  a --> b\n';
    await mermaid.parse(probe);
    const found = (await mermaid.mermaidAPI.getDiagramFromText(probe)).parser;
    const lexer = (found.parser?.lexer ?? found.lexer);
    if (!lexer?.rules?.length) {
        throw new Error('the lexer of the state grammar is not where it was');
    }
    const all = new Set();
    for (const rule of lexer.rules) {
        for (const word of rule.source.match(/[A-Za-z_][A-Za-z_0-9]*/g) ?? []) {
            if (word.length > 1) {
                all.add(word);
            }
        }
    }
    return [...all].sort();
}

function files(directory, into) {
    for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
        const full = path.join(directory, entry.name);
        if (entry.isDirectory()) {
            files(full, into);
        } else if (entry.name.endsWith('.mmd')) {
            into.push(full);
        }
    }
    return into;
}

const argument = process.argv[2];
if (argument === '--words') {
    console.log((await words()).join('\n'));
    process.exit(0);
}
const version = createRequire(import.meta.url)('mermaid/package.json').version;
let failed = 0;
const all = files(argument, []).sort();
for (const file of all) {
    const wanted = JSON.parse(fs.readFileSync(file.replace(/\.mmd$/, '.json'), 'utf8'));
    try {
        const { states, choices, edges } = await diagram(fs.readFileSync(file, 'utf8'));
        if (states.size !== wanted.states || choices.size !== wanted.choices || edges !== wanted.edges) {
            failed += 1;
            console.log(`DIFFERENT ${file}: ${states.size} states for ${wanted.states}, ` +
                `${choices.size} drawn as choices for ${wanted.choices}, ` +
                `${edges} edges for ${wanted.edges}`);
        }
    } catch (error) {
        failed += 1;
        console.log(`REFUSED ${file}: ${String(error.message).split('\n').slice(0, 4).join(' | ')}`);
    }
}
console.log(`mermaid ${version}: ${all.length} diagrams, ${failed} failed`);
process.exit(failed || all.length === 0 ? 1 : 0);
