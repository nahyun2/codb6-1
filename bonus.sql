-- 보너스 쿼리: queries.sql을 모두 실행한 뒤의 DB 기준 (조회만 하므로 여러 번 실행해도 됨)

-- ===== JOIN과 서브쿼리 비교: 예매한 적 있는 회원 확인 =====

-- 1. JOIN 방식 (여러 번 예매한 회원이 중복되므로 DISTINCT 필요)
SELECT DISTINCT member.id, member.name
FROM member
INNER JOIN reservation ON member.id = reservation.member_id
ORDER BY member.id;

-- 2. 서브쿼리 방식 (예매 목록에 있는지만 검사하므로 중복 없음)
SELECT id, name
FROM member
WHERE id IN (SELECT member_id FROM reservation)
ORDER BY id;

-- ===== 핵심 지표 3개 =====

-- 3. 총매출: 완료된 결제 금액의 합계
SELECT SUM(amount) AS total_sales
FROM payment
WHERE status = '완료';

-- 4. 결제 취소율(%): 취소된 결제 수 / 전체 결제 수
SELECT ROUND(100.0 * SUM(CASE WHEN status = '취소' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancel_rate
FROM payment;

-- 5. 예매 회원 1인당 평균 예매 건수: 전체 예매 수 / 예매한 회원 수
SELECT ROUND(1.0 * COUNT(*) / COUNT(DISTINCT member_id), 1) AS reservations_per_member
FROM reservation;
