# Lab 5 - Entity Relationship Diagram

## Team A - Aster

```mermaid
erDiagram
    PROFILES ||--o{ PROPERTIES : owns
    PROFILES ||--o{ INQUIRIES : submits
    PROPERTIES ||--o{ INQUIRIES : receives
    PROPERTIES ||--o{ PROPERTY_SPONSORS : has
    SPONSORS ||--o{ PROPERTY_SPONSORS : supports
```

## Database Relationships

- Profiles represent registered users.
- Properties store property listing information.
- Sponsors represent local businesses.
- Property_sponsors connects properties and sponsors.
- Inquiries store messages from registered users.

Primary keys uniquely identify records.
Foreign keys connect related tables.
Row-level security controls access to records.
