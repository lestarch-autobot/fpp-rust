package com.github.fprime_community.fpp_tools

import com.github.fprime_community.fpp_tools.diagram.DiagramElement
import com.github.fprime_community.fpp_tools.diagram.DiagramKind
import com.github.fprime_community.fpp_tools.diagram.DiagramParams
import com.github.fprime_community.fpp_tools.diagram.FppDiagramService
import com.github.fprime_community.fpp_tools.settings.FppSettings
import com.intellij.codeInsight.CodeInsightSettings
import com.intellij.lang.annotation.HighlightSeverity
import com.intellij.openapi.actionSystem.ActionManager
import com.intellij.openapi.actionSystem.ActionUiKind
import com.intellij.openapi.actionSystem.AnActionEvent
import com.intellij.openapi.actionSystem.CommonDataKeys
import com.intellij.openapi.actionSystem.impl.SimpleDataContext
import com.intellij.openapi.application.ApplicationManager
import com.intellij.openapi.fileEditor.FileEditorManager
import com.intellij.openapi.vfs.LocalFileSystem
import com.intellij.openapi.vfs.VirtualFile
import com.intellij.platform.lsp.api.LspClient
import com.intellij.testFramework.PlatformTestUtil
import com.intellij.testFramework.fixtures.BasePlatformTestCase
import com.intellij.ui.EditorNotificationPanel
import kotlinx.coroutines.runBlocking
import java.nio.file.Files
import java.nio.file.Path
import java.util.concurrent.atomic.AtomicReference

/**
 * Every action the plugin registers, run against the real `fpp_lsp_server`:
 * the path in `FPP_LSP_SERVER`, else `target/release` or `target/debug` of the
 * repository. A missing server fails the test.
 *
 * The actions (plugin.xml and the widget of the server):
 *  - `Fpp.OpenDiagram`: asks the server for the elements of the file
 *  - "Reload Workspace" of the widget: `fpp/reloadWorkspace`
 *  - `Fpp.StateMachine.Fit`, `.Export`, `.ToggleActionMode`: act on the panel
 *    of the tool window, which needs JCEF; headless they must be disabled
 */
class FppServerCommandsTest : BasePlatformTestCase() {
    private val model = "state machine S {\n  initial enter A\n  state A\n}\n"
    private lateinit var directory: Path
    private var root: VirtualFile? = null

    override fun runInDispatchThread() = false

    private fun server(): Path {
        val repository = Path.of("").toAbsolutePath().parent.parent
        return listOfNotNull(
            System.getenv("FPP_LSP_SERVER")?.let { Path.of(it) },
            repository.resolve("target/release/fpp_lsp_server"),
            repository.resolve("target/debug/fpp_lsp_server"),
        ).firstOrNull { Files.isExecutable(it) }
            ?: error("no fpp_lsp_server: build it or set FPP_LSP_SERVER")
    }

    override fun setUp() {
        super.setUp()
        FppSettings.getInstance(project).lspPath = server().toString()
        directory = Files.createTempDirectory("fpp-intellij-")
        Files.writeString(directory.resolve("a.fpp"), model)
    }

    override fun tearDown() {
        try {
            CodeInsightSettings.getInstance().AUTO_POPUP_JAVADOC_INFO = false
            // The project is shared by the tests: neither the server nor the
            // directory of this one may be left for the next
            com.intellij.platform.lsp.api.LspServerManager.getInstance(project)
                .stopServers(FppLspServerSupportProvider::class.java)
            root?.let { com.intellij.testFramework.PsiTestUtil.removeContentEntry(module, it) }
            FppSettings.getInstance(project).lspPath = ""
            Files.deleteIfExists(directory.resolve("a.fpp"))
            Files.deleteIfExists(directory.resolve("part.fppi"))
            Files.deleteIfExists(directory.resolve(".fpp-lsp"))
            Files.deleteIfExists(directory)
        } finally {
            super.tearDown()
        }
    }

