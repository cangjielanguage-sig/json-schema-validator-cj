package issue_48_tls_exception_sslv3_alert_handshake_failure

import std.io.{StringReader}
import stdx.net.tls.{TlsClientConfig, CertificateVerifyMode, TlsVersion}
import stdx.net.http.{Client, ClientBuilder, HttpRequestBuilder, HttpResponse}

/*
 * TLSv1.2, Cipher is ECDHE-RSA-CHACHA20-POLY1305
 * TLSv1.3, Cipher is TLS_AES_128_GCM_SHA256
 */
const githubUserContentUrl = "https://raw.githubusercontent.com/networknt/json-schema-validator/refs/heads/master/src/test/suite/tests/draft7/additionalItems.json"

/*
 * TLSv1.3, Cipher is TLS_AES_128_GCM_SHA256
 */
const geoJsonOrgUrl = "https://geojson.org/schema/Feature.json"

/*
 * TLSv1.2, Cipher is ECDHE-ECDSA-CHACHA20-POLY1305
 * TLSv1.3, Cipher is TLS_AES_256_GCM_SHA384
 */
const jsonSchemaOrgUrl = "https://json-schema.org/draft/2020-12/schema"

main(): Unit {
    httpGet(githubUserContentUrl, getTlsClientConfig())
    httpGet(geoJsonOrgUrl, getTlsClientConfig())
    httpGet(jsonSchemaOrgUrl, getTlsClientConfig())
}

func httpGet(url: String, tlsClientConfig: ?TlsClientConfig): Unit {
    println("==================== ${url} ====================")
    println("")
    let client = if (!tlsClientConfig.isNone()) {
        ClientBuilder().tlsConfig(tlsClientConfig.getOrThrow()).build()
    } else {
        ClientBuilder().build()
    }

    try {
        println("GET ${url}")
        let request = HttpRequestBuilder().method("GET").url(url).header("Accept", "application/json").build()
        let response = client.send(request)
        println("[OK] HTTP Status: ${response.status}, Body Size: ${response.bodySize}")
        let responseAsText = getHttpResponseBodyAsText(response)
        println("${responseAsText}")
    } catch (e: Exception) {
        println("[FAIL] ${e}") // [FAIL] TlsException: TLS handshake failed (client): sslv3 alert handshake failure (1040), TLS alert handshake failure(F)
    } finally {
        client.close()
    }
}

func getHttpResponseBodyAsText(response: HttpResponse): String {
    let reader = StringReader(response.body)
    return reader.readToEnd()
}

func getTlsClientConfig(): TlsClientConfig {
    var tlsClientConfig = TlsClientConfig()
    tlsClientConfig.verifyMode = TrustAll // Default or TrustAll
    tlsClientConfig.minVersion = TlsVersion.V1_2
    tlsClientConfig.maxVersion = TlsVersion.V1_3
    tlsClientConfig.alpnProtocolsList = ["http/1.1"] // "h2"
    tlsClientConfig.cipherSuitesV1_2 = [
        "ECDHE-ECDSA-AES256-GCM-SHA384",
        "ECDHE-RSA-AES256-GCM-SHA384",
        "DHE-RSA-AES256-GCM-SHA384",
        "ECDHE-ECDSA-CHACHA20-POLY1305",
        "ECDHE-RSA-CHACHA20-POLY1305",
        "DHE-RSA-CHACHA20-POLY1305",
        "ECDHE-ECDSA-AES128-GCM-SHA256",
        "ECDHE-RSA-AES128-GCM-SHA256",
        "DHE-RSA-AES128-GCM-SHA256",
        "ECDHE-ECDSA-AES256-SHA384",
        "ECDHE-RSA-AES256-SHA384",
        "DHE-RSA-AES256-SHA256",
        "ECDHE-ECDSA-AES128-SHA256",
        "ECDHE-RSA-AES128-SHA256",
        "DHE-RSA-AES128-SHA256",
        "ECDHE-ECDSA-AES256-SHA",
        "ECDHE-RSA-AES256-SHA",
        "DHE-RSA-AES256-SHA",
        "ECDHE-ECDSA-AES128-SHA",
        "ECDHE-RSA-AES128-SHA",
        "DHE-RSA-AES128-SHA",
        "AES256-GCM-SHA384",
        "AES128-GCM-SHA256",
        "AES256-SHA256",
        "AES128-SHA256",
        "AES256-SHA",
        "AES128-SHA"
    ]
    tlsClientConfig.cipherSuitesV1_3 = [
        "TLS_AES_256_GCM_SHA384",
        "TLS_CHACHA20_POLY1305_SHA256",
        "TLS_AES_128_GCM_SHA256"
    ]
    return tlsClientConfig
}
