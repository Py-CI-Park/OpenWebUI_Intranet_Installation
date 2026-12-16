# Prompt 1 - build the kit from scratch (new repository)

Open Claude Code in an empty folder and paste everything below the line. Replace `<OWNER>/<REPO>` only.
Source: playbook artifact (2026-12-11), updated 2026-12-17 with lessons from the rebuild (marked **NEW**).

---

당신은 Windows 폐쇄망용 Open WebUI 설치 키트를 처음부터 만드는 엔지니어입니다.
새 GitHub 저장소 <OWNER>/<REPO> 를 구축하고, 테스트한 뒤, 릴리스로 배포하세요.

## 목표
- 인터넷 PC에서 최신 Open WebUI(PyPI open-webui)를 반영해 "오프라인 키트 zip" 하나를 만든다.
- 폐쇄망 PC(Windows 10/11 x64, Python 미설치일 수 있음)에서는 zip을 풀고 install_and_run.bat 한 번으로
  설치+실행되고, 이후에는 run_openwebui.bat 으로 실행된다. 폐쇄망에서는 zip과 배치 파일만 쓴다.
- zip 안에 Python 런타임, 모든 휠, RAG 임베딩 모델, tiktoken 캐시가 들어 있다. Ollama는 넣지 않는다.
- 결과를 GitHub Release(zip + .sha256 + 안내서 HTML)로 배포한다. 태그는 v<Open WebUI 버전>-r<키트 리비전>.

## 작업 규칙
1. 시작 전에 아래를 확인하고, 하나라도 안 되면 멈춰서 사용자에게 알린다.
   - gh auth status 가 로그인 상태인가 (아니면 사용자가 gh auth login --web 으로 직접 로그인)
   - git user.name / user.email, 원격 저장소 주소와 push 권한, 저장소가 공개인지 비공개인지
   - `python` 이 32비트인지 64비트인지, 어떤 버전인지 (open-webui 는 3.11~3.12 만 지원; 빌더는 --platform 으로 받으므로 3.13 이어도 된다)
   - PyPI, GitHub, HuggingFace 에 접속되는지 (사내 TLS 검사 환경이면 인증서 오류가 날 수 있음)
   - 디스크 여유 (키트 빌드+테스트에 약 8 GB). 부족하면 빌드 출력 폴더를 다른 드라이브로 (OPENWEBUI_KIT_OUT).
2. 저장소 push, 릴리스 생성은 사용자가 이미 요청했다면 다시 묻지 않는다. force-push, 원격 브랜치 삭제, 공개 범위 변경은 묻는다.
3. 토큰이나 비밀번호는 입력하지도 출력하지도 않는다. 로그인은 사용자가 직접 한다.
4. 배치 파일은 ASCII 영어 메시지만 쓰고 CRLF 로 저장한다. 경로는 항상 따옴표로 감싼다.
   **NEW** .gitattributes 에 `*.bat -text` 를 넣어 저장소 안에서도 CRLF 가 유지되게 한다 (GitHub 소스 zip 으로 받아도 cmd 가 읽을 수 있게).
5. 오래 걸리는 서버는 백그라운드 셸이 아니라 Terminal 탭에서 실행한다 (셸이 끝나면 같이 죽는다).
   **NEW** 빌더는 Git Bash 의 `cmd //c` 가 아니라 PowerShell Start-Process(전체 경로)로 실행한다 ('배치 파일이 아닙니다' 오류 방지).
6. 테스트 중 만든 계정과 data 폴더는 테스트가 끝나면 지운다.
7. 한 번에 한 단계씩 하고, 각 단계의 통과 기준을 확인한 결과를 짧게 보고한다.
8. **NEW** 키트는 커밋된 트리에서 만들고, 태그 전에 zip 안의 bat 가 태그 커밋의 bat 와 바이트 단위로 같은지 확인한다.

## 단계
### 1. 저장소 골격
internet/ (키트 빌더), intranet/ (폐쇄망 배치), docs/ (VERSIONING.md, UPDATE.md, 안내서, prompts, releases), tools/ (테스트 도구),
CHANGELOG.md, README.md, .gitignore, .gitattributes.
.gitignore 에 release/, data/, venv/, models/, packages/, python/, *.zip, .install_dir 를 넣는다.
브랜치: main = 릴리스된 최신, update/<버전> = 업스트림 갱신 작업. 태그 v<Open WebUI 버전>-r<N>.

### 2. 업스트림 결정
https://pypi.org/pypi/open-webui/json 에서 최신 version 과 requires_python 을 읽는다.
지원 Python 범위 안에서 번들할 Python 태그를 고른다 (현재 3.11 -> cp311).

### 3. 키트 빌더 internet/download_packages.bat [버전|latest] [pytag]
- 휠만 받는다:
  pip download "open-webui==VER" pip setuptools wheel --dest packages --platform win_amd64
  --python-version 3.11 --implementation cp --abi cp311 --only-binary=:all:
  (플랫폼을 지정하므로 빌드 PC의 Python 이 32비트여도 된다. 소스 배포본이 있으면 실패해야 한다.)
- 임베딩 모델: huggingface_hub 로 sentence-transformers/all-MiniLM-L6-v2 를 models/ 에
  (cache_dir=models, allow_patterns=['*.json','*.txt','*.md','model.safetensors','1_Pooling/*']).
  호출 전에 `import truststore; truststore.inject_into_ssl()`. 32비트 Python 에서는 hf-xet 휠이 없으니
  huggingface_hub 를 --no-deps 로 설치하고 click httpx httpx2 filelock fsspec packaging pyyaml tqdm
  typing_extensions truststore 를 --only-binary=:all: 로 따로 설치한다.
