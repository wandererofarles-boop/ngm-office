# ngm 비서실

개인 대시보드 웹앱. GitHub Pages로 열고, 휴대폰 브라우저에서 **홈 화면에 추가**하면 앱처럼 쓴다.

- 주소: https://wandererofarles-boop.github.io/ngm-office/
- 구성: `index.html` (화면) · `data.json` (내용) · `assets/room.png` (방 그림) · `manifest.json` (홈 화면 앱 정보) · `sw.js` (오프라인 캐시)

> 이 저장소는 공개(public)다. `data.json`에는 이름·연락처·주소 같은 개인 식별 정보를 넣지 않는다. 화면 내용은 누구나 링크로 볼 수 있으니, 공개되어도 되는 메모만 적는다.

## 매일 아침 06:00 갱신 방법

1. `data.json`의 `dateLabel`, `subtitle`, `updatedAt`과 `panels` 내용을 새 내용으로 바꾼다.
   - 필드 요약
     - `dateLabel` — 헤더 배지 (예: `2026.11.30 기준`)
     - `subtitle` — 헤더 아래 한 줄 (예: `보령 · 2026년 11월 30일 월요일`)
     - `panels[]` — 핀 하나가 서류 한 장
       - `id`, `emoji`, `chip`(상단 칩 이름), `accent`(강조색), `title`, `subtitle`
       - `pin.left` / `pin.top` — 방 그림 위 핀 위치(%)
       - `pin.badge` — 핀에 붙는 작은 숫자(선택)
       - `blocks[]` — 본문. `hero` · `callout` · `rows` · `stats` · `chips` · `note`
2. `python3 build.py` 로 오프라인 사본(index.html)까지 갱신한다.
3. `git add -A && git commit -m "briefing: 2026-11-30" && git push`

`data.json`만 바꾸고 push해도 온라인에서는 새 내용이 뜬다(화면은 `data.json`을 먼저 읽는다). `build.py`는 오프라인·파일 직접 열기용 사본을 맞추는 단계다.

배포 스크립트: `./deploy.sh "briefing: 2026-11-30"` — build → commit → push → HTTP 200 확인까지 한 번에 한다.

### 브랜치 (중요)

- `main` — 작업 원본
- `gh-pages` — **실제로 서비스되는 브랜치**. GitHub Pages가 `gh-pages` / 루트에서 빌드한다(저장소에 `gh-pages`가 생기면 자동 발행됨).
- 그래서 갱신할 때는 **둘 다** 밀어야 화면이 바뀐다. `deploy.sh`가 둘 다 처리한다.
  ```bash
  git push origin main
  git push origin main:gh-pages
  ```

## 핀 위치

`pin.left`/`pin.top`은 방 그림(정사각형) 위의 백분율 좌표다. 그림이 바뀌면 `assets/room.png`(+`assets/room.webp`)를 교체하고 핀 좌표를 다시 맞춘다.

| 서류 | left | top |
| --- | --- | --- |
| 오피스 책상 | 43 | 61 |
| 쿠키·크림 & 화분 | 25 | 42 |
| 우체통·당첨함 | 65 | 35 |
| 게이밍·위시방 | 78 | 64 |
| ngm 한마디 | 49 | 49 |
