package com.github.fprime_community.fpp_tools

import com.github.fprime_community.fpp_tools.settings.FppSettings
import com.intellij.codeInsight.CodeInsightSettings
import com.intellij.ide.plugins.PluginManagerCore
import com.intellij.lang.annotation.HighlightSeverity
import com.intellij.openapi.application.ApplicationManager
import com.intellij.openapi.extensions.PluginId
import com.intellij.openapi.vfs.LocalFileSystem
import com.intellij.openapi.vfs.VirtualFile
import com.intellij.platform.lsp.api.LspServerManager
import com.intellij.testFramework.PlatformTestUtil
import com.intellij.testFramework.PsiTestUtil
import com.intellij.testFramework.fixtures.BasePlatformTestCase
import java.nio.file.Files
import java.nio.file.Path

/**
 * The plugin in the IDE as a user has it: CLion with its own C/C++ engine
 * (`org.jetbrains.plugins.clion.radler`) loaded. The other tests run without
 * that engine (build.gradle.kts, prepareTestSandbox); this one is run by
 * `./gradlew test -PclionEngine=true` only, whose sandbox keeps it (sixteenth
 * review, finding 7).
 *
 * One test: the engine and this plugin are loaded, the real `fpp_lsp_server`
 * starts, and its diagnostic of a model with one error is shown in the editor.
 */
class FppClionEngineSmokeTest : BasePlatformTestCase() {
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
        directory = Files.createTempDirectory("fpp-intellij-engine-")
        Files.writeString(directory.resolve(".fpp-lsp"), "scanWorkspace: true\n")
        Files.writeString(directory.resolve("a.fpp"), "constant a = b\n")
    }

    override fun tearDown() {
        try {
            CodeInsightSettings.getInstance().AUTO_POPUP_JAVADOC_INFO = false
            LspServerManager.getInstance(project).stopServers(FppLspServerSupportProvider::class.java)
            root?.let { PsiTestUtil.removeContentEntry(module, it) }
            FppSettings.getInstance(project).lspPath = ""
            Files.deleteIfExists(directory.resolve("a.fpp"))
            Files.deleteIfExists(directory.resolve(".fpp-lsp"))
            Files.deleteIfExists(directory)
        } finally {
            super.tearDown()
        }
    }

    private fun <T> eventually(what: String, probe: () -> T?): T {
        val deadline = System.nanoTime() + 120_000_000_000
        while (System.nanoTime() < deadline) {
            probe()?.let { return it }
            ApplicationManager.getApplication().invokeAndWait {
                PlatformTestUtil.dispatchAllEventsInIdeEventQueue()
            }
            Thread.sleep(100)
        }
        error("timed out waiting for $what")
    }

    fun testThePluginWorksBesideTheEngineOfCLion() {
        val engine = PluginId.getId("org.jetbrains.plugins.clion.radler")
        assertTrue("$engine is not loaded: run this test with -PclionEngine=true", PluginManagerCore.isLoaded(engine))
        val plugin = PluginId.getId("com.github.fprime_community.fpp_tools")
        assertTrue("$plugin is not loaded", PluginManagerCore.isLoaded(plugin))

        val file = LocalFileSystem.getInstance().refreshAndFindFileByNioFile(directory.resolve("a.fpp"))!!
        project.basePath?.let { Files.createDirectories(Path.of(it)) }
        root = file.parent
        PsiTestUtil.addContentRoot(module, file.parent)
        ApplicationManager.getApplication().invokeAndWait { myFixture.openFileInEditor(file) }
        LspServerManager.getInstance(project).startServersIfNeeded(FppLspServerSupportProvider::class.java)
        eventually("the running server") { project.fppLspClients().firstOrNull() }

        // The editor holds the diagnostic of the server, at the use of `b`
        // (the highlighting pass lists it twice for the one range)
        val places = eventually("the diagnostic of the server in the editor") {
            myFixture.doHighlighting(HighlightSeverity.ERROR)
                .filter { it.description?.contains("symbol b is not defined") == true }
                .map { it.startOffset to it.endOffset }
                .takeIf { it.isNotEmpty() }
        }
        assertEquals(places.toString(), setOf(13 to 14), places.toSet())
    }
}
