"""労災データのExcel（またはCSV）を SQLite の rousai.db に取り込む。

使い方（VS Code のターミナルで）
    python build_db.py                  data/ に Excel がなければ厚労省サイトから取得して取り込む
    python build_db.py 自分のファイル.xlsx   手元のファイルを取り込む（.csv も可）

Python の標準機能だけで動く（pip install は不要）。
元のノートは pandas で Excel を読んだが、ここでは pandas も openpyxl も使わず、
Excel の中身（XML）を直接読む。読み込みの段階から別の手順で確かめるため。
"""
import csv
import hashlib
import os
import re
import sqlite3
import sys
import urllib.request
import xml.etree.ElementTree as ET
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
URL = "https://anzeninfo.mhlw.go.jp/anzen/shisyo_xls/sisyou_db_r04.xlsx"
# 2026-12-28 に取得したファイルの指紋（SHA-256）。改ざんや差し替えに気づくために照合する
KNOWN_SHA256 = "01b5196538a4974faa8563340da45f67d21f7d2eead1105215ac62801a88b5c0"
XLSX = os.path.join(HERE, "data", "sisyou_db_r04.xlsx")
DB = os.path.join(HERE, "rousai.db")

# SQLで使う短い列名 と 元の見出し
COLUMNS = [
    ("局", "局"),
    ("年", "災害発生年（西暦）"),
    ("元号", "災害発生年（元号）"),
    ("和暦", "災害発生年（和暦）"),
    ("月", "災害発生月"),
    ("時間", "災害発生時間（時）"),
    ("業種大コード", "業種（大分類）（コード）"),
    ("業種大", "業種（大分類）（分類名）"),
    ("業種中コード", "業種（中分類）（コード）"),
    ("業種中", "業種（中分類）（分類名）"),
    ("業種小コード", "業種（小分類）（コード）"),
    ("業種小", "業種（小分類）（分類名）"),
    ("規模", "事業場規模（人）"),
    ("起因物大コード", "起因物（大分類）（コード）"),
    ("起因物大", "起因物（大分類）（分類名）"),
    ("起因物中コード", "起因物（中分類）（コード）"),
    ("起因物中", "起因物（中分類）（分類名）"),
    ("起因物小コード", "起因物（小分類）（コード）"),
    ("起因物小", "起因物（小分類）（分類名）"),
    ("型コード", "事故の型（コード）"),
    ("型", "事故の型（分類名）"),
    ("休業", "休業期間"),
    ("年齢", "年齢（歳）"),
    ("性別", "性別"),
    ("経験", "経験年数"),
    ("在留", "在留資格"),
    ("概要", "概要"),
]

NS = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"


def col_index(ref):
    """セル番地（例: AB12）の列を 0 から数えた番号にする"""
    n = 0
    for ch in re.match(r"[A-Z]+", ref).group():
        n = n * 26 + ord(ch) - 64
    return n - 1


def cell_text(node):
    """文字の入った要素から、ふりがな（rPh）を除いて文字をつなぐ"""
    parts = []
    for child in node:
        if child.tag == NS + "t":
            parts.append(child.text or "")
        elif child.tag == NS + "r":
            parts.extend(t.text or "" for t in child.findall(NS + "t"))
    return "".join(parts)


def rows_from_xlsx(path):
    with zipfile.ZipFile(path) as z:
        shared = []
        if "xl/sharedStrings.xml" in z.namelist():
            with z.open("xl/sharedStrings.xml") as f:
                for _, el in ET.iterparse(f):
                    if el.tag == NS + "si":
                        shared.append(cell_text(el))
                        el.clear()
        sheets = sorted(n for n in z.namelist() if re.match(r"xl/worksheets/sheet\d+\.xml$", n))
        for sheet in sheets:
            with z.open(sheet) as f:
                for _, el in ET.iterparse(f):
                    if el.tag != NS + "row":
                        continue
                    row = {}
                    for i, c in enumerate(el.findall(NS + "c")):
                        idx = col_index(c.get("r")) if c.get("r") else i
                        kind, v = c.get("t"), c.find(NS + "v")
                        if kind == "s" and v is not None:
                            row[idx] = shared[int(v.text)]
                        elif kind == "inlineStr":
                            row[idx] = cell_text(c.find(NS + "is"))
                        elif v is not None:
                            row[idx] = v.text or ""
                    el.clear()
                    if row:
                        yield [row.get(i, "") for i in range(max(row) + 1)]


def rows_from_csv(path):
    for enc in ("utf-8-sig", "cp932"):
        try:
            with open(path, encoding=enc, newline="") as f:
                return list(csv.reader(f))
        except UnicodeDecodeError:
            continue
    raise SystemExit("CSVの文字コードを読み取れませんでした（UTF-8 か Shift_JIS にしてください）")


