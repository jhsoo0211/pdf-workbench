# PDF 작업대

<p align="center">
  <img src="docs/assets/intro.svg" alt="PDF 작업대 소개 애니메이션" width="100%">
</p>

크기가 제각각인 PDF를 **비율 그대로 한 크기로** 맞추고, 순서를 바꾸고, 쪽 위에 바로 고치고, 문서·표·발표·사진을 **다른 형식으로** 바꾸는 웹 앱이에요.
파일은 인터넷으로 올라가지 않고 **기기 안(브라우저)에서만** 처리돼요.

- 카메라 RAW는 원본 크기로 직접 현상 (소니 ARW처럼 미리보기가 작은 RAW도)
- 윈도우·맥·아이패드 브라우저에서 동작
- 내 PC에서 직접 돌리기: Node.js 하나면 끝 (설치할 패키지 없음)
- 윈도우 로컬 설치판: 바탕화면·탐색기에서 **우클릭 → 빠른 변환** 또는 **Ctrl+Alt+Q** → 마우스 자리에 둥근 메뉴

![크기 통일](docs/media/size-unify.gif)

---

## 동작 영상

기능 이름을 누르면 그 기능 설명으로 가요. 각 설명 아래 **▶ 동작 영상**을 누르면 움짤이 펼쳐져요.
앱 안에서도 **사용법 → 동작 영상 모음**에서 같은 영상을 골라 볼 수 있어요.

