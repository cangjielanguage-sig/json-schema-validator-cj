package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.forEach

@Test
public class PatternFormatUriTemplateTest {
    private static const URI_TEMPLATE_FORMAT_NAME = "uri-template"

    /**
     * Find the URI template format in Formats.DEFAULT by name
     */
    private func findUriTemplateFormat(): ?PatternFormat {
        for (format in Formats.DEFAULT) {
            if (format.getName() == URI_TEMPLATE_FORMAT_NAME) {
                // Cast to PatternFormat since we know it's a pattern format
                return format as PatternFormat
            }
        }
        return Option<PatternFormat>.None
    }

    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func testValidUriTemplatesBasics(): Unit {
        let uriTemplateFormat = findUriTemplateFormat()
        if (let Some(format) <- uriTemplateFormat) {
            let executionContext = ExecutionContext()
            for (u in [
                    "https://example.com/api",
                    "https://example.com/api/users",
                    "https://example.com/api/users/123",
                    "https://example.com/api/users?page=1",
                    "https://example.com/api/users?page=1&limit=10",
                    "https://example.com/api/users/{id}",
                    "https://example.com/api/users/{user_id}",
                    "https://example.com/api/users/{user_id}/posts/{post_id}"
                ]) {
                @Assert(format.matches(executionContext, u), true)
            }
        }
    }

    @TestCase
    public func testValidUriTemplatesOperators(): Unit {
        let uriTemplateFormat = findUriTemplateFormat()
        if (let Some(format) <- uriTemplateFormat) {
            let executionContext = ExecutionContext()
            for (u in [
                    "https://example.com/api/users{?page,limit}",
                    "https://example.com/api/users{?page,limit,sort}",
                    "https://example.com/api/users/{id}{?fields}",
                    "https://example.com/api{/path*}",
                    "https://example.com/api{/path1,path2}",
                    "https://example.com/api{/path1,path2,path3}",
                    "https://example.com/api{?query*}",
                    "https://example.com/api{?q,page,limit}",
                    "https://example.com/api{#fragment}",
                    "https://example.com/api{#section1,section2}",
                    "https://example.com/api{+path}",
                    "https://example.com/api{+path,query}",
                    "https://example.com/api{.format}",
                    "https://example.com/api{.ext1,ext2}",
                    "https://example.com/api{;param}",
                    "https://example.com/api{,param}",
                    "https://example.com/api{!param}",
                    "https://example.com/api{@param}",
                    "https://example.com/api{&param}",
                    "https://example.com/api{param}",
                    "https://example.com/api{;param1,param2}"
                ]) {
                @Assert(format.matches(executionContext, u), true)
            }
        }
    }

    @TestCase
    public func testValidUriTemplatesCompositions(): Unit {
        let uriTemplateFormat = findUriTemplateFormat()
        if (let Some(format) <- uriTemplateFormat) {
            let executionContext = ExecutionContext()
            for (u in [
                    "https://example.com/api/users/{id}/posts{?page,limit}{#section}",
                    "https://example.com/api{/version}/users/{id}{?fields}{#fragment}",
                    "https://example.com/api/users/%7Bid%7D",
                    "https://example.com/api/users/%7Buser_id%7D",
                    "https://example.com/api/users/{id}/posts/{post_id}?page={page}&limit={limit}",
                    "https://example.com/api/search?q={query}&type={type}&format={format}"
                ]) {
                @Assert(format.matches(executionContext, u), true)
            }
        }
    }

    @TestCase
    public func testValidUriTemplatesEntities(): Unit {
        let uriTemplateFormat = findUriTemplateFormat()
        if (let Some(format) <- uriTemplateFormat) {
            let executionContext = ExecutionContext()
            for (u in [
                    "https://example.com/api/users/{user_id}/posts/{post_id}/comments/{comment_id}",
                    "https://example.com/api/organizations/{org_id}/projects/{project_id}/tasks/{task_id}",
                    "https://example.com/api/users/{ids}",
                    "https://example.com/api/search?tags={tag_list}",
                    "https://example.com/api/users/{user_id_123}",
                    "https://example.com/api/users/{user.id}",
                    "http://example.com/api/{resource}",
                    "ftp://example.com/files/{path}",
                    "mailto:{email}",
                    "tel:{phone}",
                    "https://example.com:8080/api/{resource}",
                    "http://localhost:3000/api/{resource}",
                    "https://{username}:{password}@example.com/api/{resource}"
                ]) {
                @Assert(format.matches(executionContext, u), true)
            }
        }
    }

