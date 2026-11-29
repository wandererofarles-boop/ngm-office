#!/usr/bin/env python3
"""data.json 내용을 index.html 안의 오프라인 사본에 다시 넣는다.

매일 아침 브리핑은 data.json만 고치고 이 스크립트를 실행하면 된다.

    python3 build.py     # data.json -> index.html
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent
DATA = ROOT / "data.json"
HTML = ROOT / "index.html"

MARK = re.compile(
    r'(<script id="inline-data" type="application/json">)(.*?)(</script>)',
    re.S,
)


def main() -> int:
    raw = DATA.read_text(encoding="utf-8")
    data = json.loads(raw)  # 검사: 깨진 JSON이면 여기서 멈춘다
    payload = json.dumps(data, ensure_ascii=False, separators=(",", ":"))

    html = HTML.read_text(encoding="utf-8")
    if not MARK.search(html):
        print("index.html에서 inline-data 자리를 찾지 못했어", file=sys.stderr)
        return 1
    html = MARK.sub(lambda m: m.group(1) + payload + m.group(3), html, count=1)
    HTML.write_text(html, encoding="utf-8")
    print("index.html 갱신 완료 · panels=%d · inline=%d bytes" % (len(data.get("panels", [])), len(payload)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
