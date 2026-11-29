# Privacy and Telemetry Policy

## Default rule

No package should emit raw user data, tokens, request bodies, headers, notification content, or arbitrary error descriptions by default.

## Forbidden by default

```text
Authorization headers
Cookies
Refresh tokens
Access tokens
HTTP body text
HTTP response body text
Raw notification title/body
Emails
Phone numbers
Full URLs with query/fragment
String(describing: error) for unknown errors
File paths containing user names
```

## Explicit URL policy

Removing only query and fragment is insufficient. A path or slug may contain an identifier,
private name or token. The consumer owns event purpose, privacy classification and retention.
Include URL data only when the event schema permits a bounded value from a fixed allowlist; omit
raw hosts by default and map any required host context to an approved category. Redact sensitive
path segments; a redacted string is not automatically safe.

## Preferred telemetry values

These are candidate fields, not safe-by-name defaults. Each emitted field must be permitted by an
event-specific consumer policy, use a bounded schema/cardinality, and serve a declared purpose.

```text
status_code (bounded integer)
error_category (fixed allowlist)
error_code (fixed allowlist)
is_retryable (boolean)
has_body (boolean)
body_size_bucket (fixed buckets)
url_route_category (fixed allowlist)
source (fixed allowlist)
state (fixed allowlist)
attempt_count (bounded integer or bucket)
```

## Redaction

If a package handles diagnostics, logging, analytics, or observability, it must define a redaction boundary.

Example:

```swift
public protocol ValueRedacting: Sendable {
    func redact(_ value: String, context: RedactionContext) -> String
}
```

## Tests

When test creation is explicitly authorized for a package that emits telemetry, include relevant
redaction and non-disclosure cases in its test scope. Without that authorization, do not create or
run tests and do not claim the privacy behavior was test-verified; use only permitted static
inspection and report the missing evidence.
