"""公開前の点検。Git に載せるファイルに、個票データ・個人情報・秘密の鍵が混ざっていないかを調べる。

    python precheck.py

Git が管理しているファイル（コミット予定を含む）だけを調べる。問題があれば終了コード1で終わる。
見つけられるのは下の決まりに合うものだけなので、最後は人の目でも確かめること。
"""
import os
import re
import subprocess
import sys

BAD_EXT = (".xlsx", ".xls", ".db", ".sqlite", ".sqlite3", ".ipynb", ".docx", ".zip", ".pem", ".key", ".env", ".parquet")
MAX_BYTES = 200_000
PATTERNS = {
    "メールアドレス": r"[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}",
    "学籍番号らしい文字列": r"\b[a-zA-Z]\d{6}\b",
    "GitHubの鍵": r"\bgh[pousr]_[A-Za-z0-9]{20,}|\bgithub_pat_[A-Za-z0-9_]{20,}",
    "AWSの鍵": r"\bAKIA[0-9A-Z]{16}\b",
    "APIキー": r"\bsk-[A-Za-z0-9_-]{20,}|\bAIza[0-9A-Za-z_-]{30,}",
    "秘密鍵": r"-----BEGIN [A-Z ]*PRIVATE KEY-----",
}

os.chdir(os.path.dirname(os.path.abspath(__file__)))
files = subprocess.run(["git", "-c", "core.quotepath=off", "ls-files", "-z"], capture_output=True, check=True).stdout.decode("utf-8").split("\0")
files = [f for f in files if f and os.path.exists(f)]
problems = []
for f in files:
    if f.lower().endswith(BAD_EXT):
        problems.append(f"{f}: 公開しない種類のファイル")
        continue
    if os.path.getsize(f) > MAX_BYTES:
        problems.append(f"{f}: {MAX_BYTES // 1000}KBを超えている（個票が混ざっていないか確認）")
    text = open(f, encoding="utf-8-sig", errors="replace").read()
    if f.endswith(".csv") and "災害発生年（西暦）,災害発生年（元号）" in text:
        problems.append(f"{f}: 個票の見出しがある")
    for name, pat in PATTERNS.items():
        if re.search(pat, text):
            problems.append(f"{f}: {name}")
print(f"{len(files)}ファイルを点検しました")
for p in problems:
    print("NG ", p)
print("問題が見つかりました。直してからコミットしてください。" if problems else "OK  決まりに合う問題はありません")
sys.exit(1 if problems else 0)
