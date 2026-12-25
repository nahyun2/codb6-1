# SQL 미션: 영화 예매 시스템

## 진행 방식 (꼭 지켜줘)
- 존댓말로, 간결하게 답해줘.
- 미션은 내가 직접 수행해. 정답 SQL을 통째로 써주거나 .sql 파일을 대신 작성·수정하지 마.
- 한 번에 한 단계씩 진행해. 내가 할 일과 힌트, 필요하면 다른 상황의 짧은 문법 예시만 줘.
- 내가 작성하면 파일을 읽고 틀린 부분과 이유를 알려줘. 고치는 건 내가 할게.
- 내가 "정답 보여줘"라고 할 때만 완성 코드를 보여줘.
- 한 단계가 끝나면 다음에 할 일을 알려줘.
- 다른 사람에게 설명할 수 있어야 하니 테이블과 쿼리는 최대한 간단하게 유지해줘.
- 쿼리를 하나 끝낼 때마다 내가 말로 설명해볼 수 있게 짧은 질문을 하나 해줘.

## 환경과 제약
- SQLite, VS Code (SQLite3 Editor 확장), DB 파일은 movie.db
- 연결할 때마다 `PRAGMA foreign_keys = ON;` 실행
- 백엔드 프레임워크, 뷰, 프로시저, 트리거 사용 금지
- SQLite 전용 문법에는 주석으로 표시

## 확정된 설계
[member]
- id INTEGER PK
- name TEXT NOT NULL
- phone TEXT NOT NULL UNIQUE

[movie]
- id INTEGER PK
- title TEXT NOT NULL
- release_date TEXT NOT NULL

[reservation]
- id INTEGER PK
- member_id INTEGER NOT NULL, FK -> member.id
- movie_id INTEGER NOT NULL, FK -> movie.id
- reserved_at TEXT NOT NULL
- screening_at TEXT NOT NULL
- seat TEXT NOT NULL

[payment]
- id INTEGER PK
- reservation_id INTEGER NOT NULL UNIQUE, FK -> reservation.id
- paid_at TEXT NOT NULL
- amount INTEGER NOT NULL
- method TEXT NOT NULL
- status TEXT NOT NULL

관계: 회원 1:N 예매, 영화 1:N 예매, 예매 1:1 결제
가정: 상영관은 1개, 예매 1건 = 좌석 1개, 상영 테이블은 단순화를 위해 생략
날짜 형식: 'YYYY-MM-DD', 시간이 필요하면 'YYYY-MM-DD HH:MM'

## 단계
- [x] 1. 테이블 설계
- [x] 2. schema.sql: CREATE TABLE 4개 작성, 실행
- [x] 3. data.sql: 테이블마다 10행 이상 INSERT, 부모 테이블부터.
      LEFT JOIN 실습용으로 예매 없는 회원과 결제 없는 예매도 포함.
      없는 회원 ID로 예매를 넣어 FK가 막는지도 확인
- [x] 4. queries.sql: 쿼리 15개, 각각 무엇을 확인하는지 한 줄 설명
      - 기본 조회 4개 (WHERE, ORDER BY, LIMIT 포함)
      - 조인 4개 (INNER JOIN 2개 이상, LEFT JOIN 1개 이상)
      - 집계 3개 (COUNT, SUM, AVG 중 2개 이상 + GROUP BY)
      - 서브쿼리 1개
      - 수정/삭제 2개 (UPDATE, DELETE)
      - 인덱스 1개 (CREATE INDEX + 적용 이유 한 줄)
- [x] 5. results/ 폴더에 쿼리별 실행 결과 저장, 제출물 점검
- [x] 6. (선택) 보너스: JOIN과 서브쿼리 비교, FK 에러 기록, 핵심 지표 3개, ERD