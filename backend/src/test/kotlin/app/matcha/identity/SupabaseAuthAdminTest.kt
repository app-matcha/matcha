package app.matcha.identity

import app.matcha.identity.infrastructure.SupabaseAuthAdmin
import app.matcha.platform.security.SupabaseProperties
import com.sun.net.httpserver.HttpServer
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.springframework.web.client.RestClient
import java.net.InetSocketAddress
import java.util.UUID
import java.util.concurrent.CopyOnWriteArrayList

class SupabaseAuthAdminTest {
    private val requests = CopyOnWriteArrayList<String>()
    private val server =
        HttpServer.create(InetSocketAddress("127.0.0.1", 0), 0).apply {
            createContext("/auth/v1/admin/users/") { exchange ->
                requests += "${exchange.requestMethod} ${exchange.requestURI.path} ${exchange.requestHeaders.getFirst("apikey")}"
                exchange.sendResponseHeaders(if (exchange.requestURI.path.endsWith("missing")) 404 else 200, -1)
                exchange.close()
            }
            start()
        }
    private val url = "http://127.0.0.1:${server.address.port}"

    @AfterEach
    fun stop() = server.stop(0)

    @Test
    fun `deletes the auth user with the service key`() {
        val id = UUID.randomUUID()
        SupabaseAuthAdmin(SupabaseProperties(url, "sb_secret_test"), RestClient.builder()).deleteAuthUser(id)
        assertThat(requests).containsExactly("DELETE /auth/v1/admin/users/$id sb_secret_test")
    }

    @Test
    fun `does nothing without a service key`() {
        SupabaseAuthAdmin(SupabaseProperties(url), RestClient.builder()).deleteAuthUser(UUID.randomUUID())
        assertThat(requests).isEmpty()
    }
}
