# codb6-1
코디세이 도구 6-1

## 프로젝트 소개

회원, 영화, 예매, 결제 정보를 관리하는 영화 예매 시스템의 데이터베이스입니다. SQLite로 테이블을 설계하고, 데이터를 넣고, SQL로 조회·집계·수정했습니다.

## 파일 구성

| 파일 | 내용 |
|---|---|
| [schema.sql](schema.sql) | 테이블 4개 생성 |
| [data.sql](data.sql) | 연습용 데이터 입력 (모두 가상의 데이터) |
| [queries.sql](queries.sql) | 쿼리 15개 |
| [bonus.sql](bonus.sql) | 보너스 쿼리 5개 |
| [results/](results/) | 쿼리 실행 결과 캡처 |
| [ERD.md](ERD.md) | 테이블 관계도 |
| [NOTE.md](NOTE.md) | 공부하면서 정리한 내용 |
| movie.db | 위 SQL을 실행한 DB 파일 |

## 테이블 설계

```mermaid
erDiagram
    member ||--o{ reservation : "예매한다"
    movie ||--o{ reservation : "예매된다"
    reservation ||--o| payment : "결제된다"

    member {
        INTEGER id PK
        TEXT name
        TEXT phone UK
    }
    movie {
        INTEGER id PK
        TEXT title
        TEXT release_date
    }
    reservation {
        INTEGER id PK
        INTEGER member_id FK
        INTEGER movie_id FK
        TEXT reserved_at
        TEXT screening_at
        TEXT seat
    }
    payment {
        INTEGER id PK
        INTEGER reservation_id FK, UK
        TEXT paid_at
        INTEGER amount
        TEXT method
        TEXT status
    }
```

| 테이블 | 역할 | 관계 |
|---|---|---|
| member | 회원 | 회원 1 : N 예매 |
| movie | 영화 | 영화 1 : N 예매 |
| reservation | 예매 | 회원과 영화를 연결 |
| payment | 결제 | 예매 1 : 1 결제 (결제 전인 예매도 있음) |

## 설계 가정과 이유

- 상영관은 1개이고, 예매 1건은 좌석 1개입니다.
- 상영 테이블은 단순하게 만들기 위해 생략하고, 상영 시각을 예매에 저장했습니다.
- 전화번호는 맨 앞의 0이 사라지지 않도록 TEXT로 저장했습니다.
- SQLite에는 날짜 전용 타입이 없어 날짜도 TEXT로 저장하고, `YYYY-MM-DD` 형식으로 통일했습니다.
- `payment.reservation_id`에 UNIQUE를 걸어 예매 1건에 결제가 여러 건 들어가지 않게 했습니다.

## 실행 방법

VS Code의 SQLite3 Editor 확장을 사용했습니다. 새 DB 파일에서 아래 순서로 실행합니다.

1. `schema.sql`
2. `data.sql`
3. `queries.sql`
4. `bonus.sql`

- DB에 연결할 때마다 `PRAGMA foreign_keys = ON;`을 먼저 실행해야 FK가 검사됩니다.
- `queries.sql`의 13~15번은 DB를 변경하므로 번호 순서대로 한 번만 실행합니다.
- 제출한 `movie.db`는 모든 쿼리를 실행한 상태입니다. 14번에서 예매 1건을 삭제해 예매가 14건입니다.

## 쿼리 목록과 결과

