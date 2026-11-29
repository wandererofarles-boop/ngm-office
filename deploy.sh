#!/usr/bin/env bash
# ngm 비서실 — 빌드 → 커밋 → push(main·gh-pages) → HTTP 200 확인
# 서비스 브랜치는 gh-pages다(GitHub Pages가 gh-pages/루트에서 빌드 중). main도 같이 밀어 둔다.
set -uo pipefail

cd "$(dirname "$0")"

OWNER="${OWNER:-wandererofarles-boop}"
REPO="${REPO:-ngm-office}"
PUBLISH_BRANCH="${PUBLISH_BRANCH:-gh-pages}"
MSG="${1:-ngm 비서실 업데이트}"
URL="https://${OWNER}.github.io/${REPO}/"

echo "① data.json → index.html"
python3 build.py || exit 1

echo "② 저장소 접근 확인"
if ! gh repo view "${OWNER}/${REPO}" >/dev/null 2>&1; then
  echo "✗ ${OWNER}/${REPO} 에 접근할 수 없어. 저장소가 없거나 Pickle 앱 접근 목록에 없어."
  exit 2
fi

echo "③ 커밋"
if [ ! -d .git ]; then git init -q -b main; fi
git config user.name "${OWNER}"
git config user.email "${OWNER}@users.noreply.github.com"
git add -A
git commit -q -m "${MSG}" || echo "  (바뀐 내용 없음)"
git remote get-url origin >/dev/null 2>&1 || \
  git remote add origin "https://github.com/${OWNER}/${REPO}.git"

echo "④ push (main → ${PUBLISH_BRANCH})"
git push -q origin main || exit 3
git push -q origin "main:${PUBLISH_BRANCH}" || exit 3

echo "⑤ 열리는지 확인 (${URL})"
for i in $(seq 1 30); do
  sleep 10
  CODE=$(curl -s -o /dev/null -w '%{http_code}' -L "${URL}" || echo 000)
  ST=$(gh api "repos/${OWNER}/${REPO}/pages" --jq '.status // "?"' 2>/dev/null)
  echo "  [$i] HTTP ${CODE} · pages:${ST}"
  if [ "${CODE}" = "200" ]; then
    echo "✓ 배포 완료: ${URL}"
    exit 0
  fi
done
echo "… 아직 200이 아니다. 몇 분 뒤 ${URL} 를 다시 확인해."
exit 4
