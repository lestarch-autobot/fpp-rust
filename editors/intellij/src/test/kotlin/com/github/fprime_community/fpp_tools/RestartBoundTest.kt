package com.github.fprime_community.fpp_tools

import junit.framework.TestCase

class RestartBoundTest : TestCase() {
    fun testOnlySoManyRestartsInTheTime() {
        val bound = RestartBound(most = 2, within = 100)
        assertEquals(listOf(true, true, false, false), listOf(0L, 50L, 60L, 100L).map(bound::take))
        // The restart at 0 is too long ago to count; the one at 50 is not
        assertEquals(listOf(true, false), listOf(101L, 102L).map(bound::take))
        bound.clear()
        assertTrue(bound.take(103))
    }
}