| 번호 | 확인하는 내용 | 사용한 문법 | 결과 |
|---|---|---|---|
| 1 | 2026년 12월 1일 이후 개봉한 영화 | WHERE | [보기](results/01_where.png) |
| 2 | 최신 개봉일 순 영화 목록 | ORDER BY | [보기](results/02_order_by.png) |
| 3 | 가장 최근에 한 예매 5건 | LIMIT | [보기](results/03_limit.png) |
| 4 | 카드로 결제하고 완료된 결제 | WHERE, AND | [보기](results/04_where_and.png) |
| 5 | 예매마다 예매한 회원 이름 | INNER JOIN | [보기](results/05_inner_join.png) |
| 6 | 누가 어떤 영화를 언제 보는지 | INNER JOIN 2번 | [보기](results/06_inner_join_3tables.png) |
| 7 | 예매한 적 없는 회원 | LEFT JOIN | [보기](results/07_left_join_member.png) |
| 8 | 결제하지 않은 예매 | LEFT JOIN | [보기](results/08_left_join_payment.png) |
| 9 | 영화별 예매 건수 | COUNT, GROUP BY | [보기](results/09_count.png) |
| 10 | 결제 수단별 매출 합계 | SUM, GROUP BY | [보기](results/10_sum.png) |
| 11 | 결제 수단별 평균 결제 금액 | AVG, GROUP BY | [보기](results/11_avg.png) |
| 12 | 전체 평균보다 비싼 결제 | 서브쿼리 | [보기](results/12_subquery.png) |
| 13 | 1번 예매의 좌석 변경 | UPDATE | [전](results/13_update_before.png) / [후](results/13_update_after.png) |
| 14 | 결제하지 않은 15번 예매 삭제 | DELETE | [전](results/14_delete_before.png) / [후](results/14_delete_after.png) |
| 15 | 예매의 회원 번호에 인덱스 생성 | CREATE INDEX | [보기](results/15_index.png) |

인덱스는 회원별 예매를 찾거나 회원과 조인할 때 `member_id`를 자주 사용하기 때문에 적용했습니다.

## 보너스

### JOIN과 서브쿼리 비교

"예매한 적 있는 회원"을 두 방식으로 조회했고, 결과는 10명으로 같았습니다.

| 방식 | 특징 | 결과 |
|---|---|---|
| JOIN | 예매 1건마다 1행이 나와서 `DISTINCT`로 중복을 없애야 함. 두 테이블의 컬럼을 함께 보여줄 때 적합 | [보기](results/bonus_01_join.png) |
| 서브쿼리 (IN) | 예매 목록에 있는지만 검사해서 중복이 없음. 있는지 여부만 확인할 때 읽기 쉬움 | [보기](results/bonus_02_subquery.png) |

### 핵심 지표 3개

| 지표 | 값 | 결과 |
|---|---|---|
| 총매출 (취소 제외) | 144,000원 | [보기](results/bonus_03_total_sales.png) |
| 결제 취소율 | 15.4% | [보기](results/bonus_04_cancel_rate.png) |
| 예매 회원 1인당 평균 예매 건수 | 1.4건 | [보기](results/bonus_05_reservations_per_member.png) |

### FK 에러 기록

없는 회원(80번)으로 예매를 넣어 FK가 막는지 확인했습니다.

```sql
INSERT INTO reservation (id, member_id, movie_id, reserved_at, screening_at, seat)
VALUES (16, 80, 8, '2026-12-08 17:20', '2026-12-10 14:00', 'D3');
```

- 결과: `FOREIGN KEY constraint failed`
- 원인: `member` 테이블에 id가 80인 회원이 없음
- 해결: 있는 회원 번호를 쓰거나, 회원을 먼저 추가한 뒤 예매를 넣기

## 배운 점

- FK는 넣으려는 값이 부모 테이블에 실제로 있는지 검사합니다. 그래서 테이블과 데이터는 부모부터 만들어야 합니다.
- INNER JOIN은 짝이 있는 행만 보여주고, LEFT JOIN은 짝이 없는 왼쪽 행도 보여줍니다. 예매한 적 없는 회원은 LEFT JOIN으로 찾을 수 있었습니다.
- UPDATE와 DELETE는 WHERE를 빼면 모든 행이 바뀝니다. 실행 전에 같은 조건으로 SELECT해서 대상을 확인하면 안전합니다.
- 문법 에러는 문장을 잘못 써서 실행하지 못한 것이고, FK 에러는 문장은 맞지만 데이터가 규칙을 어겨 거부된 것입니다.
