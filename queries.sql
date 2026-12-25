PRAGMA foreign_keys = ON;  -- SQLite 전용 문법: FK 검사 켜기

-- ===== 기본 조회 =====

-- 1. 2026년 12월 1일 이후 개봉한 영화 확인 (WHERE)
SELECT title, release_date
FROM movie
WHERE release_date >= '2026-12-01';

-- 2. 영화를 최신 개봉일 순으로 확인 (ORDER BY)
SELECT title, release_date
FROM movie
ORDER BY release_date DESC;

-- 3. 가장 최근에 한 예매 5건 확인 (LIMIT)
SELECT id, member_id, reserved_at
FROM reservation
ORDER BY reserved_at DESC
LIMIT 5;

-- 4. 카드로 결제하고 완료된 결제 확인 (WHERE + AND)
SELECT id, paid_at, amount
FROM payment
WHERE method = '카드' AND status = '완료';

-- ===== 조인 =====

-- 5. 예매마다 예매한 회원 이름 확인 (INNER JOIN)
SELECT reservation.id, member.name, reservation.seat
FROM reservation
INNER JOIN member ON reservation.member_id = member.id;

-- 6. 누가 어떤 영화를 언제 보는지 확인 (INNER JOIN 2번)
SELECT member.name, movie.title, reservation.screening_at
FROM reservation
INNER JOIN member ON reservation.member_id = member.id
INNER JOIN movie ON reservation.movie_id = movie.id;

-- 7. 예매한 적 없는 회원 확인 (LEFT JOIN)
SELECT member.id, member.name
FROM member
LEFT JOIN reservation ON member.id = reservation.member_id
WHERE reservation.id IS NULL;

-- 8. 결제하지 않은 예매 확인 (LEFT JOIN)
SELECT reservation.id, reservation.reserved_at
FROM reservation
LEFT JOIN payment ON reservation.id = payment.reservation_id
WHERE payment.id IS NULL;

-- ===== 집계 =====

-- 9. 영화별 예매 건수 확인 (COUNT + GROUP BY)
SELECT movie.title, COUNT(*) AS reservation_count
FROM reservation
INNER JOIN movie ON reservation.movie_id = movie.id
GROUP BY movie.id, movie.title;

-- 10. 결제 수단별 매출 합계 확인, 취소 제외 (SUM + GROUP BY)
SELECT method, SUM(amount) AS total_amount
FROM payment
WHERE status = '완료'
GROUP BY method;

-- 11. 결제 수단별 평균 결제 금액 확인, 취소 제외 (AVG + GROUP BY)
SELECT method, AVG(amount) AS average_amount
FROM payment
WHERE status = '완료'
GROUP BY method;

-- ===== 서브쿼리 =====

-- 12. 전체 평균보다 비싼 결제 확인 (서브쿼리)
SELECT id, amount, method
FROM payment
WHERE amount > (SELECT AVG(amount) FROM payment);

-- ===== 수정 / 삭제 (데이터가 바뀌므로 한 번만 실행) =====

-- 13. 1번 예매의 좌석을 A1에서 A3으로 변경 (UPDATE)
UPDATE reservation
SET seat = 'A3'
WHERE id = 1;

-- 13번 확인용: 실행 전 A1, 실행 후 A3
SELECT id, seat FROM reservation WHERE id = 1;

-- 14. 결제하지 않은 15번 예매 삭제 (DELETE)
DELETE FROM reservation
WHERE id = 15;

-- 14번 확인용: 실행 전 1행, 실행 후 0행
SELECT id, seat FROM reservation WHERE id = 15;

-- ===== 인덱스 =====

-- 15. 예매의 회원 번호에 인덱스 만들기 (CREATE INDEX)
-- 적용 이유: 회원별 예매를 찾거나 회원과 조인할 때 member_id를 자주 사용하기 때문
CREATE INDEX idx_reservation_member_id
ON reservation(member_id);

-- 15번 확인용: 만들어진 인덱스 보기 (sqlite_master는 SQLite 전용)
SELECT name, tbl_name
FROM sqlite_master
WHERE name = 'idx_reservation_member_id';
