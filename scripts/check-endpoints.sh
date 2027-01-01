#!/usr/bin/env bash
# Static checks of an OpenAPI (JSON) contract against secure-api-review.
# Exit codes: 0 passed, 1 failed, 2 nothing to check or unreadable.
set -euo pipefail

python3 - "${1:-openapi.json}" <<'PY'
import json, sys

path = sys.argv[1]
try:
    with open(path) as f:
        doc = json.load(f)
except (OSError, ValueError) as e:
    print(f"NOT CHECKED: cannot read {path}: {e}")
    sys.exit(2)

methods = {"get", "put", "post", "delete", "patch", "head", "options", "trace"}
schemes = doc.get("components", {}).get("securitySchemes", {})
jwt = {n for n, s in schemes.items()
       if s.get("type") == "http" and s.get("scheme", "").lower() == "bearer"
       and s.get("bearerFormat", "").upper() == "JWT"}

def resolve(node):
    while isinstance(node, dict) and str(node.get("$ref", "")).startswith("#/"):
        target = doc
        for part in node["$ref"][2:].split("/"):
            target = target[part]
        node = target
    return node

def strict(schema, stack=()):
    """True only if the schema cannot accept undeclared fields."""
    schema = resolve(schema)
    if not isinstance(schema, dict):
        return False
    if id(schema) in stack:
        return True
    stack += (id(schema),)
    combined = [c for k in ("allOf", "anyOf", "oneOf") for c in schema.get(k, [])]
    kinds = schema.get("type", [])
    kinds = {kinds} if isinstance(kinds, str) else set(kinds)
    if "object" in kinds or "properties" in schema:
        if schema.get("additionalProperties") is not False:
            return False
    elif "array" in kinds:
        if not strict(schema.get("items"), stack):
            return False
    elif not (kinds or combined or "enum" in schema or "const" in schema):
        return False
    children = list(schema.get("properties", {}).values()) + combined
    return all(strict(c, stack) for c in children)

failures, count = [], 0
for route, item in doc.get("paths", {}).items():
    item = resolve(item)
    if "$ref" in item:
        failures.append(f"{route}: cannot follow $ref, path not checked")
        count += 1
        continue
    for method, op in item.items():
        if method not in methods:
            continue
        count += 1
        name = f"{method.upper()} {route}"
        security = op.get("security", doc.get("security", []))
        if route != "/health" and not (
                security and all(jwt & set(req) for req in security)):
            failures.append(f"{name}: gateway JWT not required")
        body = resolve(op.get("requestBody", {}))
        if "requestBody" in op:
            media = body.get("content", {}).values()
            if not media or not all(strict(m.get("schema")) for m in media):
                failures.append(f"{name}: request body accepts unknown fields")

if count == 0:
    print(f"NOT CHECKED: no operations in {path}")
    sys.exit(2)
for failure in failures:
    print(f"FAIL: {failure}")
print(f"{count} operations checked, {len(failures)} failures.")
print("Not covered: ownership checks, audit events, pii in logs, runtime validation.")
sys.exit(1 if failures else 0)
PY
