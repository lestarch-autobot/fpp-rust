package com.github.fprime_community.fpp_tools

import com.intellij.codeInsight.CodeInsightSettings
import com.intellij.ide.plugins.PluginManagerCore
import com.intellij.openapi.extensions.PluginId
import com.intellij.testFramework.fixtures.BasePlatformTestCase

/**
 * The IDE of the tests: CLion's C/C++ engine is not loaded, this plugin is.
 *
 * The engine's front end handles messages of its back end on the event queue
 * after the light project of a test is disposed and logs an error, which
 * failed whichever test was in tearDown (build.gradle.kts, prepareTestSandbox).
 */
class FppTestIdeTest : BasePlatformTestCase() {
    override fun tearDown() {
        try {
            CodeInsightSettings.getInstance().AUTO_POPUP_JAVADOC_INFO = false
        } finally {
            super.tearDown()
        }
    }

    fun testTheEngineOfCLionIsNotLoaded() {
        val engine = PluginId.getId("org.jetbrains.plugins.clion.radler")
        assertFalse("$engine is loaded in the IDE of the tests", PluginManagerCore.isLoaded(engine))
    }

    fun testThisPluginIsLoaded() {
        val plugin = PluginId.getId("com.github.fprime_community.fpp_tools")
        assertTrue("$plugin is not loaded", PluginManagerCore.isLoaded(plugin))
    }
}
