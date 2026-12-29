package com.github.fprime_community.fpp_tools

import com.github.fprime_community.fpp_tools.util.LspCli
import com.intellij.notification.NotificationType
import com.intellij.openapi.components.Service
import com.intellij.openapi.components.service
import com.intellij.openapi.project.Project
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import java.util.concurrent.ConcurrentHashMap

@Service(Service.Level.PROJECT)
class FppCliService(
    private val project: Project,
    val coroutineScope: CoroutineScope
) {
    private val checked = ConcurrentHashMap.newKeySet<String>()

    /**
     * Warns, once for each server, if it is not the fpp-rust build: the server
     * of fpp-tools (`pip install fprime-fpp-lsp`) has the same name.
     */
    fun warnIfOtherServer(cli: LspCli) {
        if (!checked.add(cli.executable)) return
        coroutineScope.launch(Dispatchers.IO) {
            // A server that cannot be run is reported by its start
            val version = cli.queryVersionLine().getOrNull() ?: return@launch
            if ("(fpp-rust)" !in version) {
                FppNotifications.pluginNotifications().showProjectNotification(
                    FppBundle.message("fpp.lsp.other.server.title"),
                    FppBundle.message("fpp.lsp.other.server.content", cli.executable, version),
                    NotificationType.WARNING,
                    project,
                )
            }
        }
    }

    companion object {
        @JvmStatic
        fun getInstance(project: Project): FppCliService = project.service()
    }
}