    /**
     * Test invalid URI template formats
     */
    @TestCase
    public func testInvalidUriTemplates(): Unit {
        let uriTemplateFormat = findUriTemplateFormat()
        if (let Some(format) <- uriTemplateFormat) {
            let executionContext = ExecutionContext()

            // Invalid control characters
            @Assert(format.matches(executionContext, "https://example.com/api\u{0000}"), false)
            @Assert(format.matches(executionContext, "https://example.com/api\u{0001}"), false)
            @Assert(format.matches(executionContext, "https://example.com/api\u{001F}"), false)
            @Assert(format.matches(executionContext, "https://example.com/api\u{007F}"), false)

            // Invalid characters in URI template
            @Assert(format.matches(executionContext, "https://example.com/api\"invalid\""), false)
            @Assert(format.matches(executionContext, "https://example.com/api'invalid'"), false)
            @Assert(format.matches(executionContext, "https://example.com/api%invalid%"), false)
            @Assert(format.matches(executionContext, "https://example.com/api<invalid>"), false)
            @Assert(format.matches(executionContext, "https://example.com/api^invalid^"), false)
            @Assert(format.matches(executionContext, "https://example.com/api`invalid`"), false)
            @Assert(format.matches(executionContext, "https://example.com/api|invalid|"), false)
            @Assert(format.matches(executionContext, "https://example.com/api/users/{user-id}"), false)

            // Invalid variable syntax
            @Assert(format.matches(executionContext, "https://example.com/api/{"), false) // Unclosed brace
            @Assert(format.matches(executionContext, "https://example.com/api/}"), false) // Unopened brace
            @Assert(format.matches(executionContext, "https://example.com/api/{}}"), false) // Empty braces
            @Assert(format.matches(executionContext, "https://example.com/api/{,}"), false) // Empty variable name
            @Assert(format.matches(executionContext, "https://example.com/api/{var,}"), false) // Empty variable name

            // Invalid variable names with special characters
            @Assert(format.matches(executionContext, "https://example.com/api/{var with space}"), false)
            @Assert(format.matches(executionContext, "https://example.com/api/{var\nwith\nnewline}"), false)
            @Assert(format.matches(executionContext, "https://example.com/api/{var\twith\ttab}"), false)

            // Invalid percent encoding
            @Assert(format.matches(executionContext, "https://example.com/api/%"), false) // Incomplete percent encoding
            @Assert(format.matches(executionContext, "https://example.com/api/%1"), false) // Incomplete percent encoding
            @Assert(format.matches(executionContext, "https://example.com/api/%1G"), false) // Invalid hex digit

            // Null value
            @Assert(format.matches(executionContext, Option<String>.None), false)

            // Invalid template with unmatched braces
            @Assert(format.matches(executionContext, "https://example.com/api/{var"), false)
            @Assert(format.matches(executionContext, "https://example.com/api/var}"), false)
            @Assert(format.matches(executionContext, "https://example.com/api/{var}{"), false)
            @Assert(format.matches(executionContext, "https://example.com/api/}{var}"), false)

            // Invalid template with wrong operator syntax
            @Assert(format.matches(executionContext, "https://example.com/api{?}"), false) // Empty query expansion
            @Assert(format.matches(executionContext, "https://example.com/api{/}"), false) // Empty path expansion
            @Assert(format.matches(executionContext, "https://example.com/api{;}"), false) // Empty path-style expansion
            @Assert(format.matches(executionContext, "https://example.com/api{.}"), false) // Empty label expansion
            @Assert(format.matches(executionContext, "https://example.com/api{+}"), false) // Empty reserved expansion
            @Assert(format.matches(executionContext, "https://example.com/api{#}"), false) // Empty fragment expansion
        }
    }

    /**
     * Test URI template format metadata
     */
    @TestCase
    public func testUriTemplateFormatMetadata(): Unit {
        let uriTemplateFormat = findUriTemplateFormat()
        @Assert(uriTemplateFormat.isSome(), true)

        if (let Some(format) <- uriTemplateFormat) {
            // Test format name
            @Assert(format.getName(), URI_TEMPLATE_FORMAT_NAME)

            // Test message key
            @Assert(format.getMessageKey(), "format.uri-template")

            // Test error message description (should contain the regex pattern)
            let description = format.getErrorMessageDescription()
            @Assert(description.contains("xdigit"), true)
        }
    }

