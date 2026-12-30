# 배포와 모바일 설치

## GitHub Pages 자동 배포

1. GitHub에서 `greatbeats` 계정으로 새 저장소를 만들고 이 폴더의 파일을 `main` 브랜치에 올립니다.
2. 저장소의 **Settings → Pages → Build and deployment**에서 **GitHub Actions**를 선택합니다.
3. `main`에 변경 사항을 push할 때마다 `.github/workflows/deploy.yml`이 자동으로 사이트를 배포합니다. Actions 탭에서 배포 URL과 상태를 확인할 수 있습니다.
4. 앱 업데이트도 같은 방식으로 `main`에 push하면 자동 반영됩니다. PWA 캐시는 새 버전 파일을 받아 갱신합니다.

## 휴대폰에서 앱처럼 사용하기

HTTPS로 배포된 사이트를 모바일 Chrome 또는 Safari에서 열고 브라우저 메뉴의 **홈 화면에 추가**를 선택합니다. 현재 PWA 설정은 앱 셸을 캐시해 재방문 시 오프라인에서도 화면을 열 수 있게 합니다. 학습 기록은 아직 현재 브라우저의 로컬 저장소에 기록됩니다.

## 닉네임 게스트 학습과 여러 기기 동기화

처음에는 닉네임만 정하고 바로 학습할 수 있으며, 기록은 현재 기기에 저장됩니다. 다른 기기에서도 이어 쓰고 싶을 때만 비밀번호 없는 이메일 링크로 계정을 연결합니다.

1. Supabase 프로젝트의 **SQL Editor**에서 `SUPABASE_SETUP.sql` 내용을 실행합니다. 이 테이블은 사용자 본인의 학습 기록만 읽고 쓸 수 있도록 RLS 정책을 사용합니다.
2. Supabase의 **Connect** 화면에서 Project URL과 publishable key(구 프로젝트는 anon key)를 복사해 `supabase-config.js`의 `url`과 `publishableKey`에 넣습니다.
3. Supabase **Authentication → URL Configuration**에서 Site URL을 `https://greatbeats.github.io/nihongo-study/`로 설정하고, 같은 주소를 Redirect URLs에도 추가합니다.
4. 이 변경을 `main`에 push하면 선택형 이메일 연결과 기기 간 학습 기록 동기화가 활성화됩니다.

현재 닉네임은 기기 내 표시 이름이며, 전 사용자 기준 중복 검사는 Supabase 연결 뒤 별도 프로필 테이블로 추가해야 합니다. 비밀 `service_role`/secret key는 브라우저 앱에 넣지 않습니다. 아직 Supabase 설정값이 비어 있으면 이메일 연결은 비활성화되고, 기기 내 학습은 계속 사용할 수 있습니다.
