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

### PK와 FK

**PK는 테이블 안에서 각 행을 식별하고, FK는 다른 테이블의 행과 연결합니다.** 이름은 동명이인이 있을 수 있어서 모든 테이블에 `id`를 PK로 두었습니다.

| FK | 연결 대상 | 막아주는 것 | 예시 |
|---|---|---|---|
| reservation.member_id | member.id | 없는 회원의 예매 | 김민준 회원이 영화 3편을 예매 |
| reservation.movie_id | movie.id | 없는 영화의 예매 | '시간의 문'을 회원 3명이 예매 |
| payment.reservation_id | reservation.id | 없는 예매의 결제 | 1번 예매를 카드로 1번 결제 |

### 테이블을 나눈 기준 (정규화)

정규화는 같은 정보가 여러 곳에 반복되지 않도록 테이블을 나누는 것입니다. 회원, 영화, 예매, 결제를 한 표에 모두 넣으면 예매할 때마다 회원의 이름과 전화번호, 영화 제목이 반복됩니다. 그러면 전화번호가 바뀔 때 여러 행을 고쳐야 하고, 하나라도 빠뜨리면 같은 회원의 번호가 서로 달라집니다. 그래서 회원 정보는 `member`에, 영화 정보는 `movie`에 한 번만 저장하고, 예매에는 번호(FK)만 저장했습니다.

다만 상영 테이블을 생략해서 중복이 일부 남아 있습니다. 상영관이 1개라 상영 시각이 정해지면 영화도 정해지는데, 예매마다 둘 다 저장하기 때문입니다. 상영관이 늘어나면 상영 테이블을 따로 만드는 것이 좋습니다.

### 데이터 타입을 고른 이유

| 컬럼 | 타입 | 이유 |
|---|---|---|
| id와 FK 컬럼 | INTEGER | 행을 구분하고 연결하는 번호 |
| amount | INTEGER | 합계와 평균을 계산해야 하고, 원 단위라 소수점이 필요 없음 |
| phone | TEXT | 숫자로 저장하면 맨 앞의 0이 사라짐 |
| release_date, reserved_at, screening_at, paid_at | TEXT | SQLite에는 날짜 전용 타입이 없음. `YYYY-MM-DD` 형식으로 통일해야 정렬과 비교가 가능 |
| seat | TEXT | `A1`처럼 글자와 숫자가 섞여 있음 |
| name, title, method, status | TEXT | 글자 데이터 |

### 엑셀 대신 DB를 쓰는 이유