- tiktoken: cl100k_base.tiktoken 을 https://openaipublic.blob.core.windows.net/encodings/ 에서 받아
  models/tiktoken/<sha1(URL)> 이름으로 저장한다 (sha1 = 9b5ad71b2ce5302211f9c61530b329a4922fc6a4).
- Python 런타임: pip install uv 후
  uv python install cpython-3.11-windows-x86_64-none  (UV_PYTHON_INSTALL_DIR=<키트>/python, UV_PYTHON_BIN_DIR=임시)
  uv 는 호스트 아키텍처를 따르므로 반드시 x86_64 를 명시한다. 만들어진 cpython-3.11-... 정션은 rmdir 로 지운다.
- 키트에 intranet/*.bat, README.md, VERSION.txt(1행 버전, 2행 cp311)를 복사한다.
- zip 은 tar -a -c -f 로 만든다 (Compress-Archive 는 2GB / zip64 문제). SHA256 은 Get-FileHash 로 .sha256 에 쓴다.
- 출력 폴더는 기본 internet/release, 환경변수 OPENWEBUI_KIT_OUT 으로 바꿀 수 있다.
- 결과: <출력>/OpenWebUI_Intranet_<버전>_py311_win64.zip (+ .sha256)

### 4. 폐쇄망 배치 3개 (intranet/)
- install_openwebui.bat: Python 선택 순서 OPENWEBUI_PYTHON -> 키트의 python\cpython-* -> py -3.11-64 -> py -3.12-64 -> python.
  64비트와 3.11/3.12 를 검사하고, 키트의 cp 태그와 맞는지 검사한다. venv 생성 후
  PIP_NO_INDEX=1, pip install --no-index --find-links packages open-webui==VER --log install.log.
  설치 폴더는 기본이 압축 푼 폴더 (OPENWEBUI_INSTALL_DIR 로 변경), .install_dir 에 경로 기록.
  방화벽 규칙은 OPENWEBUI_OPEN_FIREWALL=1 일 때만 추가한다.
- run_openwebui.bat: 포트 사용 여부 검사 후 환경변수 OFFLINE_MODE=true HF_HUB_OFFLINE=1 TRANSFORMERS_OFFLINE=1
  ENABLE_VERSION_UPDATE_CHECK=false ANONYMIZED_TELEMETRY=false DO_NOT_TRACK=true SCARF_NO_ANALYTICS=true PYTHONUTF8=1
  DATA_DIR=<설치>\data SENTENCE_TRANSFORMERS_HOME=<키트>\models TIKTOKEN_CACHE_DIR=<키트>\models\tiktoken
  NO_PROXY=127.0.0.1,localhost,::1 를 설정한다. Ollama(11434)가 없으면 설치돼 있을 때만 시작한다 (curl --noproxy "*").
  기본 바인딩은 127.0.0.1:8080 (OPENWEBUI_HOST=0.0.0.0 으로 공개). data 폴더에서 `open-webui serve` 를 실행한다.
- install_and_run.bat: 이미 설치돼 있으면 설치를 건너뛰고 run 을 호출한다.
- 환경변수 이름은 설치된 open_webui/env.py 와 config.py 를 grep 해서 실제로 존재하는지 확인한다.

### 5. 폐쇄망 시뮬레이션 테스트 (가장 중요)
- 깨끗한 폴더에 zip 을 풀기 전에 .sha256 로 무결성을 확인한다. **NEW** 압축은 E:\ 등의 짧은 경로에 푼다 (Windows 260자 경로 한계).
- tools/closed_net_test.bat <키트 폴더> 로 PATH 를 Windows 기본으로 줄이고 프록시를 막은 채 install_and_run.bat 를 호출한다.
  (bash PATH 를 직접 줄이면 grep/sleep 이 사라지니 하지 말 것)
- 통과 기준 (전부 확인):
  a) 번들 Python 으로 venv 생성, 오프라인 설치 완료, pip show open-webui 가 VER
  b) GET /health 가 {"status":true}
  c) POST /api/v1/auths/signup 이 role=admin
  d) GET /api/models 에 Ollama 모델이 나온다
  e) POST /api/v1/retrieval/process/text 가 status=true (임베딩 모델 동작)
  f) POST /api/chat/completions 로 모델이 응답
  g) TIKTOKEN_CACHE_DIR 로 tiktoken.get_encoding('cl100k_base') 이 프록시 차단 상태에서 동작 (tools/check_tiktoken.py)
  b~f 는 tools/smoke_test.py [포트] 로 확인한다.
- 테스트가 끝나면 **내가 띄운** 서버만 멈추고(PID 로) data 폴더를 지운다.

### 6. 문서
README.md (사용법, 환경변수, 문제 해결), CHANGELOG.md, docs/VERSIONING.md, docs/UPDATE.md, 안내서 HTML(설치, data/DB 관리,
배치 관리, 업그레이드, 저장소 현황, 검증 결과와 한계). 한계(실제 망분리 PC 미검증, Whisper 미포함,
Ollama 별도 반입, 보안 소프트웨어의 파일 삭제 가능성)를 숨기지 말고 적는다.

### 7. 릴리스
- 커밋 -> git tag -a v<VER>-r1 -> git push origin main --tags
- gh release create v<VER>-r1 <zip> <zip>.sha256 <안내서.html> --title v<VER>-r1 --notes-file docs/releases/v<VER>-r1.md
- 확인: gh release view 로 자산 3개를 보고, 자산을 다시 받아 SHA256 이 같은지 비교한다.
- gh 가 안 되면 GitHub 웹의 "Draft a new release" 에서 같은 파일 3개를 올리는 방법을 안내한다.

## 마지막 보고
저장소 주소, 브랜치, 태그, 릴리스 주소, 자산 크기와 SHA256, 각 통과 기준의 결과, 확인하지 못한 것을 정리한다.
