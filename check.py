"""sql フォルダのSQLを番号順にすべて実行し、結果を results/ に保存する。

    python check.py                 全部実行して、再現できたかを判定する
    python check.py sql/03_food_type_index.sql   1本だけ実行して結果を表示する
    python check.py --self-test     データをわざと壊して、検証が見逃さないかを試す（rousai.db は変えない）

Python の標準機能だけで動く。
"""
import csv
import glob
import os
import sqlite3
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DB = os.path.join(HERE, "rousai.db")


def statements(path):
    """SQLファイルを1文ずつに分ける"""
    buf = ""
    with open(path, encoding="utf-8") as f:
        for line in f:
            if not buf.strip() and line.lstrip().startswith("--"):
                continue
            buf += line
            if sqlite3.complete_statement(buf):
                yield buf.strip()
                buf = ""
    if buf.strip():
        yield buf.strip()


def run_file(con, path, show=True):
    """1本実行し、表示用の結果 [(見出し, 行), ...] を返す。show=False なら表示用のSELECTは飛ばす"""
    out = []
    for sql in statements(path):
        if not show and sql.upper().startswith("SELECT"):
            continue
        cur = con.execute(sql)
        if cur.description:
            out.append(([d[0] for d in cur.description], cur.fetchall()))
    con.commit()
    return out


def markdown(head, rows):
    show = lambda v: "" if v is None else f"{v:g}" if isinstance(v, float) and v.is_integer() else str(v)
    lines = ["| " + " | ".join(head) + " |", "|" + "---|" * len(head)]
    lines += ["| " + " | ".join(show(v) for v in r) + " |" for r in rows]
    return "\n".join(lines) + ("" if rows else "\n\n（0行）")


def sql_files():
    return sorted(glob.glob(os.path.join(HERE, "sql", "*.sql")))


def run_all():
    con = sqlite3.connect(DB)
    kind = con.execute("SELECT データ FROM 読込情報").fetchone()[0]
    doc = [f"# SQLの実行結果（{kind}）\n\n`python check.py` が書き出したもの。\n"]
    for path in sql_files():
        name = os.path.basename(path)
        print("実行:", name)
        with open(path, encoding="utf-8") as f:
            title = f.read().splitlines()[1].lstrip("- ")
        doc.append(f"## {name}\n\n{title}\n")
        results = run_file(con, path)
        doc += [markdown(h, r) + "\n" for h, r in results]
        if name.startswith(("20_", "21_")):
            for h, r in results:
                print(markdown(h, r) + "\n")
    os.makedirs(os.path.join(HERE, "results"), exist_ok=True)
    tag = "full" if kind == "全件" else "sample"
    with open(os.path.join(HERE, "results", f"results_{tag}.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(doc))
    cur = con.execute("SELECT * FROM 検証結果")
    with open(os.path.join(HERE, "results", f"verify_{tag}.csv"), "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f)
        w.writerow([d[0] for d in cur.description])
        w.writerows(cur)
    ng = con.execute("SELECT COUNT(*) FROM 検証結果 WHERE 判定 = '不一致'").fetchone()[0]
    con.close()
    print(f"結果を results/results_{tag}.md と verify_{tag}.csv に保存しました")
    return ng


TAMPER = {
    "そのまま（壊さない）": None,
    "1件だけ消す": "DELETE FROM 災害 WHERE id = 1",
    "1件の事故の型を書きかえる": "UPDATE 災害 SET 型 = '激突' WHERE id = (SELECT MIN(id) FROM 災害 WHERE 型 = '転倒' AND 業種中 = '食料品製造業')",
    "同じ1件を二重に入れる": None,  # 下で組み立てる
    "食料品製造業の名前にゆれを混ぜる（10件）": "UPDATE 災害 SET 業種中 = '食料品 製造業' WHERE id IN (SELECT id FROM 災害 WHERE 業種中 = '食料品製造業' LIMIT 10)",
}


def self_test():
    src = sqlite3.connect(DB)
    cols = ", ".join(r[1] for r in src.execute("PRAGMA table_info(災害)") if r[1] != "id")
    TAMPER["同じ1件を二重に入れる"] = f"INSERT INTO 災害 ({cols}) SELECT {cols} FROM 災害 WHERE id = 1"
    ok = True
    for name, sql in TAMPER.items():
        con = sqlite3.connect(":memory:")
        src.backup(con)
        if sql:
            con.execute(sql)
        for path in sql_files():
            if os.path.basename(path) < "21":
                run_file(con, path, show=False)
        ng = con.execute("SELECT COUNT(*) FROM 検証結果 WHERE 判定 = '不一致'").fetchone()[0]
        good = (ng > 0) == (sql is not None)
        ok = ok and good
        print(f"{'OK' if good else 'NG'}  {name}: 不一致 {ng} 項目")
        con.close()
    return 0 if ok else 1


if __name__ == "__main__":
    if not os.path.exists(DB):
        raise SystemExit("rousai.db がありません。先に python build_db.py を実行してください。")
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(errors="replace")
    if len(sys.argv) == 1:
        sys.exit(1 if run_all() else 0)
    if sys.argv[1] == "--self-test":
        sys.exit(self_test())
    con = sqlite3.connect(DB)
    for h, r in run_file(con, sys.argv[1]):
        print(markdown(h, r) + "\n")
