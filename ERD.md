# ERD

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

- 회원 1명은 예매를 0건 이상 할 수 있습니다. (1:N)
- 영화 1편은 예매가 0건 이상 있을 수 있습니다. (1:N)
- 예매 1건에는 결제가 최대 1건 있습니다. 아직 결제하지 않은 예매도 있을 수 있습니다. (1:1)
