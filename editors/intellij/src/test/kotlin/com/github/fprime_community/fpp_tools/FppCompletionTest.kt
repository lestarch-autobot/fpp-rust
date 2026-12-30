package com.github.fprime_community.fpp_tools

import com.github.fprime_community.fpp_tools.settings.FppSettings
import com.intellij.codeInsight.lookup.Lookup
import com.intellij.openapi.application.ApplicationManager
import com.intellij.openapi.command.WriteCommandAction
import com.intellij.openapi.vfs.LocalFileSystem
import com.intellij.openapi.vfs.VirtualFile
import com.intellij.testFramework.PlatformTestUtil
import com.intellij.testFramework.fixtures.BasePlatformTestCase
import java.nio.file.Files
import java.nio.file.Path

/**
 * An accepted completion writes the name (seventeenth review, finding 3):
 * what an editor puts for a candidate depends on what a word is to it, unless
 * the server says what is replaced (`textEdit`). Each case types part of a
 * use in a model that the reference accepts
 * (`fpp_lsp_server/tests/models/completion-insert`), accepts a candidate of
 * the completion of the IDE, and the text is the model.
 */
class FppCompletionTest : BasePlatformTestCase() {
    private val repository: Path = Path.of("").toAbsolutePath().parent.parent
    private val names = listOf("b.fpp", "a.fpp", "fw.fpp", ".fpp-lsp")
    private lateinit var directory: Path
    private var root: VirtualFile? = null

    override fun runInDispatchThread() = false

    private fun server(): Path =
        listOfNotNull(
            System.getenv("FPP_LSP_SERVER")?.let { Path.of(it) },
            repository.resolve("target/release/fpp_lsp_server"),
            repository.resolve("target/debug/fpp_lsp_server"),
        ).firstOrNull { Files.isExecutable(it) }
            ?: error("no fpp_lsp_server: build it or set FPP_LSP_SERVER")

    override fun setUp() {
        super.setUp()
        FppSettings.getInstance(project).lspPath = server().toString()
        directory = Files.createTempDirectory("fpp-intellij-")
        val model = repository.resolve("fpp_lsp_server/tests/models/completion-insert")
        for (name in names.dropLast(1)) {
            Files.copy(model.resolve(name), directory.resolve(name))
        }
        Files.writeString(directory.resolve(".fpp-lsp"), "scanWorkspace: true\n")
    }

    override fun tearDown() {
        try {
            com.intellij.platform.lsp.api.LspServerManager.getInstance(project)
                .stopServers(FppLspServerSupportProvider::class.java)
            root?.let { com.intellij.testFramework.PsiTestUtil.removeContentEntry(module, it) }
            FppSettings.getInstance(project).lspPath = ""
            names.forEach { Files.deleteIfExists(directory.resolve(it)) }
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

    fun testAnAcceptedCompletionWritesTheName() {
        val file = LocalFileSystem.getInstance().refreshAndFindFileByNioFile(directory.resolve("b.fpp"))!!
        project.basePath?.let { Files.createDirectories(Path.of(it)) }
        root = file.parent
        com.intellij.testFramework.PsiTestUtil.addContentRoot(module, file.parent)
        ApplicationManager.getApplication().invokeAndWait { myFixture.openFileInEditor(file) }
        com.intellij.platform.lsp.api.LspServerManager.getInstance(project)
            .startServersIfNeeded(FppLspServerSupportProvider::class.java)
        eventually("the running server") { project.fppLspClients().firstOrNull() }
        val whole = Files.readString(directory.resolve("b.fpp"))
        // The use, what of it is typed, the candidate
        val cases = listOf(
            Triple("constant x = \$module.\$constant", "constant x = \$module.\$c", "constant"),
            Triple("constant x = \$module.\$constant", "constant x = \$module.c", "constant"),
            Triple("constant x = \$module", "constant x = \$m", "module"),
            Triple("constant z = \$module.plain", "constant z = \$module.p", "plain"),
        )
        for ((use, typed, label) in cases) {
            val at = whole.indexOf(use)
            assertTrue(use, at >= 0)
            val text = whole.substring(0, at) + typed + whole.substring(at + use.length)
            // (asked again until the server has read the project)
            eventually("`$label` for `$typed`") {
                var accepted = false
                ApplicationManager.getApplication().invokeAndWait {
                    WriteCommandAction.runWriteCommandAction(project) {
                        myFixture.editor.document.setText(text)
                    }
                    myFixture.editor.caretModel.moveToOffset(at + typed.length)
                    val offered = myFixture.completeBasic()
                    // A candidate of the server, not a word of the text: while
                    // the server has not answered, the editor offers the words
                    // of the document by itself (`constant`, a string), and one
                    // of them accepted writes the keyword and not the name
                    // (1 of 4 runs under load, and once in CI)
                    val candidate = offered?.firstOrNull {
                        it.`object` !is String &&
                            (it.lookupString == label || it.lookupString == "\$$label" ||
                                it.allLookupStrings.contains(label))
                    }
                    if (offered == null && myFixture.editor.document.text != text) {
                        // The only candidate was written at once
                        accepted = true
                    } else if (candidate != null) {
                        myFixture.lookup.currentItem = candidate
                        myFixture.finishLookup(Lookup.NORMAL_SELECT_CHAR)
                        accepted = true
                    } else {
                        com.intellij.codeInsight.lookup.LookupManager.hideActiveLookup(project)
                    }
                }
                if (accepted) true else null
            }
            assertEquals("`$typed`, `$label` accepted", whole, myFixture.editor.document.text)
        }
    }
}
