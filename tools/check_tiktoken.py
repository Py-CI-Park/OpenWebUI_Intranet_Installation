# check_tiktoken.py - criterion g. Run with the KIT's venv python while the proxy is dead:
#   <install>\venv\Scripts\python.exe -I tools\check_tiktoken.py <kit>\models\tiktoken
import os
import sys

os.environ["HTTP_PROXY"] = os.environ["HTTPS_PROXY"] = "http://127.0.0.1:9"
os.environ["TIKTOKEN_CACHE_DIR"] = sys.argv[1]
import tiktoken  # noqa: E402

enc = tiktoken.get_encoding("cl100k_base")
n = len(enc.encode("offline tiktoken check"))
print("g) tiktoken cl100k_base loaded, tokens =", n)
sys.exit(0 if n > 0 else 1)
