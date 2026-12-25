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

선 끝의 기호는 상대 쪽이 몇 건까지 연결되는지 나타냅니다.

| 기호 | 뜻 |
|---|---|
| 세로선 2개 | 정확히 1건 |
| 동그라미 + 세로선 | 0건 또는 1건 |
| 동그라미 + 갈라진 선 | 0건 이상 |

예매와 결제는 1:1이지만, 결제하지 않은 예매도 있을 수 있어서 결제 쪽이 "0건 또는 1건"입니다.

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

## 쿼리와 실행 결과

### 기본 조회

#### 1. 2026년 12월 1일 이후 개봉한 영화 확인 (WHERE)

개봉일이 2026-12-01과 같거나 늦은 영화만 남깁니다. 날짜 형식을 통일해서 글자로 저장해도 비교할 수 있습니다.

```sql
SELECT title, release_date
FROM movie
WHERE release_date >= '2026-12-01';
```

![1번 실행 결과](results/01_where.png)

#### 2. 영화를 최신 개봉일 순으로 확인 (ORDER BY)

`DESC`는 큰 값부터 정렬하므로 최신 영화가 먼저 나옵니다.

```sql
SELECT title, release_date
FROM movie
ORDER BY release_date DESC;
```

![2번 실행 결과](results/02_order_by.png)

#### 3. 가장 최근에 한 예매 5건 확인 (LIMIT)

예매 시각을 최신순으로 정렬한 뒤 위에서 5건만 가져옵니다.

```sql
SELECT id, member_id, reserved_at
FROM reservation
ORDER BY reserved_at DESC
LIMIT 5;
```

![3번 실행 결과](results/03_limit.png)

#### 4. 카드로 결제하고 완료된 결제 확인 (WHERE + AND)

`AND`로 두 조건을 모두 만족하는 결제만 남깁니다.

```sql
SELECT id, paid_at, amount
FROM payment
WHERE method = '카드' AND status = '완료';
```

![4번 실행 결과](results/04_where_and.png)

### 조인

#### 5. 예매마다 예매한 회원 이름 확인 (INNER JOIN)

예매에는 회원 번호만 있어서, 회원 테이블과 연결해 이름을 가져옵니다.

```sql
SELECT reservation.id, member.name, reservation.seat
FROM reservation
INNER JOIN member ON reservation.member_id = member.id;
```

![5번 실행 결과](results/05_inner_join.png)

#### 6. 누가 어떤 영화를 언제 보는지 확인 (INNER JOIN 2번)

예매를 가운데 두고 회원과 영화를 각각 연결합니다.

```sql
SELECT member.name, movie.title, reservation.screening_at
FROM reservation
INNER JOIN member ON reservation.member_id = member.id
INNER JOIN movie ON reservation.movie_id = movie.id;
```

![6번 실행 결과](results/06_inner_join_3tables.png)

#### 7. 예매한 적 없는 회원 확인 (LEFT JOIN)

회원을 모두 남긴 뒤, 예매 쪽이 비어 있는(NULL) 회원만 고릅니다.

```sql
SELECT member.id, member.name
FROM member
LEFT JOIN reservation ON member.id = reservation.member_id
WHERE reservation.id IS NULL;
```

![7번 실행 결과](results/07_left_join_member.png)

#### 8. 결제하지 않은 예매 확인 (LEFT JOIN)

예매를 모두 남긴 뒤, 결제 쪽이 비어 있는(NULL) 예매만 고릅니다.

```sql
SELECT reservation.id, reservation.reserved_at
FROM reservation
LEFT JOIN payment ON reservation.id = payment.reservation_id
WHERE payment.id IS NULL;
```

![8번 실행 결과](results/08_left_join_payment.png)

### 집계

#### 9. 영화별 예매 건수 확인 (COUNT + GROUP BY)

같은 영화의 예매를 한 묶음으로 만들고 건수를 셉니다. INNER JOIN이라 예매가 없는 영화 2편은 나오지 않습니다.

```sql
SELECT movie.title, COUNT(*) AS reservation_count
FROM reservation
INNER JOIN movie ON reservation.movie_id = movie.id
GROUP BY movie.id, movie.title;
```

![9번 실행 결과](results/09_count.png)

#### 10. 결제 수단별 매출 합계 확인, 취소 제외 (SUM + GROUP BY)

완료된 결제만 남기고, 결제 수단별로 금액을 더합니다.

