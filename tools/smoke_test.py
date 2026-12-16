# smoke_test.py - run while the server is up:  python -I tools\smoke_test.py [port]
# Checks acceptance criteria c-f (signup, model list, RAG embedding, chat). Stdlib only.
# A throwaway password is generated each run and never printed.
import json
import secrets
import sys
import urllib.request as u

u.install_opener(u.build_opener(u.ProxyHandler({})))  # ignore proxy env for localhost
PORT = sys.argv[1] if len(sys.argv) > 1 else "8080"
BASE = "http://127.0.0.1:" + PORT
PW = secrets.token_urlsafe(12)


def call(path, data=None, tok=None, timeout=120):
    headers = {"Content-Type": "application/json"}
    if tok:
        headers["Authorization"] = "Bearer " + tok
    body = json.dumps(data).encode() if data is not None else None
    req = u.Request(BASE + path, data=body, headers=headers)
    try:
        with u.urlopen(req, timeout=timeout) as resp:
            return resp.status, json.load(resp)
    except Exception as exc:  # report, do not crash the whole run
        extra = ""
        try:
            extra = exc.read().decode()[:200]
        except Exception:
            pass
        return getattr(exc, "code", None), (str(exc)[:100] + " " + extra)


def main():
    ok = True
    st, d = call("/health")
    print("b) health", st, d)
    ok &= st == 200

    st, d = call("/api/v1/auths/signup", {"name": "smoke", "email": "smoke-" + secrets.token_hex(3) + "@test.local", "password": PW})
    role = d.get("role") if isinstance(d, dict) else d
    print("c) signup", st, role, "(needs a fresh data folder: only the first signup is allowed)")
    ok &= st == 200 and role == "admin"
    if not isinstance(d, dict) or "token" not in d:
        print("RESULT: FAIL (no token)")
        return 1
    tok = d["token"]

    st, d = call("/api/models", tok=tok)
    ids = [m["id"] for m in d["data"]] if isinstance(d, dict) else []
    print("d) models", st, ids)
    ok &= st == 200 and bool(ids)

    st, d = call("/api/v1/retrieval/process/text", {"name": "t1", "content": "offline embedding test"}, tok=tok)
    status = d.get("status") if isinstance(d, dict) else d
    print("e) rag-embed", st, status)
    ok &= st == 200 and status is True

    if ids:
        # prefer a small chat model if present
        chat = next((i for i in ids if "e2b" in i), ids[0])
        st, d = call(
            "/api/chat/completions",
            {"model": chat, "messages": [{"role": "user", "content": "Reply with exactly one word: OK"}],
             "stream": False, "max_tokens": 400},
            tok=tok, timeout=500,
        )
        text = d["choices"][0]["message"]["content"][:80] if isinstance(d, dict) and "choices" in d else d
        print("f) chat", chat, st, repr(text))
        ok &= st == 200 and bool(text) and isinstance(text, str)
    print("RESULT:", "PASS" if ok else "FAIL")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