    /**
     * Test URI template operators
     */
    @TestCase
    public func testUriTemplateOperators(): Unit {
        let uriTemplateFormat = findUriTemplateFormat()
        @Assert(uriTemplateFormat.isSome(), true)

        if (let Some(format) <- uriTemplateFormat) {
            let executionContext = ExecutionContext()

            // Level 1 operators (simple string expansion)
            @Assert(format.matches(executionContext, "https://example.com/api/{var}"), true)

            // Level 2 operators (reserved expansion)
            @Assert(format.matches(executionContext, "https://example.com/api{+var}"), true)
            @Assert(format.matches(executionContext, "https://example.com/api{+path,var}"), true)

            // Level 3 operators (fragment identifiers)
            @Assert(format.matches(executionContext, "https://example.com/api{#var}"), true)
            @Assert(format.matches(executionContext, "https://example.com/api{#fragment1,fragment2}"), true)

            // Level 4 operators (dot-prefixed labels)
            @Assert(format.matches(executionContext, "https://example.com/api{.var}"), true)
            @Assert(format.matches(executionContext, "https://example.com/api{.ext1,ext2}"), true)

            // Level 4 operators (path segments)
            @Assert(format.matches(executionContext, "https://example.com/api{/var}"), true)
            @Assert(format.matches(executionContext, "https://example.com/api{/path1,path2}"), true)

            // Level 4 operators (path-style parameters)
            @Assert(format.matches(executionContext, "https://example.com/api{;var}"), true)
            @Assert(format.matches(executionContext, "https://example.com/api{;param1,param2}"), true)

            // Level 4 operators (form-style query)
            @Assert(format.matches(executionContext, "https://example.com/api{?var}"), true)
            @Assert(format.matches(executionContext, "https://example.com/api{?param1,param2}"), true)

            // Level 4 operators (form-style query continuation)
            @Assert(format.matches(executionContext, "https://example.com/api{&var}"), true)
            @Assert(format.matches(executionContext, "https://example.com/api{&param1,param2}"), true)

            // Complex operator combinations
            @Assert(format.matches(executionContext, "https://example.com/api{/path}{?query}{#fragment}"), true)
            @Assert(format.matches(executionContext, "https://example.com/api{+reserved}{;params}{?query}"), true)
        }
    }

    /**
     * Test edge cases and boundary conditions
     */
    @TestCase
    public func testEdgeCases(): Unit {
        let uriTemplateFormat = findUriTemplateFormat()

        if (let Some(format) <- uriTemplateFormat) {
            let executionContext = ExecutionContext()

            // Templates with many variables
            @Assert(format.matches(executionContext, "https://example.com/api/{a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z}"), true)

            // Templates with special characters in allowed positions
            @Assert(format.matches(executionContext, "https://example.com/api/users/123"), true)
            @Assert(format.matches(executionContext, "https://example.com/api/users/abc-def_123.456"), true)
            @Assert(format.matches(executionContext, "https://example.com/api/search?q=hello+world"), true)

            // Templates with percent-encoded special characters
            @Assert(format.matches(executionContext, "https://example.com/api/users/%20"), true) // Space
            @Assert(format.matches(executionContext, "https://example.com/api/users/%2F"), true) // Forward slash
            @Assert(format.matches(executionContext, "https://example.com/api/users/%3F"), true) // Question mark
            @Assert(format.matches(executionContext, "https://example.com/api/users/%23"), true) // Hash

            // Templates with IPv6 addresses
            @Assert(format.matches(executionContext, "https://[2001:db8::1]/api/{resource}"), true)
            @Assert(format.matches(executionContext, "https://[2001:db8::1]:8080/api/{resource}"), true)

            // Templates with IPv4 addresses
            @Assert(format.matches(executionContext, "https://192.168.1.1/api/{resource}"), true)
            @Assert(format.matches(executionContext, "https://192.168.1.1:8080/api/{resource}"), true)

            // Templates with internationalized domain names
            @Assert(format.matches(executionContext, "https://xn--example.com/api/{resource}"), true)
            @Assert(format.matches(executionContext, "https://example.xn--com/api/{resource}"), true)
        }
    }

    /**
     * Test real-world URI template examples
     */
    @TestCase
    public func testRealWorldExamples(): Unit {
        let uriTemplateFormat = findUriTemplateFormat()

        if (let Some(format) <- uriTemplateFormat) {
            let executionContext = ExecutionContext()

            // GitHub API examples
            @Assert(format.matches(executionContext, "https://api.github.com/users/{username}"), true)
            @Assert(format.matches(executionContext, "https://api.github.com/repos/{owner}/{repo}"), true)
            @Assert(format.matches(executionContext, "https://api.github.com/search/repositories?q={query}&sort={sort}&order={order}"), true)

            // REST API examples
            @Assert(format.matches(executionContext, "https://api.example.com/v1/users/{user_id}"), true)
            @Assert(format.matches(executionContext, "https://api.example.com/v1/users/{user_id}/posts/{post_id}"), true)
            @Assert(format.matches(executionContext, "https://api.example.com/v1/search?q={query}&page={page}&limit={limit}"), true)

            // File system examples
            @Assert(format.matches(executionContext, "file:///path/to/{filename}"), true)
            @Assert(format.matches(executionContext, "ftp://server.com/files/{path}"), true)

            // Email examples
            @Assert(format.matches(executionContext, "mailto:{email}"), true)
            @Assert(format.matches(executionContext, "mailto:{email}?subject={subject}&body={body}"), true)

            // Phone examples
            @Assert(format.matches(executionContext, "tel:{phone}"), true)
            @Assert(format.matches(executionContext, "sms:{phone}?body={message}"), true)
        }
    }
    // cjlint-ignore -end !G.OTH.03
}