```sql
SELECT method, SUM(amount) AS total_amount
FROM payment
WHERE status = '완료'
GROUP BY method;
```

![10번 실행 결과](results/10_sum.png)

#### 11. 결제 수단별 평균 결제 금액 확인, 취소 제외 (AVG + GROUP BY)

완료된 결제만 남기고, 결제 수단별로 금액의 평균을 구합니다.

```sql
SELECT method, AVG(amount) AS average_amount
FROM payment
WHERE status = '완료'
GROUP BY method;
```

![11번 실행 결과](results/11_avg.png)

### 서브쿼리

#### 12. 전체 평균보다 비싼 결제 확인 (서브쿼리)

괄호 안에서 전체 평균을 먼저 구하고, 그보다 비싼 결제만 남깁니다.

```sql
SELECT id, amount, method
FROM payment
WHERE amount > (SELECT AVG(amount) FROM payment);
```

![12번 실행 결과](results/12_subquery.png)

### 수정과 삭제

#### 13. 1번 예매의 좌석을 A1에서 A3으로 변경 (UPDATE)

`WHERE`로 1번 예매만 골라 좌석을 바꿉니다.

```sql
UPDATE reservation
SET seat = 'A3'
WHERE id = 1;
```

실행 전

![13번 실행 전](results/13_update_before.png)

실행 후

![13번 실행 후](results/13_update_after.png)

#### 14. 결제하지 않은 15번 예매 삭제 (DELETE)

`WHERE`로 15번 예매만 골라 삭제합니다. 결제가 없는 예매라 FK에 막히지 않습니다.

```sql
DELETE FROM reservation
WHERE id = 15;
```

실행 전

![14번 실행 전](results/14_delete_before.png)

실행 후 (삭제되어 0행)

![14번 실행 후](results/14_delete_after.png)

### 인덱스

#### 15. 예매의 회원 번호에 인덱스 만들기 (CREATE INDEX)

회원별 예매를 찾거나 회원과 조인할 때 `member_id`를 자주 사용하기 때문에 적용했습니다. 결과는 인덱스가 만들어졌는지 조회한 화면입니다.

```sql
CREATE INDEX idx_reservation_member_id
ON reservation(member_id);
```

![15번 실행 결과](results/15_index.png)

## 보너스

### JOIN과 서브쿼리 비교

"예매한 적 있는 회원"을 두 방식으로 조회했고, 결과는 10명으로 같았습니다. 두 테이블의 컬럼을 함께 보여줄 때는 JOIN이, 있는지 여부만 확인할 때는 서브쿼리가 적합합니다.

#### JOIN 방식

예매 1건마다 1행이 나오므로 `DISTINCT`로 중복된 회원을 없앱니다.

```sql
SELECT DISTINCT member.id, member.name
FROM member
INNER JOIN reservation ON member.id = reservation.member_id
ORDER BY member.id;
```

![JOIN 방식 결과](results/bonus_01_join.png)

#### 서브쿼리 방식

회원 번호가 예매 목록에 있는지만 검사해서 중복이 생기지 않습니다.

```sql
SELECT id, name
FROM member
WHERE id IN (SELECT member_id FROM reservation)
ORDER BY id;
```

![서브쿼리 방식 결과](results/bonus_02_subquery.png)

### 핵심 지표 3개

#### 총매출: 144,000원

취소를 제외하고 완료된 결제 금액만 더합니다.

```sql
SELECT SUM(amount) AS total_sales
FROM payment
WHERE status = '완료';
```

![총매출: 144,000원 결과](results/bonus_03_total_sales.png)

#### 결제 취소율: 15.4%

취소된 결제 수를 전체 결제 수로 나눕니다. 소수점이 버려지지 않도록 `100.0`을 곱합니다.

```sql
SELECT ROUND(100.0 * SUM(CASE WHEN status = '취소' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancel_rate
FROM payment;
```

![결제 취소율: 15.4% 결과](results/bonus_04_cancel_rate.png)

#### 예매 회원 1인당 평균 예매 건수: 1.4건

전체 예매 수를 예매한 회원 수로 나눕니다.

```sql
SELECT ROUND(1.0 * COUNT(*) / COUNT(DISTINCT member_id), 1) AS reservations_per_member
FROM reservation;
```

![예매 회원 1인당 평균 예매 건수: 1.4건 결과](results/bonus_05_reservations_per_member.png)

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
