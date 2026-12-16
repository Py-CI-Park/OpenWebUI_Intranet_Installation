# Prompt 2 - reflect the latest Open WebUI upstream and re-release

Use in the repository folder when a new Open WebUI version appears. Runbook version: `docs/UPDATE.md`.
Paste everything below the line into Claude Code.

---

이 저장소(Open WebUI 폐쇄망 키트)에 최신 Open WebUI 업스트림을 반영하고 새 릴리스를 배포하세요.

1. 시작 확인: gh auth status, git status 가 깨끗한지, python 비트, PyPI/HuggingFace 접속, 디스크 여유.
2. https://pypi.org/pypi/open-webui/json 에서 최신 version 과 requires_python 을 읽고,
   지금 키트의 VERSION.txt 와 비교해 새 버전이 있을 때만 진행한다. 지원 Python 범위가 바뀌었으면 알려준다.
3. 태그 번호를 정한다. Open WebUI 버전이 바뀌면 v<새 버전>-r1, 스크립트나 문서만 고치면 같은 버전의 -r<N+1>.
   main 에서 update/<새 버전> 브랜치를 만들어 작업한다.
4. OPENWEBUI_KIT_OUT 을 여유 있는 드라이브(E:\Temp\...)로 지정하고 internet\download_packages.bat <새 버전> 311 로 키트를 만든다.
   휠 해석 실패(소스 배포본만 있는 패키지, 새 의존성)가 나면 원인을 설명하고 해결책을 제안한다.
5. 설치된 open_webui 의 env.py/config.py 에서 우리가 쓰는 환경변수(OFFLINE_MODE, HF_HUB_OFFLINE,
   SENTENCE_TRANSFORMERS_HOME, TIKTOKEN_CACHE_DIR, DATA_DIR 등)가 아직 유효한지, 기본 임베딩 모델 이름이
   바뀌지 않았는지 확인하고 바뀌었으면 빌더와 run_openwebui.bat 을 고친다.
6. "폐쇄망 시뮬레이션 테스트" 7개 통과 기준(설치, health, 가입, 모델 목록, 임베딩, 채팅, tiktoken)을 새 폴더에서
   다시 통과시킨다 (tools/ 의 도구 사용). 기존 data 를 복사해 넣고 마이그레이션 후 로그인과 채팅 기록이 남는지도 확인한다.
7. CHANGELOG.md, docs/releases/<태그>.md(SHA256 포함), 안내서 HTML 을 갱신하고 커밋한다.
   zip 안의 bat 가 커밋된 bat 와 같은지 확인한 뒤 태그, main 병합, push 한다.
8. gh release create 로 zip, .sha256, 안내서 HTML 을 올린다 (사용자가 릴리스를 요청한 작업이면 다시 묻지 않는다).
   올린 자산을 다시 받아 SHA256 을 비교한다.
9. 저장소, 브랜치, 태그, 릴리스 주소, 자산 크기와 SHA256, 통과 결과, 못 해본 것을 보고한다.
