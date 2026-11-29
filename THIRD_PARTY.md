# 함께 들어 있는 라이브러리와 글꼴

`lib/` 폴더에 아래 오픈소스를 그대로(또는 필요한 부분만) 넣어 두었어요. 각 라이선스를 따릅니다.

| 파일 | 프로젝트 | 라이선스 |
|---|---|---|
| `lib/pdf.min.js`, `lib/pdf.worker.min.js`, `lib/wasm/*` | [PDF.js](https://github.com/mozilla/pdf.js) (Mozilla) — wasm 안의 OpenJPEG·qcms 포함 | Apache-2.0 (OpenJPEG: BSD-2-Clause, qcms: MIT) |
| `lib/pdfdata.js` | PDF.js의 한글 CMap(Adobe-Korea1)과 표준 글꼴 데이터 | Adobe CMap 라이선스 (BSD-3-Clause) |
| `lib/standard_fonts/LiberationSans-*.ttf` | [Liberation Fonts](https://github.com/liberationfonts/liberation-fonts) | SIL OFL 1.1 |
| `lib/pdf-lib.min.js` | [pdf-lib](https://github.com/Hopding/pdf-lib) | MIT (일부 Apache-2.0) |
| `lib/jszip.min.js` | [JSZip](https://github.com/Stuk/jszip) (pako 포함) | MIT 또는 GPLv3 중 선택 (여기서는 MIT) |
| `lib/docx.iife.js` | [docx](https://github.com/dolanmiu/docx) | MIT |
| `lib/pptxgen.bundle.js` | [PptxGenJS](https://github.com/gitbrent/PptxGenJS) | MIT |
| `lib/fonts/NotoSansKR-*-sub.ttf` | [Noto Sans KR](https://fonts.google.com/noto/specimen/Noto+Sans+KR) (자주 쓰는 글자만 남긴 부분 글꼴) | SIL OFL 1.1 |

카메라 RAW·TIFF·GIF·ICO·EXIF·ODF·RTF·EPUB·예전 오피스 형식 처리와 둥근 메뉴, 로컬 서버는 이 저장소에서 직접 작성했어요.
