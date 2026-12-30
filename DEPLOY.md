# 배포와 모바일 설치

## GitHub Pages 자동 배포

1. GitHub에서 `greatbeats` 계정으로 새 저장소를 만들고 이 폴더의 파일을 `main` 브랜치에 올립니다.
2. 저장소의 **Settings → Pages → Build and deployment**에서 **GitHub Actions**를 선택합니다.
3. `main`에 변경 사항을 push할 때마다 `.github/workflows/deploy.yml`이 자동으로 사이트를 배포합니다. Actions 탭에서 배포 URL과 상태를 확인할 수 있습니다.
4. 앱 업데이트도 같은 방식으로 `main`에 push하면 자동 반영됩니다. PWA 캐시는 새 버전 파일을 받아 갱신합니다.

## 휴대폰에서 앱처럼 사용하기

HTTPS로 배포된 사이트를 모바일 Chrome 또는 Safari에서 열고 브라우저 메뉴의 **홈 화면에 추가**를 선택합니다. 현재 PWA 설정은 앱 셸을 캐시해 재방문 시 오프라인에서도 화면을 열 수 있게 합니다. 학습 기록은 아직 현재 브라우저의 로컬 저장소에 기록됩니다.

## 여러 기기 간 계정 동기화

동기화는 Supabase 프로젝트가 있어야 활성화할 수 있습니다. 프로젝트 URL과 공개 anon key를 준비한 뒤 인증과 사용자별 저장 테이블/RLS를 연결해야 합니다. 비밀 service-role key는 브라우저 앱에 넣지 않습니다. 현재 앱은 계정 동기화를 연결하지 않았으며, 로컬 기록을 유지합니다.
