# PDF 작업대

크기가 제각각인 PDF를 **비율 그대로 한 크기로** 맞추고, 순서를 바꾸고, 쪽 위에 바로 고치고, 문서·표·발표·사진을 **다른 형식으로** 바꾸는 웹 앱이에요.
파일은 인터넷으로 올라가지 않고 **기기 안(브라우저)에서만** 처리돼요.

- 윈도우·맥·아이패드 브라우저에서 동작
- 내 PC에서 직접 돌리기: Node.js 하나면 끝 (설치할 패키지 없음)
- 윈도우 로컬 설치판: 바탕화면·탐색기에서 **우클릭 → 빠른 변환** 또는 **Ctrl+Alt+Q** → 마우스 자리에 둥근 메뉴

![크기 통일](docs/media/size-unify.gif)

---

## 빠르게 시작하기

| 방법 | 하는 법 |
|---|---|
| 내 PC에서 (윈도우) | [Node.js](https://nodejs.org) 18 이상 설치 → 이 저장소를 받아 풀고 **`start.bat`** 두 번 클릭 |
| 내 PC에서 (맥·리눅스) | `node server.js` (맥은 `start.command` 두 번 클릭) |
| 바탕화면 빠른 변환까지 (윈도우) | **`windows-setup.bat`** 한 번 실행 |
| claude.ai에서 | 아티팩트 링크로 열기 (Claude 데스크톱 앱에서는 **앱으로 설치** 가능) |

서버를 켜면 `http://127.0.0.1:4173` 이 열려요. 이 주소는 **이 PC 안에서만** 열려요.

```bash
git clone https://github.com/jhsoo0211/pdf-workbench.git
cd pdf-workbench
node server.js            # 브라우저가 열려요
node server.js --no-open  # 서버만
node server.js --port 4180
```

---

## 기능

### 1. 크기 통일 · 정리
크기가 다른 발표자료(미리캔버스 PDF, PPTX 내보내기 등)를 넣으면 **가장 많이 쓰인 크기**를 기준으로 맞춰요. 비율은 그대로 두고 남는 곳은 배경색으로 채우거나(전체가 보이게), 가장자리를 살짝 잘라 꽉 채워요(빈틈 없이).

- 기준 크기: 자동(가장 많이·첫 쪽·가장 큰) · 16:9 / 4:3 / 16:10 슬라이드 · A4 · A3 · B5 · Letter · 직접 입력
- 방향 자동/고정, 9칸 기준점, 여백, 배경색, 작은 쪽 키우기, 고른 쪽에만 적용, 작업 프리셋
- 원본 ↔ 결과 미리보기, 빨간 재단 표시로 바뀔 쪽 한눈에

![순서 바꾸기](docs/media/reorder.gif)

끌어서 순서 바꾸기(아이패드는 길게 눌러 끌기), Shift·Ctrl로 여러 쪽 고르기, 돌리기·복제·지우기·잘라내기·붙여넣기·홀짝 합치기, 실행 취소.

### 2. 편집
![편집](docs/media/edit.gif)

| 내용 고치기 | 문서에 반영 | 새 파일로 만들기 |
|---|---|---|
| 글자 넣기 · **원래 글자 고치기** · 형광펜/밑줄/취소선(글자 줄에 맞춤) · 펜(Apple Pencil 필압) · 도형 · 메모 · 서명(서명판) · 도장 · 가리기(완전히 지우기) · 양식 채우기 | 자르기(여백 자동) · 쪽번호 · 머리글/바닥글 · 워터마크 · 문서 정보 | 나누기 · 모아찍기(2~9) · 소책자 · 용량 줄이기 · 흑백 |

고친 내용은 **그려 넣기**(기본) 또는 다른 PDF 프로그램에서 고칠 수 있는 **주석**으로 저장해요.

### 3. 내보내기 · 비밀번호
PDF · PPTX · DOCX · HWPX · PNG · JPG로 저장해요. PDF는 **AES-256 비밀번호**를 걸고 인쇄·복사·고치기를 막을 수 있어요.

![비밀번호](docs/media/password.gif)

### 4. 파일 형식 바꾸기
![형식 바꾸기](docs/media/convert.gif)

| 넣는 파일 | 바꿀 수 있는 형식 |
|---|---|
| PDF | DOCX · PPTX · HWPX · ODT · RTF · EPUB · PNG · JPG · WebP · TIFF · TXT · MD · HTML · CSV |
| 표: XLSX · **XLS** · **ODS** · CSV · TSV · JSON | XLSX · ODS · CSV · TSV · JSON · PDF · DOCX · HWPX · ODT · RTF · HTML · MD |
| 문서: DOCX · **DOC** · **ODT** · **RTF** · HWP · HWPX · TXT · MD · **HTML** · **EPUB** | PDF · DOCX · HWPX · ODT · RTF · EPUB · HTML · MD · TXT |
| 발표: PPTX · **PPT** · **ODP** | PDF · DOCX · HWPX · ODT · RTF · HTML · MD · TXT |
| 사진·그림 (아래) | JPG · PNG · WebP · TIFF · GIF · BMP · ICO · PDF · PPTX · DOCX · HWPX |

여러 파일을 한 번에 바꾸고, 하나씩 또는 zip으로 저장해요. PDF 결과는 정리 탭으로 보내 이어서 작업할 수 있어요.

### 5. 사진 · 카메라 RAW
![사진·RAW](docs/media/photo-raw.gif)

- **카메라 RAW**: CR2 · CR3 · NEF · NRW · ARW · DNG · RAF · ORF · RW2 · PEF · SRW · ERF · 3FR · IIQ · X3F 등
  카메라가 RAW 안에 넣어 둔 **원본 크기 JPEG**를 꺼내요. JPG로 바꾸면 **다시 압축하지 않아서** 화질이 그대로이고, 방향과 촬영 정보(카메라·렌즈·ISO·셔터·조리개·초점거리·날짜)를 넣어요. 위치(GPS)는 넣지 않아요.
- **TIFF**: 무압축·LZW·Deflate·PackBits, 8/16비트, 흑백·팔레트·CMYK·투명, 타일, 여러 쪽
- **HEIC**(아이폰 사진): 사파리에서 열 수 있어요
- SVG · ICO · GIF · BMP · WebP · AVIF
- 긴 변 줄이기(3840·2560·1920·1280), JPG/WebP 품질

### 6. 방향으로 바로 바꾸기 (둥근 메뉴)
![방향 메뉴](docs/media/radial.gif)

파일을 **길게 누르거나**, 마우스 **오른쪽 버튼을 누른 채** 원하는 형식 쪽으로 밀었다 떼면 그 형식으로 바로 바꿔서 저장해요.
파일을 끌어 오면 화면 아래에 뜨는 **둥근 과녁**에 놓아도 되고, 키보드는 `스페이스 → 방향키 → Enter`예요.

| 방향 | PDF | 사진 | RAW | 표 | 문서 |
|---|---|---|---|---|---|
| → | DOCX | JPG | JPG | XLSX | PDF |
| ↑ | HWPX | PDF | PDF | PDF | HWPX |
| ← | JPG | PNG | PNG | CSV | TXT |
| ↓ | PPTX | WebP | WebP | ODS | DOCX |
| 대각선 | PNG · TXT · ODT · TIFF | ICO · GIF · TIFF · BMP | TIFF | JSON · HTML · TSV | HTML · EPUB · ODT · MD |

방향마다 형식은 **방향 설정**에서 바꿀 수 있어요.

### 7. 윈도우 바탕화면에서 바로 (로컬 설치판)
![바탕화면 빠른 변환](docs/media/desktop-quick.gif)

`windows-setup.bat`을 한 번 실행하면(관리자 권한 필요 없음, 내 계정에만 설치):

1. 파일 우클릭 → **빠른 변환 (PDF 작업대)**
   윈도우 11은 **더 많은 옵션 표시** 안에 있어요. `Shift+우클릭`이면 바로 보여요.
2. 또는 탐색기·바탕화면에서 파일을 고르고 **`Ctrl+Alt+Q`**
3. 마우스 자리에 둥근 메뉴 창이 떠요. 원하는 쪽으로 밀면 **원본 옆에 저장**하고 창은 저절로 닫혀요.

로그인할 때 숨어서 켜지고(단축키 듣기), 시작 메뉴에 **PDF 작업대**가 생겨요.
지우려면 `powershell -ExecutionPolicy Bypass -File windows\uninstall.ps1`.
단축키를 바꾸려면 `windows\install.ps1 -Hotkey Ctrl+Alt+W` 처럼 다시 실행하세요.

> 바탕화면 메뉴는 브라우저 밖의 파일을 다뤄야 해서 **로컬 설치판에서만** 돼요. 창은 엣지(없으면 크롬)로 띄워요.

### 8. 사용법 · 따라 해보기
오른쪽 위 **사용법** 버튼을 누르면 실제 화면 스크린샷이 담긴 설명서가 열리고, **화면에서 따라 해보기**를 누르면 진짜 화면 위에서 한 단계씩 안내해요.

---

## 어떻게 만들었나요

- 화면 하나(`index.html`)에 모든 기능이 들어 있는 정적 웹 앱이에요. 빌드 단계가 없어요.
- PDF 읽기·그리기는 pdf.js, 쓰기는 pdf-lib, 문서 형식(DOCX·HWPX·ODT·RTF·EPUB·XLSX·예전 DOC/XLS/PPT·RAW·TIFF·GIF·ICO 등)은 직접 작성한 읽기/쓰기 코드예요.
- `server.js`는 Node 표준 모듈만 써요. 정적 파일을 건네고, 빠른 변환 창에 파일을 넘기고, 결과를 원본 옆에 저장하는 일만 해요. `127.0.0.1`에서만 열리고, 다른 사이트가 흉내 내지 못하게 Host와 토큰을 확인해요.
- 설정·서명은 claude.ai에서는 계정에, 로컬에서는 브라우저(localStorage)에 저장돼요.

```
index.html          앱 (정리·편집·변환·설명서)
lib/                pdf.js · pdf-lib · JSZip · docx · PptxGenJS · 한글 글꼴(일부 글자만)
guide/              설명서 스크린샷
server.js           로컬 실행 서버 (+ 빠른 변환 창)
windows/            우클릭 메뉴·단축키·자동 실행 설치/제거 (PowerShell)
docs/media/         README 움짤
```

## 알아 둘 점

- **RAW 현상은 하지 않아요.** RAW 안의 JPEG를 쓰므로 색은 카메라 JPEG와 같아요. 미리보기가 작게 들어 있는 기종(일부 DNG 등)은 결과 옆에 알려 줘요.
- HWP는 읽기만 해요. 한글 파일로 저장은 **HWPX**예요. 한글 프로그램에서 한 번 열어 확인해 주세요.
- 예전 DOC·XLS·PPT는 **글자와 표만** 옮겨요(그림·서식 제외). XLS 날짜는 숫자로 보일 수 있어요.
- HEIC는 사파리에서만 열려요. WebP 저장은 사파리에서 안 되고, AVIF 저장은 지원하는 브라우저에서만 보여요.
- OCR(스캔본 글자 인식)은 없어요.
- 윈도우 연동(PowerShell 스크립트)은 윈도우 10/11 기준으로 작성했어요. 문제가 있으면 이슈로 알려 주세요.

## 사용한 것들

[THIRD_PARTY.md](THIRD_PARTY.md) 참고.