| 기능 | 영상에서 보이는 것 | 길이 |
|---|---|---|
| [크기 통일](#v-size-unify) | 크기가 다른 PDF를 한 크기로, 원본↔결과 비교 | 18초 |
| [순서 바꾸기](#v-reorder) | 끌어서 옮기기, 여러 쪽 고르기, 돌리기·복제 | 13초 |
| [편집](#v-edit) | 글자 넣기, 형광펜, 도장 | 19초 |
| [비밀번호](#v-password) | AES-256 잠금, 인쇄·복사 막기 | 12초 |
| [파일 형식 바꾸기](#v-convert) | 여러 파일을 한 번에, zip 저장 | 12초 |
| [사진 · RAW](#v-photo-raw) | RAW → JPG, 촬영 정보, 여러 쪽 TIFF | 13초 |
| [우클릭 → 빠른 변환](#v-rightclick) | 앱 안에서 파일 우클릭 → 둥근 메뉴 → 밀어서 저장 | 14초 |
| [방향 메뉴](#v-radial) | 오른쪽 버튼을 누른 채 방향별 형식 고르기 | 14초 |
| [바탕화면 우클릭](#v-desktop-rightclick) | 탐색기·바탕화면 파일 우클릭 → 빠른 변환 (로컬 설치판) | 15초 |
| [Ctrl+Alt+Q](#v-desktop-hotkey) | 파일을 고르고 단축키 → 마우스 자리에 메뉴 (로컬 설치판) | 15초 |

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

<a id="v-size-unify"></a>
<details>
<summary><b>▶ 동작 영상: 크기 통일</b> (18초)</summary>

<img src="docs/media/size-unify.gif" alt="크기 통일" width="760">

</details>

끌어서 순서 바꾸기(아이패드는 길게 눌러 끌기), Shift·Ctrl로 여러 쪽 고르기, 돌리기·복제·지우기·잘라내기·붙여넣기·홀짝 합치기, 실행 취소.

<a id="v-reorder"></a>
<details>
<summary><b>▶ 동작 영상: 순서 바꾸기</b> (13초)</summary>

<img src="docs/media/reorder.gif" alt="순서 바꾸기" width="760">

</details>

### 2. 편집
| 내용 고치기 | 문서에 반영 | 새 파일로 만들기 |
|---|---|---|
| 글자 넣기 · **원래 글자 고치기** · 형광펜/밑줄/취소선(글자 줄에 맞춤) · 펜(Apple Pencil 필압) · 도형 · 메모 · 서명(서명판) · 도장 · 가리기(완전히 지우기) · 양식 채우기 | 자르기(여백 자동) · 쪽번호 · 머리글/바닥글 · 워터마크 · 문서 정보 | 나누기 · 모아찍기(2~9) · 소책자 · 용량 줄이기 · 흑백 |

고친 내용은 **그려 넣기**(기본) 또는 다른 PDF 프로그램에서 고칠 수 있는 **주석**으로 저장해요.

<a id="v-edit"></a>
<details>
<summary><b>▶ 동작 영상: 편집</b> (19초)</summary>

<img src="docs/media/edit.gif" alt="편집" width="760">

</details>

### 3. 내보내기 · 비밀번호
PDF · PPTX · DOCX · HWPX · PNG · JPG로 저장해요. PDF는 **AES-256 비밀번호**를 걸고 인쇄·복사·고치기를 막을 수 있어요.

<a id="v-password"></a>
<details>
<summary><b>▶ 동작 영상: 비밀번호</b> (12초)</summary>

<img src="docs/media/password.gif" alt="비밀번호" width="760">

</details>

### 4. 파일 형식 바꾸기
| 넣는 파일 | 바꿀 수 있는 형식 |
|---|---|
| PDF | DOCX · PPTX · HWPX · ODT · RTF · EPUB · PNG · JPG · WebP · TIFF · TXT · MD · HTML · CSV |
| 표: XLSX · **XLS** · **ODS** · CSV · TSV · JSON | XLSX · ODS · CSV · TSV · JSON · PDF · DOCX · HWPX · ODT · RTF · HTML · MD |
| 문서: DOCX · **DOC** · **ODT** · **RTF** · HWP · HWPX · TXT · MD · **HTML** · **EPUB** | PDF · DOCX · HWPX · ODT · RTF · EPUB · HTML · MD · TXT |
| 발표: PPTX · **PPT** · **ODP** | PDF · DOCX · HWPX · ODT · RTF · HTML · MD · TXT |
| 사진·그림 (아래) | JPG · PNG · WebP · TIFF · GIF · BMP · ICO · PDF · PPTX · DOCX · HWPX |

여러 파일을 한 번에 바꾸고, 하나씩 또는 zip으로 저장해요. PDF 결과는 정리 탭으로 보내 이어서 작업할 수 있어요.

<a id="v-convert"></a>
<details>
<summary><b>▶ 동작 영상: 파일 형식 바꾸기</b> (12초)</summary>

<img src="docs/media/convert.gif" alt="형식 바꾸기" width="760">

</details>

### 5. 사진 · 카메라 RAW
- **카메라 RAW**: CR2 · CR3 · NEF · NRW · ARW · DNG · RAF · ORF · RW2 · PEF · SRW · ERF · 3FR · IIQ · X3F 등
  **RAW 처리 → 자동**이면 상황에 맞게 골라요.
  - RAW 안에 **원본 크기 JPEG**가 있으면(캐논 등) 그대로 꺼내요. JPG로 바꾸면 **다시 압축하지 않아서** 화질이 그대로예요.
  - **작은 미리보기뿐**이면(소니 ARW는 1616×1080 정도) **센서 데이터를 직접 현상**해서 원본 크기(예: 6000×4000)로 만들어요. 화이트밸런스·색·밝기 곡선은 RAW 안의 카메라 미리보기에 맞춰서 **카메라에서 본 느낌 그대로**예요. 24MP 한 장에 2~3초.
  - 직접 현상하는 저장 방식: 소니 ARW(무압축 · 압축 · 무손실), DNG(무압축 · 무손실 JPEG · 선형), 캐논 CR2. 그 밖의 방식(CR3 · 압축 NEF · RAF 등)은 카메라 미리보기로 만들고 결과 옆에 알려 줘요.
  - **항상 현상** / **카메라 JPEG**로 직접 고를 수도 있어요. 아이패드는 기기 한계 때문에 절반 크기로 현상해요.
  - 방향과 촬영 정보(카메라·렌즈·ISO·셔터·조리개·초점거리·날짜)를 넣어요. 위치(GPS)는 넣지 않아요.
- **TIFF**: 무압축·LZW·Deflate·PackBits, 8/16비트, 흑백·팔레트·CMYK·투명, 타일, 여러 쪽
- **HEIC**(아이폰 사진): 사파리에서 열 수 있어요
- SVG · ICO · GIF · BMP · WebP · AVIF
- 긴 변 줄이기(3840·2560·1920·1280), JPG/WebP 품질

<a id="v-photo-raw"></a>
<details>
<summary><b>▶ 동작 영상: 사진 · RAW</b> (13초)</summary>

<img src="docs/media/photo-raw.gif" alt="사진·RAW" width="760">

</details>

### 6. 방향으로 바로 바꾸기 (둥근 메뉴)
파일을 **우클릭**하면 마우스 자리에 둥근 메뉴가 떠요. 가운데는 미리보기, 둘레는 바꿀 형식이에요. 원하는 쪽으로 쭉 밀면 그 형식으로 바로 바꿔서 저장해요.
**길게 누르거나** 마우스 **오른쪽 버튼을 누른 채** 밀었다 떼도 돼요.

<a id="v-rightclick"></a>
<details>
<summary><b>▶ 동작 영상: 우클릭 → 빠른 변환</b> (14초)</summary>

<img src="docs/media/rightclick.gif" alt="우클릭 빠른 변환" width="760">

</details>
<a id="v-radial"></a>
<details>
<summary><b>▶ 동작 영상: 오른쪽 버튼을 누른 채 방향 고르기</b> (14초)</summary>

<img src="docs/media/radial.gif" alt="방향 메뉴" width="760">

</details>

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
`windows-setup.bat`을 한 번 실행하면(관리자 권한 필요 없음, 내 계정에만 설치):

1. 파일 우클릭 → **빠른 변환 (PDF 작업대)**
   윈도우 11은 **더 많은 옵션 표시** 안에 있어요. `Shift+우클릭`이면 바로 보여요.
2. 또는 탐색기·바탕화면에서 파일을 고르고 **`Ctrl+Alt+Q`**
3. 마우스 자리에 둥근 메뉴 창이 떠요. 원하는 쪽으로 밀면 **원본 옆에 저장**하고 창은 저절로 닫혀요.

<a id="v-desktop-rightclick"></a>
<details>
<summary><b>▶ 동작 영상: 바탕화면 우클릭 → 빠른 변환</b> (15초)</summary>

<img src="docs/media/desktop-rightclick.gif" alt="바탕화면 우클릭" width="760">

</details>
<a id="v-desktop-hotkey"></a>
<details>
<summary><b>▶ 동작 영상: 파일 고르고 Ctrl+Alt+Q</b> (15초)</summary>

<img src="docs/media/desktop-hotkey.gif" alt="단축키" width="760">

</details>

로그인할 때 숨어서 켜지고(단축키 듣기), 시작 메뉴에 **PDF 작업대**가 생겨요.
지우려면 `powershell -ExecutionPolicy Bypass -File windows\uninstall.ps1`.
단축키를 바꾸려면 `windows\install.ps1 -Hotkey Ctrl+Alt+W` 처럼 다시 실행하세요.
단축키를 눌러도 창이 안 뜨면 `%USERPROFILE%\.pdf-workbench\hotkey.log` 에 이유가 남아요(이슈에 붙여 주세요).

> 바탕화면 메뉴는 브라우저 밖의 파일을 다뤄야 해서 **로컬 설치판에서만** 돼요. 창은 엣지(없으면 크롬)로 띄워요.

### 8. 사용법 · 따라 해보기 · 동작 영상
오른쪽 위 **사용법** 버튼을 누르면 실제 화면 스크린샷이 담긴 설명서가 열리고, **화면에서 따라 해보기**를 누르면 진짜 화면 위에서 한 단계씩 안내해요.
설명서의 기능마다 **동작 영상 보기** 버튼이 있고, **동작 영상 모음**에서 영상을 골라 크게 볼 수 있어요.

---

## 어떻게 만들었나요

- 화면 하나(`index.html`)에 모든 기능이 들어 있는 정적 웹 앱이에요. 빌드 단계가 없어요.
- PDF 읽기·그리기는 pdf.js, 쓰기는 pdf-lib, 문서 형식(DOCX·HWPX·ODT·RTF·EPUB·XLSX·예전 DOC/XLS/PPT·RAW·TIFF·GIF·ICO 등)은 직접 작성한 읽기/쓰기 코드예요.
- RAW 현상: 센서 값 풀기(무압축·소니 ARW2·무손실 JPEG) → 미리보기와 자리 맞추기(배율·렌즈 왜곡·이동) → 화이트밸런스·색 행렬·밝기 곡선 맞추기 → Malvar-He-Cutler 디모자이크. 풀어 본 결과가 미리보기와 맞지 않으면 카메라 미리보기를 써요.
- `server.js`는 Node 표준 모듈만 써요. 정적 파일을 건네고, 빠른 변환 창에 파일을 넘기고, 결과를 원본 옆에 저장하는 일만 해요. `127.0.0.1`에서만 열리고, 다른 사이트가 흉내 내거나 브라우저를 통해 몰래 요청하지 못하게 Host·출처·토큰을 확인해요.
- 설정·서명은 claude.ai에서는 계정에, 로컬에서는 브라우저(localStorage)에 저장돼요.

```
index.html          앱 (정리·편집·변환·설명서)
lib/                pdf.js · pdf-lib · JSZip · docx · PptxGenJS · 한글 글꼴(일부 글자만)
guide/              설명서 스크린샷 · 동작 영상(mp4)
server.js           로컬 실행 서버 (+ 빠른 변환 창)
windows/            우클릭 메뉴·단축키·자동 실행 설치/제거 (PowerShell)
docs/media/         README 움짤
```

## 알아 둘 점

- RAW 현상은 **카메라 미리보기에 색을 맞추는 방식**이에요. 노출·화이트밸런스를 손으로 바꾸는 편집기는 아니고, 렌즈 왜곡·주변부 보정과 노이즈 제거는 하지 않아요(그래서 카메라 JPEG보다 화각이 살짝 넓을 수 있어요). 밝은 곳이 하얗게 날아간 부분은 흰색으로 맞춰요.
- HWP는 읽기만 해요. 한글 파일로 저장은 **HWPX**예요. 한글 프로그램에서 한 번 열어 확인해 주세요.
- 예전 DOC·XLS·PPT는 **글자와 표만** 옮겨요(그림·서식 제외). XLS 날짜는 숫자로 보일 수 있어요.
- HEIC는 사파리에서만 열려요. WebP 저장은 사파리에서 안 되고, AVIF 저장은 지원하는 브라우저에서만 보여요.
- OCR(스캔본 글자 인식)은 없어요.
- 윈도우 연동(PowerShell 스크립트)은 윈도우 10/11 기준이에요. 올릴 때마다 GitHub의 윈도우 서버에서 설치 → 우클릭 메뉴 → 빠른 변환 → 단축키 → 제거를 자동으로 해 봐요(**Actions → 윈도우 검사**). 문제가 있으면 이슈로 알려 주세요.

## 사용한 것들

[THIRD_PARTY.md](THIRD_PARTY.md) 참고.
