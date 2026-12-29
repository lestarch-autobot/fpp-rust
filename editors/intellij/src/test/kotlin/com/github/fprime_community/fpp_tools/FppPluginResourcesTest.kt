package com.github.fprime_community.fpp_tools

import junit.framework.TestCase
import javax.xml.parsers.DocumentBuilderFactory

/** What plugin.xml names is in the plugin (5.F7: the scheme "Dark" had no file). */
class FppPluginResourcesTest : TestCase() {
    private fun parse(path: String) = javaClass.classLoader.getResourceAsStream(path).let {
        assertNotNull("$path is named and not shipped", it)
        DocumentBuilderFactory.newInstance().newDocumentBuilder().parse(it)
    }

    fun testEveryColorSchemeIsShipped() {
        val named = parse("META-INF/plugin.xml").getElementsByTagName("additionalTextAttributes")
        val schemes = (0 until named.length).map { named.item(it).attributes }.associate {
            it.getNamedItem("scheme").nodeValue to parse(it.getNamedItem("file").nodeValue)
        }
        assertEquals(setOf("Default", "Darcula", "Dark"), schemes.keys)
        for ((scheme, file) in schemes) {
            assertTrue(scheme, file.getElementsByTagName("option").length > 0)
        }
    }
}
