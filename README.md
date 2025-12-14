# Open WebUI 폐쇄망(오프라인) 설치 자동화

Windows 폐쇄망(인터넷 차단) 환경에서 **Open WebUI를 100% 오프라인으로 설치·실행**하기 위한 배치 스크립트/문서 모음입니다.

## 빠른 시작

### 1) 온라인 PC: 패키지 번들 생성

```bat
cd internet
download_packages.bat
```

특정 버전으로 고정(선택):

```bat
cd internet
set OPENWEBUI_VERSION=0.6.0
download_packages.bat
```

생성물:
- `internet/openwebui_packages/` (휠/소스 패키지 캐시)
- `internet/openwebui_intranet_package_YYYYMMDD_HHMMSS.zip` (폐쇄망 전달용 ZIP)

### 2) 폐쇄망 PC: 설치

온라인 PC에서 만든 ZIP(또는 `openwebui_packages/` 폴더)과 `intranet/` 폴더를 폐쇄망 PC로 복사한 뒤 실행합니다.

```bat
intranet\install_openwebui.bat
```

패키지 폴더/ZIP을 직접 지정(선택):

```bat
intranet\install_openwebui.bat "D:\path\to\openwebui_packages"
intranet\install_openwebui.bat "D:\path\to\openwebui_intranet_package_*.zip"
```

### 3) 폐쇄망 PC: 실행

```bat
intranet\run_openwebui.bat
```

포트 변경(선택):

```bat
intranet\run_openwebui.bat "" 9000
```

또는 환경변수로 지정:

```bat
set OPENWEBUI_PORT=9000
intranet\run_openwebui.bat
```

접속: `http://localhost:<PORT>` (기본 8080)

## 주요 폴더

- `internet/`: 온라인(인터넷 가능) PC에서 `pip download`로 패키지 번들 생성
- `intranet/`: 폐쇄망 PC에서 ZIP/폴더를 기반으로 오프라인 설치 및 실행
- `docs/`: 사용 가이드/개선 보고서 등 문서
- `Archive/`: 과거/실험 버전(현재 권장 흐름 아님)

## 중요한 제약/주의사항

- **Python 버전 일치**: 온라인 PC에서 다운로드된 wheel의 `cpXXX` 태그(cp312 등)와 폐쇄망 PC의 Python 메이저/마이너가 일치해야 설치가 안정적입니다.
- **64bit Python 권장/필수**: Windows `win_amd64` wheel 기반 설치를 전제로 합니다.
- **오프라인 강제 설치**: `intranet/install_openwebui.bat`는 `--no-index --find-links`로 로컬 패키지만 사용합니다.
- **문서 인코딩**: Markdown은 UTF-8 기준입니다(PowerShell에서 깨지면 `Get-Content -Encoding UTF8 <file>`).

## 문서 링크

- `docs/usage_guide.md`: 단계별 사용 가이드
- `internet/README.md`: 온라인 준비 상세
- `intranet/README.md`: 오프라인 설치/실행 상세
- `docs/reports/improvement_report.md`: 개선 사항/운영 권장사항
- `docs/README_legacy.md`: 레거시(pip-style) 문서(Archive 흐름 포함)