    private fun <T> eventually(what: String, probe: () -> T?): T {
        val deadline = System.nanoTime() + 60_000_000_000
        while (System.nanoTime() < deadline) {
            probe()?.let { return it }
            ApplicationManager.getApplication().invokeAndWait {
                PlatformTestUtil.dispatchAllEventsInIdeEventQueue()
            }
            Thread.sleep(100)
        }
        error("timed out waiting for $what")
    }

    private fun open(name: String = "a.fpp"): Pair<VirtualFile, LspClient> {
        val file = LocalFileSystem.getInstance().refreshAndFindFileByNioFile(directory.resolve(name))!!
        // The server is started for the content roots on disk: a light
        // project has none of its own
        // The server runs in the directory of the project, which the light
        // project shares between tests and the first of them removes
        project.basePath?.let { Files.createDirectories(Path.of(it)) }
        root = file.parent
        com.intellij.testFramework.PsiTestUtil.addContentRoot(module, file.parent)
        ApplicationManager.getApplication().invokeAndWait { myFixture.openFileInEditor(file) }
        // The test editor manager does not tell the providers of an opened file
        com.intellij.platform.lsp.api.LspServerManager.getInstance(project)
            .startServersIfNeeded(FppLspServerSupportProvider::class.java)
        val client = try {
            eventually("the running server") { project.fppLspClients().firstOrNull() }
        } catch (e: IllegalStateException) {
            error("${e.message}: ${project.fppLspClients(onlyIfRunning = false).map { it.state }}")
        }
        return file to client
    }

    /** The Mermaid text of `S`, or null when the server has no project */
    private fun diagram(client: LspClient): String? = runBlocking {
        runCatching {
            client.sendRequest { (it as FppLsp4jServer).diagram(DiagramParams(DiagramKind.STATE_MACHINE, "S")) }
        }.getOrNull()?.takeIf { it.isJsonPrimitive }?.asString
    }

    private fun event(id: String, file: VirtualFile): Pair<com.intellij.openapi.actionSystem.AnAction, AnActionEvent> {
        val action = ActionManager.getInstance().getAction(id) ?: error("no action $id")
        val context = SimpleDataContext.builder()
            .add(CommonDataKeys.PROJECT, project)
            .add(CommonDataKeys.VIRTUAL_FILE, file)
            .build()
        return action to AnActionEvent.createEvent(action, context, null, "test", ActionUiKind.NONE, null)
    }

    fun testTheRegisteredActionsAreTheOnesTested() {
        val ids = ActionManager.getInstance().getActionIdList("Fpp.").sorted()
        assertEquals(
            listOf(
                "Fpp.OpenDiagram",
                "Fpp.StateMachine.Export",
                "Fpp.StateMachine.Fit",
                "Fpp.StateMachine.ToggleActionMode",
                "Fpp.StateMachine.Toolbar",
            ),
            ids,
        )
    }

    /** 5.F9: a server that died stayed dead, and its diagnostics with it */
    fun testAServerThatDiesIsStartedAgainAFewTimes() {
        fun processes() = ProcessHandle.current().children()
            .filter { it.info().command().orElse("") == server().toRealPath().toString() }.toList()
        fun banner(file: VirtualFile): EditorNotificationPanel? {
            var panel: EditorNotificationPanel? = null
            ApplicationManager.getApplication().invokeAndWait {
                val editor = FileEditorManager.getInstance(project).getSelectedEditor(file)!!
                panel = FppEditorNotificationProvider().collectNotificationData(project, file)
                    ?.apply(editor) as EditorNotificationPanel?
            }
            return panel
        }

        val (file, _) = open()
        val crashes = FppLspCrashes.getInstance(project)
        val seen = mutableSetOf<Long>()
        fun kill() {
            val process = eventually("a new server process") {
                project.fppLspClients().firstOrNull()
                    ?.let { processes().singleOrNull { it.isAlive && it.pid() !in seen } }
            }
            assertFalse(crashes.gaveUp)
            assertNull(banner(file))
            seen.add(process.pid())
            process.destroyForcibly()
        }
        // Started again after each of four ends; the fifth is the last
        repeat(5) { kill() }
        eventually("the end of the restarts") { crashes.gaveUp.takeIf { it } }
        assertEquals(emptyList<LspClient>(), project.fppLspClients().toList())
        assertEquals(emptyList<ProcessHandle>(), processes().filter { it.isAlive })

        // The user restarts it, which is counted anew
        val panel = banner(file) ?: error("no banner")
        assertEquals(FppBundle.message("fpp.lsp.crashed"), panel.text)
        crashes.restart()
        repeat(2) { kill() }
        eventually("the running server") { project.fppLspClients().firstOrNull() }
        crashes.restart()
    }

