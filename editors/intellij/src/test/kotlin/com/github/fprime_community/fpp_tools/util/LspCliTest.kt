package com.github.fprime_community.fpp_tools.util

import com.github.fprime_community.fpp_tools.LspConfiguration
import com.github.fprime_community.fpp_tools.FppCliService
import com.intellij.codeInsight.CodeInsightSettings
import com.intellij.notification.Notification
import com.intellij.notification.Notifications
import com.intellij.testFramework.fixtures.BasePlatformTestCase
import java.nio.file.Files
import java.nio.file.Path
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit

/**
 * Verifies that [LspCli] builds the language-server command line the way the
 * `fpp_lsp_server` executable expects: launched over stdio with a backtrace-
 * enabled environment.
 */
class LspCliTest : BasePlatformTestCase() {
    override fun tearDown() {
        // Platform 2026.2 flips AUTO_POPUP_JAVADOC_INFO on during fixture startup,
        // which trips BasePlatformTestCase's "settings not damaged" teardown check.
        try {
            CodeInsightSettings.getInstance().AUTO_POPUP_JAVADOC_INFO = false
        } finally {
            super.tearDown()
        }
    }

    private fun cli(exe: String): com.intellij.execution.configurations.GeneralCommandLine {
        val config = LspConfiguration.ForSettings(project, Path.of(exe), isReady = true)
        return LspCli(project, config).createLspCli()
    }

    /** 5.F8: the server that the README had users install is another one */
    fun testAServerThatIsNotOfFppRustIsReportedOnce() {
        val seen = LinkedBlockingQueue<Notification>()
        project.messageBus.connect(testRootDisposable).subscribe(Notifications.TOPIC, object : Notifications {
            override fun notify(notification: Notification) {
                seen.add(notification)
            }
        })
        project.basePath?.let { Files.createDirectories(Path.of(it)) }
        val directory = Files.createTempDirectory("fpp-intellij-version-")
        fun server(name: String, version: String): LspCli {
            val file = directory.resolve(name)
            Files.writeString(file, "#!/bin/sh\necho '$version'\n")
            file.toFile().setExecutable(true)
            return LspCli(project, LspConfiguration.ForSettings(project, file, isReady = true))
        }
        try {
            val service = FppCliService.getInstance(project)
            service.warnIfOtherServer(server("ours", "fpp_lsp_server 0.0.0 (fpp-rust)"))
            val other = server("other", "fpp_lsp_server 4.0.2")
            repeat(2) { service.warnIfOtherServer(other) }
            // Sent after all of these: what is seen before it is all there is
            service.warnIfOtherServer(server("last", "fpp_lsp_server 4.0.3"))
            val texts = List(2) { seen.poll(60, TimeUnit.SECONDS)?.content }
            assertSameElements(
                texts,
                "$directory/other is not the fpp-rust build (its version: fpp_lsp_server 4.0.2).",
                "$directory/last is not the fpp-rust build (its version: fpp_lsp_server 4.0.3).",
            )
            assertNull(seen.poll())
        } finally {
            directory.toFile().deleteRecursively()
        }
    }

    fun testUsesConfiguredExecutablePath() {
        val commandLine = cli("/venv/bin/fpp_lsp_server")
        assertEquals("/venv/bin/fpp_lsp_server", commandLine.exePath)
    }

    fun testLaunchesOverStdio() {
        val commandLine = cli("/venv/bin/fpp_lsp_server")
        assertContainsElements(commandLine.parametersList.parameters, "--stdio")
    }

    fun testEnablesRustBacktrace() {
        val commandLine = cli("/venv/bin/fpp_lsp_server")
        assertEquals("1", commandLine.environment["RUST_BACKTRACE"])
    }
}