def clean(v):
    """前後の空白を取り、「8.0」のようになった数を「8」に戻す（元のノートと同じ整え方）"""
    v = v.strip()
    return v[:-2] if re.fullmatch(r"\d+\.0", v) else v


def download():
    os.makedirs(os.path.dirname(XLSX), exist_ok=True)
    print("厚労省「職場のあんぜんサイト」から取得しています（約25MB）…")
    tmp = XLSX + ".part"
    try:
        urllib.request.urlretrieve(URL, tmp)
    except OSError as e:
        raise SystemExit(f"取得できませんでした: {e}\nブラウザで {URL} を開いて保存し、data フォルダに置いてください。")
    os.replace(tmp, XLSX)


def load_csv_table(con, name, path):
    with open(path, encoding="utf-8-sig", newline="") as f:
        rows = list(csv.reader(f))
    cols = ", ".join(f'"{c}"' + (" REAL" if c in ("期待値", "公式の件数") else " INTEGER" if c == "小数桁" else " TEXT")
                     for c in rows[0])
    con.execute(f"CREATE TABLE {name} ({cols})")
    con.executemany(f"INSERT INTO {name} VALUES ({','.join('?' * len(rows[0]))})", rows[1:])


def build(src, db):
    rows = iter(rows_from_csv(src) if src.lower().endswith((".csv", ".txt")) else rows_from_xlsx(src))
    want = [h for _, h in COLUMNS]
    for row in rows:
        header = [c.replace("\ufeff", "").replace("\n", "").strip() for c in row]
        if "事故の型（分類名）" in header:
            break
    else:
        raise SystemExit("見出しの行が見つかりません。令和4年の死傷災害データか確かめてください。")
    missing = [h for h in want if h not in header]
    if missing:
        raise SystemExit(f"見出しが足りません: {missing}")
    pos = [header.index(h) for h in want]

    # 作りかけで失敗しても前のdbを壊さないよう、別名で作ってから入れ替える
    tmp = db + ".tmp"
    if os.path.exists(tmp):
        os.remove(tmp)
    con = sqlite3.connect(tmp)
    con.execute("CREATE TABLE 災害 (id INTEGER PRIMARY KEY, " + ", ".join(f"{c} TEXT NOT NULL" for c, _ in COLUMNS) + ")")

    def records():
        for r in rows:
            r = r + [""] * (len(header) - len(r))
            rec = [clean(r[p]) for p in pos]
            if any(rec):
                yield rec

    con.executemany(f"INSERT INTO 災害 ({', '.join(c for c, _ in COLUMNS)}) VALUES ({','.join('?' * len(COLUMNS))})",
                    records())
    n = con.execute("SELECT COUNT(*) FROM 災害").fetchone()[0]
    con.execute("CREATE TABLE 列名 (番号 INTEGER, 列 TEXT, 元の見出し TEXT)")
    # 27列に絞らず、ファイルにあった見出しをすべて控える（会社名などの列がないことを確かめるため）
    short = {h: c for c, h in COLUMNS}
    con.executemany("INSERT INTO 列名 VALUES (?,?,?)",
                    [(i + 1, short.get(h, "（取り込まず）"), h) for i, h in enumerate(header) if h])
    load_csv_table(con, "期待値", os.path.join(HERE, "expected", "expected.csv"))
    load_csv_table(con, "公式発表", os.path.join(HERE, "expected", "official.csv"))

    # どの期待値と比べるか。元のノートの試し用CSV（5,000件）なら「サンプル」、それ以外は「全件」
    kind = "サンプル" if "sample5000" in os.path.basename(src) else "全件"
    sha = hashlib.sha256(open(src, "rb").read()).hexdigest()
    if src == XLSX and sha != KNOWN_SHA256:
        print("注意: Excel の中身が、検証に使ったとき（2026-12-28 取得）と違います。"
              "\n  厚労省が更新したか、途中で壊れた・書きかえられた可能性があります。公式サイトから取り直して確かめてください。")
    con.execute("CREATE TABLE 読込情報 (データ TEXT, ファイル TEXT, 件数 INTEGER, sha256 TEXT)")
    con.execute("INSERT INTO 読込情報 VALUES (?,?,?,?)", (kind, os.path.basename(src), n, sha))
    con.commit()
    con.close()
    try:
        os.replace(tmp, db)
    except PermissionError:
        raise SystemExit(f"{os.path.basename(db)} を別のアプリが使っています。VS Code の SQLite 表示などを閉じてから、もう一度実行してください。")
    print(f"{os.path.basename(db)} を作りました：{n:,}件（{kind}）")


if __name__ == "__main__":
    if len(sys.argv) > 1:
        source = sys.argv[1]
    else:
        source = XLSX
        if not os.path.exists(source):
            download()
    build(source, DB)