    /**
     * An included file is the only file open, as when a component of F Prime
     * is read from its `.fppi`: the server starts for it, and the editor
     * shows what the server says of it (at the use of `Missing`).
     */
    fun testAnIncludedFileIsServed() {
        Files.writeString(directory.resolve(".fpp-lsp"), "scanWorkspace: true\n")
        Files.writeString(directory.resolve("a.fpp"), "module M {\n  include \"part.fppi\"\n}\n")
        Files.writeString(directory.resolve("part.fppi"), "constant part = Missing\n")
        open("part.fppi")
        val places = eventually("the diagnostic of the included file") {
            myFixture.doHighlighting(HighlightSeverity.ERROR)
                .filter { it.description?.contains("symbol Missing is not defined") == true }
                .map { it.startOffset to it.endOffset }
                .takeIf { it.isNotEmpty() }
        }
        assertEquals(setOf(16 to 23), places.toSet())
    }

    /** One server for all of them: the project of the tests is shared */
    fun testEveryActionAgainstTheServer() {
        val (file, client) = open()
        // No `.fpp-lsp`: no project, so the server knows no state machine `S`
        assertNull(diagram(client))
        Files.writeString(directory.resolve(".fpp-lsp"), "scanWorkspace: true\n")
        val item = object : FppLspProjectWidgetItem(client as com.intellij.platform.lsp.api.LspServer, file) {
            fun actions() = createWidgetInlineActions()
        }
        val reload = com.intellij.openapi.application.runReadAction<List<com.intellij.openapi.actionSystem.AnAction>> { item.actions() }.single { it.templateText == "Reload Workspace" }
        // An action runs in a scope that follows what it launches
        runBlocking {
            com.intellij.openapi.progress.withCurrentThreadCoroutineScope {
                val context = SimpleDataContext.builder().add(CommonDataKeys.PROJECT, project).build()
                reload.actionPerformed(AnActionEvent.createEvent(reload, context, null, "test", ActionUiKind.NONE, null))
            }.second.join()
        }
        val text = eventually("the state machine after the reload") { diagram(client) }
        assertTrue(text, text.contains("stateDiagram-v2"))

        // Fpp.OpenDiagram
        val (openDiagram, openEvent) = event("Fpp.OpenDiagram", file)
        openDiagram.update(openEvent)
        assertTrue(openEvent.presentation.isEnabledAndVisible)
        // What the action does first, with the result it hands to its chooser
        // (asked again until the server has read the project)
        val elements = eventually("the elements of the file") {
            val answer = AtomicReference<List<DiagramElement>>()
            ApplicationManager.getApplication().invokeAndWait {
                FppDiagramService.getInstance(project).requestElements(file.url) { answer.set(it) }
            }
            eventually("an answer") { answer.get() }.takeIf { it.isNotEmpty() }
        }
        assertEquals(listOf(DiagramKind.STATE_MACHINE to "S"), elements.map { it.kind to it.name })
        // The action itself: no error, and headless there is no tool window to show
        ApplicationManager.getApplication().invokeAndWait { openDiagram.actionPerformed(openEvent) }

        // The actions of the panel: there is none without JCEF
        for (id in listOf("Fpp.StateMachine.Fit", "Fpp.StateMachine.Export", "Fpp.StateMachine.ToggleActionMode")) {
            val (action, event) = event(id, file)
            ApplicationManager.getApplication().invokeAndWait {
                action.update(event)
                assertFalse(id, event.presentation.isEnabled)
                action.actionPerformed(event)
            }
        }
    }
}