| 비교 | 엑셀 | DB |
|---|---|---|
| 관계 저장 | 시트끼리의 관계를 규칙으로 저장하지 않아, 함수로 값을 찾아와야 함 | FK로 관계를 저장하고 JOIN으로 연결해서 조회 |
| 없는 회원의 예매 | 따로 설정하지 않으면 그대로 입력됨 | FK가 막음 ([실제 에러 기록](#fk-error)) |
| 중복과 빈 값 | 따로 설정하지 않으면 그대로 입력됨 | UNIQUE와 NOT NULL이 막음 |
| 적합한 경우 | 적은 데이터를 혼자 보고 계산할 때 | 서로 연결된 데이터를 정확하게 관리할 때 |

## 설계 가정과 이유

- 상영관은 1개이고, 예매 1건은 좌석 1개입니다.
- 상영 테이블은 단순하게 만들기 위해 생략하고, 상영 시각을 예매에 저장했습니다.
- `payment.reservation_id`에 UNIQUE를 걸어 예매 1건에 결제가 여러 건 들어가지 않게 했습니다.

### 샘플 데이터 기준

- 회원 12명, 영화 10편, 예매 15건, 결제 13건이며 모두 가상의 데이터입니다.
- 예매 없는 회원 2명과 결제 없는 예매 2건을 넣어 LEFT JOIN의 결과를 확인할 수 있게 했습니다.
- 결제 수단 3가지와 완료·취소 상태를 섞어 집계 결과가 서로 다르게 나오도록 했습니다.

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

번호를 누르면 해당 쿼리와 결과로 이동합니다.

| 유형 | 개수 | 쿼리 |
|---|---|---|
| 기본 조회 | 4 | [1. 12월 이후 개봉 영화](#q1)<br>[2. 최신 개봉일 순](#q2)<br>[3. 최근 예매 5건](#q3)<br>[4. 완료된 카드 결제](#q4) |
| 조인 | 4 | [5. 예매한 회원 이름](#q5)<br>[6. 누가 어떤 영화를 보는지](#q6)<br>[7. 예매 없는 회원](#q7)<br>[8. 결제 없는 예매](#q8) |
| 집계 | 3 | [9. 영화별 예매 건수](#q9)<br>[10. 결제 수단별 매출](#q10)<br>[11. 결제 수단별 평균](#q11) |
| 서브쿼리 | 1 | [12. 평균보다 비싼 결제](#q12) |
| 수정과 삭제 | 2 | [13. 좌석 변경](#q13)<br>[14. 예매 삭제](#q14) |
| 인덱스 | 1 | [15. 회원 번호 인덱스](#q15) |

### 기본 조회

<a id="q1"></a>

#### 1. 2026년 12월 1일 이후 개봉한 영화 확인 (WHERE)

개봉일이 2026-12-01과 같거나 늦은 영화만 남깁니다. 날짜 형식을 통일해서 글자로 저장해도 비교할 수 있습니다.

```sql
SELECT title, release_date
FROM movie
WHERE release_date >= '2026-12-01';
```

![1번 실행 결과](results/01_where.png)

<a id="q2"></a>

#### 2. 영화를 최신 개봉일 순으로 확인 (ORDER BY)

`DESC`는 큰 값부터 정렬하므로 최신 영화가 먼저 나옵니다.

```sql
SELECT title, release_date
FROM movie
ORDER BY release_date DESC;
```

![2번 실행 결과](results/02_order_by.png)

<a id="q3"></a>

#### 3. 가장 최근에 한 예매 5건 확인 (LIMIT)

예매 시각을 최신순으로 정렬한 뒤 위에서 5건만 가져옵니다.

```sql
SELECT id, member_id, reserved_at
FROM reservation
ORDER BY reserved_at DESC
LIMIT 5;
```

![3번 실행 결과](results/03_limit.png)

<a id="q4"></a>

#### 4. 카드로 결제하고 완료된 결제 확인 (WHERE + AND)

`AND`로 두 조건을 모두 만족하는 결제만 남깁니다.

```sql
SELECT id, paid_at, amount
FROM payment
WHERE method = '카드' AND status = '완료';
```

![4번 실행 결과](results/04_where_and.png)

### 조인

INNER JOIN은 짝이 있는 행만, LEFT JOIN은 짝이 없는 왼쪽 행도 보여줍니다. `data.sql`까지 실행한 상태에서 회원과 예매를 연결하면 결과가 이렇게 다릅니다.

| 비교 | INNER JOIN | LEFT JOIN |
|---|---|---|
| 전체 결과 | 15행 | 17행 |
| 예매 없는 회원 (한지호, 오유나) | 나오지 않음 | 나옴 (예매 쪽 값은 NULL) |
| `WHERE reservation.id IS NULL` 추가 | 0행 | 2행 |

<a id="q5"></a>

#### 5. 예매마다 예매한 회원 이름 확인 (INNER JOIN)

예매에는 회원 번호만 있어서, 회원 테이블과 연결해 이름을 가져옵니다.

```sql
SELECT reservation.id, member.name, reservation.seat
FROM reservation
INNER JOIN member ON reservation.member_id = member.id;
```

![5번 실행 결과](results/05_inner_join.png)

<a id="q6"></a>

#### 6. 누가 어떤 영화를 언제 보는지 확인 (INNER JOIN 2번)

예매를 가운데 두고 회원과 영화를 각각 연결합니다.

```sql
SELECT member.name, movie.title, reservation.screening_at
FROM reservation
INNER JOIN member ON reservation.member_id = member.id
INNER JOIN movie ON reservation.movie_id = movie.id;
```

![6번 실행 결과](results/06_inner_join_3tables.png)

<a id="q7"></a>

#### 7. 예매한 적 없는 회원 확인 (LEFT JOIN)

회원을 모두 남긴 뒤, 예매 쪽이 비어 있는(NULL) 회원만 고릅니다.

```sql
SELECT member.id, member.name
FROM member
LEFT JOIN reservation ON member.id = reservation.member_id
WHERE reservation.id IS NULL;
```

![7번 실행 결과](results/07_left_join_member.png)

<a id="q8"></a>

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

`GROUP BY`는 같은 값을 가진 행을 한 묶음으로 만들고, 집계 함수는 묶음마다 값을 하나씩 계산합니다.

| 함수 | 의미 | 예: 12000, 15000이 있을 때 |
|---|---|---|
| COUNT(*) | 행의 개수 | 2 |
| SUM | 값의 합계 | 27000 |
| AVG | 값의 평균 | 13500 |

<a id="q9"></a>

#### 9. 영화별 예매 건수 확인 (COUNT + GROUP BY)

같은 영화의 예매를 한 묶음으로 만들고 건수를 셉니다. INNER JOIN이라 예매가 없는 영화 2편은 나오지 않습니다.

```sql
SELECT movie.title, COUNT(*) AS reservation_count
FROM reservation
INNER JOIN movie ON reservation.movie_id = movie.id
GROUP BY movie.id, movie.title;
```

![9번 실행 결과](results/09_count.png)

**단계별로 풀어보기**

1. `FROM reservation`: 예매 15건을 가져옵니다.
2. `INNER JOIN movie`: 예매의 영화 번호로 영화 제목을 붙입니다. 아직 15행입니다.
3. `GROUP BY`: 같은 영화의 예매끼리 묶습니다. 15행이 영화 8편의 묶음이 됩니다.
4. `SELECT`: 묶음마다 제목과 `COUNT(*)`로 센 건수를 보여줍니다. 예를 들어 '시간의 문' 묶음에는 예매가 3건 있습니다.

<a id="q10"></a>

#### 10. 결제 수단별 매출 합계 확인, 취소 제외 (SUM + GROUP BY)

완료된 결제만 남기고, 결제 수단별로 금액을 더합니다.

```sql
SELECT method, SUM(amount) AS total_amount
FROM payment
WHERE status = '완료'
GROUP BY method;
```

![10번 실행 결과](results/10_sum.png)

<a id="q11"></a>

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

<a id="q12"></a>

#### 12. 전체 평균보다 비싼 결제 확인 (서브쿼리)

괄호 안에서 전체 평균을 먼저 구하고, 그보다 비싼 결제만 남깁니다.

```sql
SELECT id, amount, method
FROM payment
WHERE amount > (SELECT AVG(amount) FROM payment);
```

![12번 실행 결과](results/12_subquery.png)

### 수정과 삭제

<a id="q13"></a>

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

<a id="q14"></a>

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

<a id="q15"></a>

#### 15. 예매의 회원 번호에 인덱스 만들기 (CREATE INDEX)

회원별 예매를 찾거나 회원과 조인할 때 `member_id`를 자주 사용하기 때문에 적용했습니다. 결과는 인덱스가 만들어졌는지 조회한 화면입니다.

```sql
CREATE INDEX idx_reservation_member_id
ON reservation(member_id);
```

![15번 실행 결과](results/15_index.png)

**인덱스 적용 전후 비교**

회원 1번의 예매를 찾을 때 SQLite가 어떤 방법을 쓰는지 확인했습니다.

```sql
-- SQLite 전용 문법: 실행 계획 보기
EXPLAIN QUERY PLAN
SELECT * FROM reservation WHERE member_id = 1;
```

| 상태 | 실행 계획 | 의미 |
|---|---|---|
| 적용 전 | `SCAN reservation` | 예매를 처음부터 끝까지 확인 |
| 적용 후 | `SEARCH reservation USING INDEX idx_reservation_member_id (member_id=?)` | 인덱스로 해당 회원의 예매를 바로 찾음 |

지금은 데이터가 적어 속도 차이를 느끼기 어렵지만, 예매가 많아질수록 확인할 행이 줄어드는 효과가 커집니다.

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

<a id="fk-error"></a>

### FK 에러 기록

없는 회원(80번)으로 예매를 넣어 FK가 막는지 확인했습니다.

```sql
INSERT INTO reservation (id, member_id, movie_id, reserved_at, screening_at, seat)
VALUES (16, 80, 8, '2026-12-08 17:20', '2026-12-10 14:00', 'D3');
```

- 결과: `FOREIGN KEY constraint failed`
- 원인: `member` 테이블에 id가 80인 회원이 없음
- 해결: 있는 회원 번호를 쓰거나, 회원을 먼저 추가한 뒤 예매를 넣기

### 겪은 문제와 해결

| 상황 | 원인 | 해결 |
|---|---|---|
| `near "80": syntax error` | INSERT 문에서 `VALUES`를 빠뜨림 | 컬럼 목록과 `VALUES`를 추가 |
| `FOREIGN KEY constraint failed` | 없는 회원 번호(80)로 예매를 넣음 | 있는 회원 번호를 쓰거나 회원을 먼저 추가 |
| FK 테스트인데 에러 없이 입력됨 | 회원 번호로 실제 있는 4번을 넣음 | 테스트 예매를 지우고 없는 번호로 다시 실행 |

## 배운 점

- FK는 넣으려는 값이 부모 테이블에 실제로 있는지 검사합니다. 그래서 테이블과 데이터는 부모부터 만들어야 합니다.
- INNER JOIN은 짝이 있는 행만 보여주고, LEFT JOIN은 짝이 없는 왼쪽 행도 보여줍니다. 예매한 적 없는 회원은 LEFT JOIN으로 찾을 수 있었습니다.
- UPDATE와 DELETE는 WHERE를 빼면 모든 행이 바뀝니다. 실행 전에 같은 조건으로 SELECT해서 대상을 확인하면 안전합니다.
- 문법 에러는 문장을 잘못 써서 실행하지 못한 것이고, FK 에러는 문장은 맞지만 데이터가 규칙을 어겨 거부된 것입니다.
