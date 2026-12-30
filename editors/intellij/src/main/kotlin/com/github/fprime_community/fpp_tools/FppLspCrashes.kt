package com.github.fprime_community.fpp_tools

import com.intellij.openapi.application.ApplicationManager
import com.intellij.openapi.components.Service
import com.intellij.openapi.components.service
import com.intellij.openapi.project.Project
import com.intellij.platform.lsp.api.LspClientManager
import com.intellij.platform.lsp.api.LspServerListener
import com.intellij.ui.EditorNotifications
import org.eclipse.lsp4j.InitializeResult

/**
 * How often a server that ended unexpectedly is started again: [most] times
 * within [within] milliseconds, as the VS Code client does.
 */
internal class RestartBound(private val most: Int = 4, private val within: Long = 3 * 60 * 1000) {
    private val restarts = ArrayDeque<Long>()

    /** Counts a restart at the time [now], unless there were too many. */
    fun take(now: Long): Boolean {
        while (restarts.isNotEmpty() && now - restarts.first() > within) restarts.removeFirst()
        if (restarts.size >= most) return false
        restarts.addLast(now)
        return true
    }

    fun clear() = restarts.clear()
}

/**
 * Starts the server again after it ended unexpectedly, which the platform does
 * not. After too many times it stays stopped, and [FppEditorNotificationProvider]
 * offers to restart it.
 */
@Service(Service.Level.PROJECT)
internal class FppLspCrashes(private val project: Project) : LspServerListener {
    private val bound = RestartBound()

    /** Whether the server is left stopped until the user restarts it. */
    @Volatile
    var gaveUp = false
        private set

    override fun serverInitialized(params: InitializeResult) = giveUp(false)

    override fun serverStopped(shutdownNormally: Boolean) {
        if (shutdownNormally) return
        val again = synchronized(bound) { bound.take(System.currentTimeMillis()) }
        if (again) start() else giveUp(true)
    }

    fun restart() {
        synchronized(bound) { bound.clear() }
        giveUp(false)
        start()
    }

    private fun giveUp(value: Boolean) {
        if (gaveUp == value) return
        gaveUp = value
        EditorNotifications.getInstance(project).updateAllNotifications()
    }

    private fun start() = ApplicationManager.getApplication().invokeLater({
        LspClientManager.getInstance(project)
            .stopAndRestartClientsIfNeeded(FppLspServerSupportProvider::class.java)
    }, project.disposed)

    companion object {
        fun getInstance(project: Project): FppLspCrashes = project.service()
    }
}
