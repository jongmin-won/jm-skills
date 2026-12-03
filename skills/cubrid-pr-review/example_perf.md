# Example: a [성능저하] comment (PR #8855, posted)

Reference for layout and tone: one sentence per line, labeled repro parts, measurement table with method, 원인 that credits the intent first, 제안 with a goal.

````markdown
## [성능저하] `x = 5e0 and x = 6e0` 같은 모순 조건을 미리 거짓으로 판단하지 못해 테이블 전체를 읽습니다

### 문제
결과는 맞습니다.
다만 `x = 5e0 and x = 6e0` 처럼 동시에 참일 수 없는 조건에서 동작이 다릅니다.
- develop: 상수 거짓으로 판정해 스캔 없이 0행을 돌려줍니다.
- PR: 테이블 전체를 순차 스캔한 뒤 0행을 돌려줍니다.

치환으로 만들어진 `cast(5e0 as float) = 6e0` 은 상수끼리의 비교입니다.
그런데 실행 전에 계산해 거짓으로 바꾸지 않고, 행마다 검사하는 조건으로 남습니다.

### 재현
develop 9f39f237d, PR ae6d98d4d, 둘 다 release 빌드, 기본 conf, `csql -S -u dba <db>`
```sql
-- 데이터: FLOAT 컬럼, 인덱스 없음, 100만 행
create table pn (id int primary key, x float);
insert into pn select rownum, rownum % 100 from db_class a, db_class b, db_class c, db_class d limit 1000000;

;plan detail

-- 문제: 동시에 참일 수 없는 조건
select id from pn where x = 5e0 and x = 6e0;
-- develop: plan 없음 (상수 거짓으로 판정, 스캔 안 함), 0행
-- PR:      term[0]: ( cast(5e0 as float))=6e0 (other term)
--          sscan (100만 행 전체 스캔), 0행

-- 같은 원인: 항상 참인 조건의 선택도
select id from pn where x = 1000 and x > 3;
-- develop: 1000>3 (dummy sarg term, sel 1)
-- PR:      ( cast(1000 as float))>3 (other term, sel 0.1), 행마다 평가하고 카디널리티를 낮게 추정
```

### 성능 측정
| 질의 | develop | PR |
|---|---|---|
| `x = 5e0 and x = 6e0` (100만 행, 인덱스 없음) | 0.06 ms (스캔 없음) | 165 ms (전체 스캔) |

측정 방법: 위 테이블에서 같은 질의를 한 csql 세션 (`-S`) 에서 11번 실행하고, 첫 회 (컴파일 포함) 를 뺀 10번의 csql 표시 시간 중앙값입니다. develop, PR 을 번갈아 2회 반복했고 두 번 모두 같은 수준이었습니다.

### 원인
`qo_cast_compare_const ()` 에서 캐시 키 때문에 CAST 를 값으로 미리 계산하지 않도록 한 것은 이해합니다 (`PT_EXPR_INFO_CAST_SHOULD_FOLD` 해제).
그 결과 이 CAST 가 들어간 상수끼리의 비교도 미리 계산되지 않습니다.

develop 이 하던 미리 계산 (`16777217<>16777216` → 참) 은 비교 타입을 무시해서 오답이었습니다.
하지만 CAST 를 먼저 적용한 비교식 전체를 계산하면 FLOAT 의미로 맞게 나옵니다.
- `cast(16777217 as float) <> 16777216` → 거짓
- `cast(5e0 as float) = 6e0` → 거짓
- `cast(1000 as float) > 3` → 참

### 제안
치환 뒤 양쪽이 모두 상수인 비교는, CAST 를 포함해 미리 계산하고 참/거짓으로 바꾸면 어떨까요?
바뀐 결과는 진릿값이라 출력 정밀도와 무관합니다.
그래서 리터럴만 다른 문장이 캐시를 잘못 공유하는 문제는 생기지 않을 것으로 봅니다.
````
