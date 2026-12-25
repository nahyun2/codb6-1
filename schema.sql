PRAGMA foreign_keys = ON;  -- SQLite 전용 문법: FK 검사 켜기

-- 회원
CREATE TABLE member (
    id    INTEGER PRIMARY KEY,
    name  TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE
);

-- 영화
CREATE TABLE movie (
    id           INTEGER PRIMARY KEY,
    title        TEXT NOT NULL,
    release_date TEXT NOT NULL
);

-- 예매 (회원 1:N 예매, 영화 1:N 예매)
CREATE TABLE reservation (
    id           INTEGER PRIMARY KEY,
    member_id    INTEGER NOT NULL,
    movie_id     INTEGER NOT NULL,
    reserved_at  TEXT NOT NULL,
    screening_at TEXT NOT NULL,
    seat         TEXT NOT NULL,
    FOREIGN KEY (member_id) REFERENCES member(id),
    FOREIGN KEY (movie_id) REFERENCES movie(id)
);

-- 결제 (예매 1:1 결제)
CREATE TABLE payment (
    id             INTEGER PRIMARY KEY,
    reservation_id INTEGER NOT NULL UNIQUE,
    paid_at        TEXT NOT NULL,
    amount         INTEGER NOT NULL,
    method         TEXT NOT NULL,
    status         TEXT NOT NULL,
    FOREIGN KEY (reservation_id) REFERENCES reservation(id)
);