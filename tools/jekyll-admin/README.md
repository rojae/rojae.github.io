# 로컬 글쓰기 에디터 (jekyll-admin)

이 Mac 에서 브라우저로 글을 쓰는 도구다. GitHub Actions 빌드와 배포는 루트 `Gemfile` 만 쓰므로 이 폴더를 읽지 않는다. `tools/` 는 `_config.yml` 의 `exclude` 에 있어 사이트에도 나가지 않는다.

## 실행

기본 `ruby` 가 시스템 Ruby 2.6 이면 Homebrew Ruby 3.3 을 PATH 앞에 둔다.

```sh
cd ~/Documents/workspace/rojae.github.io
export PATH=/opt/homebrew/opt/ruby@3.3/bin:$PATH
bash tools/admin.sh
```

- 브라우저에서 `http://127.0.0.1:4000/admin` 을 연다. 스크립트가 이 주소를 출력한다.
- 4000 을 다른 곳에서 쓰고 있으면 `bash tools/admin.sh -P 4100` 처럼 포트를 바꾼다.
- 처음 한 번은 `bundle install` 로 jekyll-admin 을 설치한다.
- 127.0.0.1 에만 열린다. 끌 때는 터미널에서 Ctrl-C.
- `--no-watch` 로 띄운다. 에디터가 저장할 때마다 사이트를 직접 다시 만든다(한 번에 4초 안팎). 다른 편집기로 고친 파일은 에디터에서 한 번 저장하거나 서버를 다시 띄워야 화면에 반영된다.

## 글 만들기

1. 왼쪽 Posts, 위쪽 New post.
2. Path 에 `2026-12-21-slug.md` 형식으로 적는다. slug 는 영문 소문자, 숫자, 하이픈. 글 주소가 `/posts/slug/` 가 된다.
3. Title 과 본문을 쓴다. 본문은 마크다운이다.
4. 아래 "push 전에 채울 front matter" 를 New metadata field 로 넣는다.
5. Create. 저장 뒤 View 를 누르면 실제 블로그 화면이 열린다. 일상 글은 홈에 보이지 않고 `/life/` 일상 탭에만 보인다.

## push 전에 채울 front matter

push 하면 CI 가 바뀐 글을 엄격 모드로 검사한다. 아래가 하나라도 빠지면 CI 의 Check posts 가 실패한다(배포는 따로 돌아 사이트는 올라가지만 master CI 가 빨갛게 된다).

키는 New metadata field 를 누른 뒤 왼쪽 칸에 적고 Tab 으로 넘어간다. `date`, `categories`, `tags`, `image` 는 키를 적으면 값 칸 모양이 바뀐다.

| 키 | 값 | 에디터에서 넣는 법 |
|---|---|---|
| `author` | `rojae` | 값 칸에 적는다 |
| `date` | 파일 이름과 같은 날 | 달력과 시계 단추로 고르거나 `Dec 21, 2026 9:00 PM` 형식으로 적는다. `'2026-12-21 21:00:00'` 으로 저장되고 사이트 시간대(서울)로 읽힌다 |
| `categories` | `life` | 값 칸을 누르면 나오는 제안에서 `life` 를 고른다. 반드시 소문자 `life`. `Life` 로 쓰면 일상 탭에 안 나오고 홈에 뜬다 |
| `tags` | 예: `life` | 값 칸에 적고 Enter. 쉼표나 공백을 쳐도 태그가 끊기므로 태그는 한 단어로 쓴다 |
| `image.path` | `/assets/img/posts/<Path 에서 .md 를 뺀 이름>/<파일>` | 키 `image` 를 적고 Tab, 줄 오른쪽 동그란 화살표 단추를 눌러 Convert to Object. 안에 생긴 `New field` 키를 `path` 로 바꾸고 값에 경로를 적는다 |

`image` 를 객체로 바꾸지 않고 값 칸에 바로 경로를 적으면 `image: "/assets/..."` 로 저장된다. 블로그 화면에는 나오지만 검사기는 `image.path` 를 찾으므로 CI 에서 실패한다.

이미지 파일은 먼저 Finder 에서 `assets/img/posts/<Path 에서 .md 를 뺀 이름>/` 폴더를 만들고 넣는다. 에디터 Static Files 화면은 열려 있는 폴더에만 올릴 수 있고 새 폴더는 만들지 못한다. Static Files 로 올리기는 아직 시험하지 않았다.

어투 규칙: 기본은 반말 회고체다. 본문에 `습니다`, `합니다`, `입니다`, `하세요`, `보세요`, `됩니다` 가 있으면 실패한다. 존댓말로 쓴 글이면 본문 맨 첫 줄에 아래 한 줄을 넣는다. 프로덕션 HTML 에서는 지워진다.

```html
<!-- post-check: tone=polite -->
```

front matter 안에 YAML 주석으로 넣어도 검사기는 인정한다. 다만 에디터로 그 글을 다시 저장하면 front matter 를 새로 써서 주석이 지워진다. 에디터로 고칠 글은 본문 첫 줄에 넣는다.

에디터는 목록을 `categories:` 다음 줄에 `- life` 로, 경로는 따옴표로 감싸 저장한다. 검사기는 이 두 형식도 값으로 읽는다.

## push 전에 돌릴 검사

저장소 루트에서 실행한다.

```sh
python3 tools/post-check.py --strict _posts/2026-12-21-slug.md
python3 tools/post-check.py --changed
```

첫 줄은 글 한 편, 둘째 줄은 마지막 커밋과 작업 트리에서 바뀐 글 전부를 CI 와 같은 엄격 모드로 검사한다. 종료 코드가 0 이고 FAIL 이 없으면 push 해도 된다. 올릴 때는 지금처럼 push-review 를 쓴다.

## 알아둘 것

- 쓰는 중인 글은 커밋하지 않으면 공개되지 않는다. 저장소가 공개라서 커밋하면 `published: false` 여도 GitHub 에서 원문이 보인다.
- 글을 지운 직후 목록이 "No documents found." 로 비어 보이면 새로고침한다. 다른 글은 그대로 있다.
- 커밋하지 않은 글을 Delete 로 지우면 되살릴 수 없다. 커밋된 글은 git 으로 되살릴 수 있다.
- Pages, Data Files, Configuration 메뉴는 `_config.yml` 의 `jekyll_admin.hidden_links` 로 숨겨 두었다. 사이트 설정은 파일을 직접 고친다.
