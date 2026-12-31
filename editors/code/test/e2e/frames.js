// What the view of the diagrams does with a new diagram, frame by frame: the
// commands of sprotty that the view runs, with a clock of the test.

const path = require("path");

const modules = path.join(__dirname, "../../node_modules");
require(path.join(modules, "reflect-metadata"));
const { Container } = require(path.join(modules, "inversify"));
const sprotty = (file) => require(path.join(modules, "sprotty/lib", file));

const { TYPES } = sprotty("base/types");
const { SModelFactory, SModelRegistry } = sprotty("base/model/smodel-factory");
const { SGraphImpl, SNodeImpl, SPortImpl, SLabelImpl, SEdgeImpl } = sprotty("graph/sgraph");
const { UpdateModelCommand } = sprotty("features/update/update-model");

/** The classes of `webview/src/di.config.ts`, by the first word of a type. */
const CLASSES = {
    graph: SGraphImpl, node: SNodeImpl, port: SPortImpl, label: SLabelImpl, edge: SEdgeImpl,
};

/**
 * Draw `before`, then do the `updateModel` action `update`, with the frames at
 * `times` (milliseconds). Whether the update ends; throws what a frame throws,
 * after which the view waits for the end of the update for good.
 */
exports.update = async function update(before, update, times) {
    const types = new Set();
    const collect = (element) => {
        types.add(element.type);
        (element.children || []).forEach(collect);
    };
    collect(before);
    collect(update.newRoot);
    const container = new Container();
    container.bind(TYPES.SModelRegistry).to(SModelRegistry).inSingletonScope();
    container.bind(TYPES.IModelFactory).to(SModelFactory).inSingletonScope();
    for (const type of types) {
        const constr = CLASSES[type.split(":")[0]];
        if (!constr) {
            throw new Error(`no class for ${type}`);
        }
        container.bind(TYPES.SModelElementRegistration).toConstantValue({ type, constr });
    }
    const modelFactory = container.get(TYPES.IModelFactory);
    let frames = [];
    const context = {
        root: modelFactory.createRoot(before),
        modelFactory,
        duration: 250,
        logger: { log() { } },
        modelChanged: { update() { } },
        syncer: { isAvailable: () => true, onNextFrame: (frame) => frames.push(frame) },
    };
    let ended = false;
    Promise.resolve(new UpdateModelCommand(update).execute(context)).then(() => { ended = true; });
    for (const time of times) {
        const now = frames;
        frames = [];
        now.forEach((frame) => frame(time));
    }
    await new Promise((resolve) => setImmediate(resolve));
    return ended;
};
