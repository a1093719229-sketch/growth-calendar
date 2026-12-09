# 가족용 성장 달력 — Claude 작업 지침

양가 가족이 보는 공개 페이지(GitHub Pages). **실제 이름은 쓰지 않는다. 애칭(태태, 초초)만.**
- 데이터: `data.json` = `{updated:"YYYY-MM-DD", entries:[{id, date:"YYYY-MM-DD", child, kind:"한마디"|"처음", text}], photos:[{date, child?, caption?, src:"photos/<파일>.jpg"}]}`
- 원본: 「태태 육아기록」 아티팩트 db (slug `2a00ac32-8c5c-47bb-aa44-03aad51d18b3`)의 `notes` 컬렉션.

## 매일 동기화 (예약 작업)
1. `db_list notes`로 읽고, tags에 `한마디` 또는 `처음`이 있는 것만 고른다.
2. entries = `{id, date: date 앞 10자리, child, kind: 처음 태그가 있으면 "처음" 아니면 "한마디", text: title(본문이 있으면 " — 본문"을 붙인다)}`. 날짜순 정렬.
3. 다른 태그의 메모(상담·건강·엄마·원칙 등)는 **절대 옮기지 않는다.**
4. 지금 data.json의 entries와 같으면 아무것도 하지 않고 끝낸다. 다르면 entries와 updated만 바꾸고 photos는 그대로 둔다. 원본에서 지워진 메모는 여기서도 지운다.
5. `main`에 커밋·푸시. 커밋 메시지: "한마디·처음 동기화 YYYY-MM-DD".

## 사진
- 엄마 폰(Termux + 매크로드로이드, `phone/` 참고)이 `photos/YYYY-MM-DD-HHMMSS.jpg`로 직접 올린다. 페이지가 GitHub API로 photos 폴더를 읽어 파일 이름의 날짜에 붙인다. data.json에 따로 적을 필요 없다.
- 이름 끝에 `-태태`·`-초초`를 붙이면 그 아이 표시가 붙는다.
- 엄마가 대화로 사진을 보내면 같은 규칙으로 줄이고(긴 변 1200px, 품질 80) EXIF를 지워 올린다.

## 기념일·공휴일·절기
- 생일(태태 09-23, 초초 03-31, 엄마 02-09, 아빠 08-31)과 태태 100일·200일은 index.html의 `BDAY`·`marks()`에서 계산한다.
- 공휴일·대체공휴일·24절기는 `kr.json`(2026~2030). `python3 tools/kr.py`로 만든다(pip: korean-lunar-calendar, ephem).
- 선거일·임시공휴일은 규칙으로 안 나온다. 발표되면 tools/kr.py의 HOLI_EXTRA에 넣고 다시 만든다. 2030년 이후도 Y1을 늘려 다시 만든다.
