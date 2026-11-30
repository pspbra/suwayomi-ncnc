package suwayomi.tachidesk.server.util

import suwayomi.tachidesk.graphql.types.WebUIFlavor
import suwayomi.tachidesk.test.ApplicationTest
import kotlin.test.Test
import kotlin.test.assertEquals

class WebInterfaceManagerUpdateTest : ApplicationTest() {
    @Test
    fun `resolveServerVersionNumber prefers revision over version`() {
        assertEquals(6, WebInterfaceManager.resolveServerVersionNumber("r6", "v2.7.0"))
        assertEquals(12, WebInterfaceManager.resolveServerVersionNumber("r12", "v2.7"))
        assertEquals(7, WebInterfaceManager.resolveServerVersionNumber("r0", "v2.7"))
    }

    @Test
    fun `extractPreviewVersionFromReleaseJson filters monorepo releases for WebUI zip`() {
        val releasesJson =
            """
            [
                {
                    "tag_name": "v2.7",
                    "draft": false,
                    "assets": [
                        { "name": "Suwayomi-Server-v2.7.jar" }
                    ]
                },
                {
                    "tag_name": "android-v0.20.10",
                    "draft": false,
                    "assets": [
                        { "name": "ncnc-manga-0.20.10-arm64-v8a.apk" }
                    ]
                },
                {
                    "tag_name": "r3",
                    "draft": true,
                    "assets": [
                        { "name": "Suwayomi-WebUI-r3.zip" }
                    ]
                },
                {
                    "tag_name": "r2",
                    "draft": false,
                    "assets": [
                        { "name": "Suwayomi-WebUI-r2.zip" },
                        { "name": "md5sum" }
                    ]
                }
            ]
            """.trimIndent()

        assertEquals(
            "r2",
            WebInterfaceManager.extractPreviewVersionFromReleaseJson(WebUIFlavor.WEBUI, releasesJson),
        )
    }

    @Test
    fun `extractPreviewVersionFromReleaseJson supports single release object`() {
        val releaseJson =
            """
            {
                "tag_name": "r42",
                "assets": [
                    { "name": "Suwayomi-VUI-Web-r42.zip" }
                ]
            }
            """.trimIndent()

        assertEquals(
            "r42",
            WebInterfaceManager.extractPreviewVersionFromReleaseJson(WebUIFlavor.VUI, releaseJson),
        )
    }
}
